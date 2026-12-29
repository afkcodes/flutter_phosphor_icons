## 2.1.1

- Fixed the README images on pub.dev and added a screenshot of all six weights.

## 2.1.0

- Updated to Phosphor 2.1.2, which adds 483 icon names. (#7)
- Added the duotone weight. Draw it with the new `PhosphorDuotoneIcon` widget: `PhosphorDuotoneIcon(PhosphorIcons.heart_duotone)`.
- Fixed the build error on Flutter versions where `IconData` is a final class.
- Fixed 33 fill icons that were blank or misplaced, such as `toggle_right_fill`, `test_tube_fill` and `text_aa_fill`.
- Every icon name from 0.0.1 still works.

Breaking changes:

- Requires Flutter 3.10 and Dart 3.0 or later.
- Removed `PhosphorIconsData`. Use `IconData` instead.
- Phosphor redrew some icons. Fill versions of line icons, such as `x_fill` and `check_fill`, are now cut out of a solid shape.
- Code points changed.

## [0.0.1+4] - 16/2/2021

> Nullsafety
> Updated Icons to Latest (Thanks to raulmabe)

## [0.0.1+5] - 16/2/2021

> Updated Icons to Latest (added new icons)

## [0.0.1+6] - 28/12/2021

> Updated New Icons (Latest Phosphor icons)
