import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kesara_workspace/components/neural_panel.dart';
import 'package:kesara_workspace/components/neural_orb.dart';

void main() {
  testWidgets('telemetry displays supplied state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: NeuralPanel(
      child: Telemetry(label: 'MODEL', value: 'Offline', icon: Icons.memory),
    ))));
    expect(find.text('MODEL'), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);
  });
  testWidgets('idle orb settles without continuous animation', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: NeuralOrb(active: false))));
    await tester.pumpAndSettle();
    expect(find.byType(NeuralOrb), findsOneWidget);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: NeuralOrb(active: true))));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
