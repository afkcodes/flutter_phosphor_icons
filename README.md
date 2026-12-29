<img src="https://raw.githubusercontent.com/afkcodes/flutter_phosphor_icons/master/meta/phosphor-mark-tight-yellow.png" width="128" align="right" />

# Flutter Phosphor Icons

Phosphor is a flexible icon family for interfaces, diagrams, presentations — whatever, really. Explore all our icons at [phosphoricons.com](https://phosphoricons.com).
Now available for Flutter, with Phosphor 2.1 in six weights: regular, thin, light, bold, fill and duotone.

[![GitHub stars](https://img.shields.io/github/stars/afkcodes/flutter_phosphor_icons?style=flat-square&label=Star)](https://github.com/afkcodes/flutter_phosphor_icons)
[![GitHub forks](https://img.shields.io/github/forks/afkcodes/flutter_phosphor_icons?style=flat-square&label=Fork)](https://github.com/afkcodes/flutter_phosphor_icons/fork)
[![GitHub watchers](https://img.shields.io/github/watchers/afkcodes/flutter_phosphor_icons?style=flat-square&label=Watch)](https://github.com/afkcodes/flutter_phosphor_icons)
[![Follow on GitHub](https://img.shields.io/github/followers/afkcodes?style=flat-square&label=Follow)](https://github.com/afkcodes)

## Installation

```sh
flutter pub add flutter_phosphor_icons
```

Requires Flutter 3.10 or later.

## Usage

```dart
// Import the package
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';

// Use the icons from the package
    Container(
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
                Icon(
                PhosphorIcons.heart,
                    size: 45,
                ),
                Icon(
                    PhosphorIcons.heart_thin,
                    size: 45,
                ),
                Icon(
                    PhosphorIcons.heart_light,
                    size: 45,
                ),
                Icon(
                    PhosphorIcons.heart_bold,
                    size: 45,
                ),
                Icon(
                    PhosphorIcons.heart_fill,
                    size: 45,
                ),
            ],
            ),
        ),
```

### Duotone

Duotone icons have two layers, so they use their own widget instead of `Icon`:

```dart
PhosphorDuotoneIcon(PhosphorIcons.heart_duotone)

PhosphorDuotoneIcon(
  PhosphorIcons.heart_duotone,
  size: 45,
  color: Colors.red,
  backgroundColor: Colors.amber, // Defaults to `color` at 20% opacity.
)
```

## Upgrading from 0.0.1

Every icon name from 0.0.1 still works. Three things changed:

- Phosphor redrew some icons. The biggest change is in fill versions of line icons, such as `x_fill` and `check_fill`: they are now cut out of a solid shape. For a plain heavy line, use the bold weight, such as `x_bold`.
- Code points are new. If you stored `IconData.codePoint` values or wrote them by hand, look the icons up by name again.
- `PhosphorIconsData` is gone, because Flutter no longer allows classes to extend `IconData`. Use `IconData` as the type instead.

## Updating the icons

`lib/src/phosphor_icons.dart` and `fonts/Phosphor.ttf` are generated from the official [`@phosphor-icons/web`](https://www.npmjs.com/package/@phosphor-icons/web) package. To move to a new Phosphor release:

```sh
npm pack @phosphor-icons/web@2.1.2
tar xzf phosphor-icons-web-2.1.2.tgz
dart run tool/generate.dart package
```

The generator merges the weights into one font, so that Flutter can leave unused icons out of release builds. It stops without writing anything if an existing icon name would disappear.

## Screenshot

![Ten icons in each of the six weights](https://raw.githubusercontent.com/afkcodes/flutter_phosphor_icons/master/meta/screen.png)

## Support Me

<a href="https://www.buymeacoffee.com/afkcodes" target="_blank">
<img src="https://cdn.buymeacoffee.com/buttons/v2/default-blue.png" width="200" height="80"
alt="Buy Me A Coffee" >
</a>

## Related Projects

- [phosphor-react](https://github.com/phosphor-icons/phosphor-react) ▲ Phosphor icon component library for React
- [phosphor-vue](https://github.com/phosphor-icons/phosphor-vue) ▲ Phosphor icon component library for Vue
- [phosphor-icons](https://github.com/phosphor-icons/phosphor-icons) ▲ Phosphor icons for Vanilla JS
- [phosphor-figma](https://github.com/phosphor-icons/phosphor-figma) ▲ Phosphor icons Figma plugin


## License

MIT © [Phosphor Icons](https://github.com/phosphor-icons)
