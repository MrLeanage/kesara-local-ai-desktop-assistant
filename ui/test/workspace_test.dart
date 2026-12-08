import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kesara_workspace/workspace.dart';

void main() {
  testWidgets('workspace opens performance screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Workspace(connectBackend: false)));
    expect(find.text('K E S A R A'), findsOneWidget);
    await tester.tap(find.text('Open workspace'));
    await tester.pumpAndSettle();
    expect(find.text('KESARA'), findsOneWidget);
    await tester.tap(find.text('Performance'));
    await tester.pumpAndSettle();
    expect(find.text('Performance intelligence'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('No benchmark records yet'), 300);
    expect(find.text('No benchmark records yet'), findsOneWidget);
  });
}
