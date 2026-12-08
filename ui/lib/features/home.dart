import 'package:material_ui/material_ui.dart';
import '../components/neural_orb.dart';
import '../components/neural_panel.dart';
import '../core/theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onWorkspace, required this.onPerformance, required this.animate});
  final VoidCallback onWorkspace;
  final VoidCallback onPerformance;
  final bool animate;
  @override
  Widget build(BuildContext context) => Center(child: SingleChildScrollView(
    padding: const EdgeInsets.all(32),
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 960), child: Column(children: [
      const Text('K E S A R A', style: TextStyle(fontSize: 32, letterSpacing: 9, color: NeuralTheme.cyan)),
      const SizedBox(height: 8),
      const Text('PERSONAL INTELLIGENCE / COMMAND CENTER', textAlign: TextAlign.center,
        style: TextStyle(letterSpacing: 2, color: NeuralTheme.muted, fontSize: 12)),
      const SizedBox(height: 16),
      NeuralOrb(active: false, ambient: animate, size: 340),
      const SizedBox(height: 12),
      Text('Your next mission begins here', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 24),
      Wrap(spacing: 16, runSpacing: 16, alignment: WrapAlignment.center, children: [
        SizedBox(width: 280, child: NeuralPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.chat_bubble_outline, color: NeuralTheme.cyan, size: 28),
          const SizedBox(height: 12),
          const Text('Intelligence workspace', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          const Text('Converse, dictate and manage project tasks.'),
          const SizedBox(height: 16),
          FilledButton(onPressed: onWorkspace, child: const Text('Open workspace')),
        ]))),
        SizedBox(width: 280, child: NeuralPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.insights_outlined, color: NeuralTheme.cyan, size: 28),
          const SizedBox(height: 12),
          const Text('Performance intelligence', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          const Text('Review recorded benchmark grades and health.'),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onPerformance, child: const Text('View performance')),
        ]))),
      ]),
    ])),
  ));
}
