import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kesara_workspace/workspace.dart';
import 'package:kesara_workspace/features/home.dart';
import 'package:kesara_workspace/performance.dart';

void main() {
  testWidgets('home actions navigate even on a compact viewport', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Workspace(connectBackend: false)));
    expect(find.byType(HomePage).hitTestable(), findsOneWidget);
    final open = find.widgetWithText(FilledButton, 'Open workspace');
    await tester.ensureVisible(open);
    await tester.pumpAndSettle();
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.text('KESARA').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    final performance = find.widgetWithText(OutlinedButton, 'View performance');
    await tester.ensureVisible(performance);
    await tester.pumpAndSettle();
    await tester.tap(performance);
    await tester.pumpAndSettle();
    expect(find.byType(PerformancePage).hitTestable(), findsOneWidget);
    expect(find.text('Performance intelligence').hitTestable(), findsOneWidget);
    await tester.scrollUntilVisible(find.text('No benchmark records yet'), 300,
      scrollable: find.descendant(of: find.byType(PerformancePage), matching: find.byType(Scrollable)).first);
    expect(find.text('No benchmark records yet').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Workspace'));
    await tester.pumpAndSettle();
    expect(find.text('KESARA').hitTestable(), findsOneWidget);
  });
}
