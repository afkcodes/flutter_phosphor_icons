// Merges the Phosphor TrueType fonts, one per weight, into a single font.
//
// Flutter only removes unused icons from fonts that an app uses. With one font
// per weight, an app that uses a single weight would still ship every other
// font in full.
//
// This handles what the Phosphor fonts contain (simple, unhinted outlines with
// the same metrics) and throws on anything else.

import 'dart:math';
import 'dart:typed_data';

/// A font, and the code point each of its code points moves to.
typedef FontSource = ({Uint8List bytes, Map<int, int> codes});

Uint8List mergeFonts(List<FontSource> sources) {
  final fonts = [for (final source in sources) _Font(source.bytes)];
  final first = fonts.first;

  // Glyph 0 is the "missing glyph" box, which every font has.
  final glyphs = [first.glyph(0)];
  final metrics = [first.metric(0)];
  final glyphIds = <int, int>{};
  for (var i = 0; i < fonts.length; i++) {
    final font = fonts[i];
    if (font.lineMetrics != first.lineMetrics) {
      throw FormatException('Font $i has different metrics from the first');
    }
    sources[i].codes.forEach((from, to) {
      final id = font.glyphIds[from];
      if (id == null) {
        throw FormatException('Font $i has no 0x${from.toRadixString(16)}');
      }
      if (glyphIds.containsKey(to)) {
        throw FormatException('0x${to.toRadixString(16)} is used twice');
      }
      glyphIds[to] = glyphs.length;
      glyphs.add(font.glyph(id));
      metrics.add(font.metric(id));
    });
  }

  final loca = ByteData(4 * (glyphs.length + 1));
  final glyf = BytesBuilder();
  for (var i = 0; i < glyphs.length; i++) {
    glyf.add(glyphs[i]);
    glyf.add(Uint8List(-glyphs[i].length % 4));
    loca.setUint32(4 * (i + 1), glyf.length);
  }

  final hmtx = ByteData(4 * metrics.length);
  for (var i = 0; i < metrics.length; i++) {
    hmtx.setUint32(4 * i, metrics[i]);
  }

  final head = first.copy('head')
    ..setUint32(8, 0) // Checksum of the whole font, filled in at the end.
    ..setInt16(50, 1); // Long glyph offsets.
  final hhea = first.copy('hhea')..setUint16(34, metrics.length);
  final maxp = first.copy('maxp')..setUint16(4, glyphs.length);
  for (final font in fonts) {
    final otherHead = font.table('head');
    for (final offset in [36, 38]) {
      head.setInt16(
          offset, min(head.getInt16(offset), otherHead.getInt16(offset)));
    }
    for (final offset in [40, 42]) {
      head.setInt16(
          offset, max(head.getInt16(offset), otherHead.getInt16(offset)));
    }
    final otherMaxp = font.table('maxp');
    for (var offset = 6; offset < 32; offset += 2) {
      maxp.setUint16(
          offset, max(maxp.getUint16(offset), otherMaxp.getUint16(offset)));
    }
  }

  final codes = glyphIds.keys.toList()..sort();
  final os2 = first.copy('OS/2')
    ..setUint16(64, min(codes.first, 0xffff))
    ..setUint16(66, min(codes.last, 0xffff));
  // Version 3 means "no glyph names", so only the header is needed.
  final post = ByteData.sublistView(
      Uint8List.fromList(Uint8List.sublistView(first.table('post'), 0, 32)))
    ..setUint32(0, 0x00030000);

  return _write({
    'OS/2': os2,
    'cmap': _cmap(codes, glyphIds),
    'glyf': ByteData.sublistView(glyf.toBytes()),
    'head': head,
    'hhea': hhea,
    'hmtx': hmtx,
    'loca': loca,
    'maxp': maxp,
    'name': first.table('name'),
    'post': post,
  });
}

/// A format 12 character map, which can hold code points above U+FFFF.
ByteData _cmap(List<int> codes, Map<int, int> glyphIds) {
  final groups = <({int start, int end, int glyph})>[];
  for (final code in codes) {
    final glyph = glyphIds[code]!;
    final last = groups.lastOrNull;
    if (last != null &&
        code == last.end + 1 &&
        glyph == last.glyph + code - last.start) {
      groups.last = (start: last.start, end: code, glyph: last.glyph);
    } else {
      groups.add((start: code, end: code, glyph: glyph));
    }
  }

  const headerLength = 4 + 2 * 8;
  final length = 16 + 12 * groups.length;
  final cmap = ByteData(headerLength + length)..setUint16(2, 2);
  // The same map serves as "Unicode, full" and "Windows, full Unicode".
  for (final (i, (platform, encoding)) in [(0, 4), (3, 10)].indexed) {
    cmap
      ..setUint16(4 + 8 * i, platform)
      ..setUint16(6 + 8 * i, encoding)
      ..setUint32(8 + 8 * i, headerLength);
  }
  cmap
    ..setUint16(headerLength, 12)
    ..setUint32(headerLength + 4, length)
    ..setUint32(headerLength + 12, groups.length);
  for (final (i, group) in groups.indexed) {
    final offset = headerLength + 16 + 12 * i;
    cmap
      ..setUint32(offset, group.start)
      ..setUint32(offset + 4, group.end)
      ..setUint32(offset + 8, group.glyph);
  }
  return cmap;
}

