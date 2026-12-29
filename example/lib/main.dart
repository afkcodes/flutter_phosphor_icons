import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Phosphor Icons Example',
      home: Scaffold(
        appBar: AppBar(title: const Text('Phosphor Icons Example')),
        body: const Center(
          child: Wrap(
            spacing: 24,
            children: [
              LabelledIcon('Regular', Icon(PhosphorIcons.heart)),
              LabelledIcon('Thin', Icon(PhosphorIcons.heart_thin)),
              LabelledIcon('Light', Icon(PhosphorIcons.heart_light)),
              LabelledIcon('Bold', Icon(PhosphorIcons.heart_bold)),
              LabelledIcon('Fill', Icon(PhosphorIcons.heart_fill)),
              LabelledIcon(
                'Duotone',
                PhosphorDuotoneIcon(PhosphorIcons.heart_duotone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LabelledIcon extends StatelessWidget {
  const LabelledIcon(this.label, this.icon, {super.key});

  final String label;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconTheme.merge(data: const IconThemeData(size: 45), child: icon),
        Text(label),
      ],
    );
  }
}
