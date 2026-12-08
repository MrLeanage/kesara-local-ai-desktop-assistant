import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'components/neural_panel.dart';

const weights = <String, int>{
  'Reasoning':15,'Autonomous execution':15,'Software engineering':15,
  'Computer control':10,'Self-correction':10,'Security and reliability':10,
  'Memory':7,'Communication':5,'Tool integration':5,'Speed':4,'Efficiency':4,
};

class PerformanceSource {
  Future<Map<String, dynamic>> load() async {
    final path = Platform.environment['KESARA_PERFORMANCE_SNAPSHOT'];
    if (path == null || path.isEmpty) {
      return {'records': <dynamic>[], 'health': null};
    }
    final file = File(path);
    if (!await file.exists()) return {'records': <dynamic>[], 'health': null};
    return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
  }
}

class PerformancePage extends StatefulWidget {
  const PerformancePage({super.key, required this.source});
  final PerformanceSource source;
  @override
  State<PerformancePage> createState() => _PerformancePageState();
}

class _PerformancePageState extends State<PerformancePage> {
  late Future<Map<String, dynamic>> snapshot = widget.source.load();

  String grade(Object? value) => value is num ? value.toStringAsFixed(1) : '—';

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: snapshot,
      builder: (context, state) {
        if (state.hasError) {
          return Center(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Performance snapshot unavailable'),
              TextButton(onPressed: () => setState(() => snapshot = widget.source.load()), child: const Text('Retry')),
            ],
          ));
        }
        if (!state.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final records = (state.data!['records'] as List).cast<Map<String, dynamic>>();
        final actual = records.where((r) => ['measurement','baseline'].contains(r['kind'])).firstOrNull;
        final prediction = records.where((r) => r['kind'] == 'prediction').firstOrNull;
        final health = state.data!['health'] as Map<String, dynamic>?;
        return ListView(
          padding: const EdgeInsets.all(28),
          children: [
            Row(children: [
              Expanded(child: Text('Performance intelligence', style: Theme.of(context).textTheme.headlineMedium)),
              IconButton(onPressed: () => setState(() => snapshot = widget.source.load()), tooltip: 'Refresh', icon: const Icon(Icons.refresh)),
            ]),
            const Text('Latest independent records • not a matched A/B comparison'),
            const SizedBox(height: 16),
            Wrap(spacing: 12, runSpacing: 12, children: [
              metric('Measured /100', grade(actual?['score'])),
              metric('Predicted /100', grade(prediction?['score'])),
              metric('Software health', health == null ? 'Not tested' : "${health['passed']}/${health['total']} passed"),
            ]),
            const SizedBox(height: 24),
            Text('Capability assessment', style: Theme.of(context).textTheme.titleLarge),
            for (final entry in weights.entries)
              Card(child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(entry.key)),
                    Text('Weight ${entry.value}%'),
                  ]),
                  const SizedBox(height: 8),
                  bar('Measured', (actual?['grades'] as Map?)?[entry.key]),
                  const SizedBox(height: 8),
                  bar('Predicted', (prediction?['grades'] as Map?)?[entry.key]),
                ]),
              )),
            const SizedBox(height: 24),
            Text('Technology history', style: Theme.of(context).textTheme.titleLarge),
            if (records.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('No benchmark records yet')),
            for (final r in records)
              ListTile(title: Text('${r['candidate']}'), subtitle: Text("${r['kind']} • ${r['created']}"), trailing: Text(grade(r['score']))),
          ],
        );
      },
    );
  }

  Widget metric(String label, String value) => SizedBox(
    width: 210,
    child: NeuralPanel(padding: const EdgeInsets.all(20), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(label), const SizedBox(height: 8), Text(value, style: Theme.of(context).textTheme.headlineSmall)],
    )),
  );

  Widget bar(String label, Object? value) {
    final valid = value is num && value >= 0 && value <= 100;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$label: ${grade(value)}'),
      const SizedBox(height: 4),
      LinearProgressIndicator(value: valid ? value.toDouble()/100 : 0, minHeight: 6, borderRadius: BorderRadius.circular(8)),
    ]);
  }
}
