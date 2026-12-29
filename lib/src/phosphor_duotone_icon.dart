import 'package:flutter/widgets.dart';

/// The two layers of a duotone icon. Draw it with [PhosphorDuotoneIcon].
@immutable
class PhosphorDuotoneIconData {
  const PhosphorDuotoneIconData(this.foreground, [this.background]);

  /// The outline.
  final IconData foreground;

  /// The shape behind the outline. A few icons, such as
  /// `PhosphorIcons.wifi_none_duotone`, only have an outline.
  final IconData? background;

  @override
  bool operator ==(Object other) =>
      other is PhosphorDuotoneIconData &&
      other.foreground == foreground &&
      other.background == background;

  @override
  int get hashCode => Object.hash(foreground, background);
}

/// Draws a duotone icon: an outline over a faded shape.
///
/// Size and colour come from the nearest [IconTheme] unless they are given
/// here, the same as for [Icon].
///
/// ```dart
/// PhosphorDuotoneIcon(PhosphorIcons.heart_duotone)
/// ```
class PhosphorDuotoneIcon extends StatelessWidget {
  const PhosphorDuotoneIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.backgroundColor,
    this.semanticLabel,
  });

  final PhosphorDuotoneIconData icon;

  final double? size;

  /// The colour of the outline.
  final Color? color;

  /// The colour of the shape behind the outline.
  ///
  /// Defaults to the outline's colour at 20% opacity.
  final Color? backgroundColor;

  /// What screen readers announce for this icon.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final foreground = Icon(
      icon.foreground,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
    if (icon.background == null) return foreground;

    Widget background = Icon(
      icon.background,
      size: size,
      color: backgroundColor ?? color,
    );
    if (backgroundColor == null) {
      final opacity = IconTheme.of(context).opacity ?? 1;
      background = IconTheme.merge(
        data: IconThemeData(opacity: opacity * 0.2),
        child: background,
      );
    }
    return Stack(
      alignment: Alignment.center,
      children: [background, foreground],
    );
  }
}
