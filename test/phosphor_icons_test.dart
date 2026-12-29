import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every weight has its own code point in the Phosphor font', () {
    final icons = [
      PhosphorIcons.heart,
      PhosphorIcons.heart_thin,
      PhosphorIcons.heart_light,
      PhosphorIcons.heart_bold,
      PhosphorIcons.heart_fill,
      PhosphorIcons.heart_duotone.foreground,
      PhosphorIcons.heart_duotone.background!,
    ];
    for (final icon in icons) {
      expect(icon.fontFamily, 'Phosphor');
      expect(icon.fontPackage, 'flutter_phosphor_icons');
    }
    expect(icons.map((icon) => icon.codePoint).toSet(), hasLength(7));
  });

  test('names that Phosphor 2 replaced still work', () {
    expect(PhosphorIcons.activity, PhosphorIcons.pulse);
    expect(PhosphorIcons.circle_wavy_check_fill, PhosphorIcons.seal_check_fill);
    expect(PhosphorIcons.folder_notch_duotone, PhosphorIcons.folder_duotone);
  });
}
