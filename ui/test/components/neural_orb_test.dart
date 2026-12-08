import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kesara_workspace/components/neural_orb.dart';

void main() {
  testWidgets('hologram renders idle, listening and speaking states', (tester) async {
    for (final state in ['idle','listen','speak']) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: NeuralOrb(
        active: state != 'idle', listening: state == 'listen',
        speaking: state == 'speak', level: .6,
      ))));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      expect(find.byType(NeuralOrb), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
