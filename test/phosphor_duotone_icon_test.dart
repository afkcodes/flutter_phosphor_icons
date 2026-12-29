import 'package:flutter/widgets.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:flutter_test/flutter_test.dart';

const red = Color(0xffff0000);
const blue = Color(0xff0000ff);
const heart = PhosphorIcons.heart_duotone;

void main() {
  Future<void> pump(WidgetTester tester, Widget icon, {double opacity = 1}) =>
      tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: IconTheme(
            data: IconThemeData(color: red, size: 30, opacity: opacity),
            child: icon,
          ),
        ),
      ));

  Color colorOf(WidgetTester tester, IconData icon) => tester
      .widget<RichText>(find.descendant(
          of: find.byIcon(icon), matching: find.byType(RichText)))
      .text
      .style!
      .color!;

  testWidgets('fades the background and follows the icon theme',
      (tester) async {
    await pump(tester, const PhosphorDuotoneIcon(heart));

    expect(colorOf(tester, heart.foreground), red);
    expect(colorOf(tester, heart.background!), red.withAlpha(51));
    expect(
        tester.getSize(find.byType(PhosphorDuotoneIcon)), const Size(30, 30));
  });

  testWidgets('combines with the opacity of the icon theme', (tester) async {
    await pump(tester, const PhosphorDuotoneIcon(heart), opacity: 0.5);

    expect(colorOf(tester, heart.foreground),
        isSameColorAs(red.withAlpha(128), threshold: 0.01));
    expect(colorOf(tester, heart.background!),
        isSameColorAs(red.withAlpha(26), threshold: 0.01));
  });

  testWidgets('uses the given size and colours', (tester) async {
    await pump(
        tester,
        const PhosphorDuotoneIcon(heart,
            size: 50, color: blue, backgroundColor: red));

    expect(colorOf(tester, heart.foreground), blue);
    expect(colorOf(tester, heart.background!), red);
    expect(
        tester.getSize(find.byType(PhosphorDuotoneIcon)), const Size(50, 50));
  });

  testWidgets('draws icons that only have an outline', (tester) async {
    expect(PhosphorIcons.wifi_none_duotone.background, isNull);
    await pump(
        tester, const PhosphorDuotoneIcon(PhosphorIcons.wifi_none_duotone));

    expect(find.byType(Icon), findsOneWidget);
    expect(colorOf(tester, PhosphorIcons.wifi_none_duotone.foreground), red);
  });

  testWidgets('announces its label once', (tester) async {
    await pump(
        tester, const PhosphorDuotoneIcon(heart, semanticLabel: 'Favourite'));

    expect(find.bySemanticsLabel('Favourite'), findsOneWidget);
  });
}