Uint8List _write(Map<String, ByteData> tables) {
  final tags = tables.keys.toList()..sort();
  final powerOfTwo = 1 << (tags.length.bitLength - 1);
  var offset = 12 + 16 * tags.length;
  final size = tables.values
      .fold(offset, (sum, table) => sum + (table.lengthInBytes + 3) ~/ 4 * 4);
  final bytes = Uint8List(size);
  final data = ByteData.sublistView(bytes)
    ..setUint32(0, 0x00010000)
    ..setUint16(4, tags.length)
    ..setUint16(6, powerOfTwo * 16)
    ..setUint16(8, powerOfTwo.bitLength - 1)
    ..setUint16(10, (tags.length - powerOfTwo) * 16);

  late final int headOffset;
  for (final (i, tag) in tags.indexed) {
    final table = tables[tag]!;
    if (tag == 'head') headOffset = offset;
    bytes.setAll(offset, Uint8List.sublistView(table));
    final paddedLength = (table.lengthInBytes + 3) ~/ 4 * 4;
    final entry = 12 + 16 * i;
    bytes.setAll(entry, tag.codeUnits);
    data
      ..setUint32(entry + 4, _checksum(data, offset, paddedLength))
      ..setUint32(entry + 8, offset)
      ..setUint32(entry + 12, table.lengthInBytes);
    offset += paddedLength;
  }
  data.setUint32(
      headOffset + 8, (0xb1b0afba - _checksum(data, 0, size)) & 0xffffffff);
  return bytes;
}

int _checksum(ByteData data, int start, int length) {
  var sum = 0;
  for (var i = start; i < start + length; i += 4) {
    sum = (sum + data.getUint32(i)) & 0xffffffff;
  }
  return sum;
}

class _Font {
  _Font(this._bytes) : _data = ByteData.sublistView(_bytes) {
    for (var i = 0; i < _data.getUint16(4); i++) {
      final entry = 12 + 16 * i;
      _tables[String.fromCharCodes(_bytes, entry, entry + 4)] =
          ByteData.sublistView(_bytes, _data.getUint32(entry + 8),
              _data.getUint32(entry + 8) + _data.getUint32(entry + 12));
    }
    glyphIds = _readCmap(table('cmap'));
  }

  final Uint8List _bytes;
  final ByteData _data;
  final _tables = <String, ByteData>{};
  late final Map<int, int> glyphIds;

  ByteData table(String tag) =>
      _tables[tag] ?? (throw FormatException('No $tag table'));

  ByteData copy(String tag) => ByteData.sublistView(
      Uint8List.fromList(Uint8List.sublistView(table(tag))));

  /// Units per em, ascent, descent and line gap.
  (int, int, int, int) get lineMetrics => (
        table('head').getUint16(18),
        table('hhea').getInt16(4),
        table('hhea').getInt16(6),
        table('hhea').getInt16(8),
      );

  Uint8List glyph(int id) {
    final loca = table('loca');
    int offset(int id) => table('head').getInt16(50) == 0
        ? loca.getUint16(2 * id) * 2
        : loca.getUint32(4 * id);
    final glyph =
        Uint8List.sublistView(table('glyf'), offset(id), offset(id + 1));
    if (glyph.isNotEmpty && ByteData.sublistView(glyph).getInt16(0) < 0) {
      throw FormatException('Glyph $id is made of other glyphs');
    }
    return glyph;
  }

  /// The advance width and left side bearing, packed as in the hmtx table.
  int metric(int id) {
    if (id >= table('hhea').getUint16(34)) {
      throw FormatException('Glyph $id has no width of its own');
    }
    return table('hmtx').getUint32(4 * id);
  }

  /// Reads the format 4 (16-bit) character map.
  static Map<int, int> _readCmap(ByteData cmap) {
    for (var i = 0; i < cmap.getUint16(2); i++) {
      final start = cmap.getUint32(8 + 8 * i);
      if (cmap.getUint16(start) != 4) continue;
      final doubleCount = cmap.getUint16(start + 6);
      final ends = start + 14;
      final starts = ends + doubleCount + 2;
      final deltas = starts + doubleCount;
      final rangeOffsets = deltas + doubleCount;
      final glyphIds = <int, int>{};
      for (var s = 0; s < doubleCount; s += 2) {
        final first = cmap.getUint16(starts + s);
        final delta = cmap.getUint16(deltas + s);
        final rangeOffset = cmap.getUint16(rangeOffsets + s);
        for (var code = first; code <= cmap.getUint16(ends + s); code++) {
          var id = code;
          if (rangeOffset != 0) {
            id = cmap
                .getUint16(rangeOffsets + s + rangeOffset + 2 * (code - first));
            if (id == 0) continue;
          }
          id = (id + delta) & 0xffff;
          if (id != 0) glyphIds[code] = id;
        }
      }
      return glyphIds;
    }
    throw const FormatException('No format 4 character map');
  }
}
