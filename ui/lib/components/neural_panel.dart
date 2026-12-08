import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';

class NeuralPanel extends StatelessWidget {
  const NeuralPanel({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xff12243a), Color(0xff0a1525)],
        begin: Alignment.topLeft, end: Alignment.bottomRight),
      border: Border.all(color: NeuralTheme.edge),
      borderRadius: BorderRadius.circular(18),
    ),
    child: child,
  );
}

class Telemetry extends StatelessWidget {
  const Telemetry({super.key, required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: 16, color: NeuralTheme.cyan),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(color: NeuralTheme.muted, fontSize: 11, letterSpacing: 1.4))),
      ]),
      const SizedBox(height: 7),
      SelectableText(value, style: const TextStyle(fontSize: 13)),
    ]),
  );
}
