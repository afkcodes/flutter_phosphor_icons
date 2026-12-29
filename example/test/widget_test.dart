import 'package:example/main.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the heart icon in every weight', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    for (final icon in [
      PhosphorIcons.heart,
      PhosphorIcons.heart_thin,
      PhosphorIcons.heart_light,
      PhosphorIcons.heart_bold,
      PhosphorIcons.heart_fill,
      PhosphorIcons.heart_duotone.foreground,
    ]) {
      expect(find.byIcon(icon), findsOneWidget);
    }
  });
}
