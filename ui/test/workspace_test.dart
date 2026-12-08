import 'package:flutter_test/flutter_test.dart';
import 'package:kesara_workspace/main.dart';

void main() {
  testWidgets('workspace opens performance screen', (tester) async {
    await tester.pumpWidget(const KesaraApp());
    expect(find.text('KESARA'), findsOneWidget);
    await tester.tap(find.text('View performance'));
    await tester.pumpAndSettle();
    expect(find.text('Performance intelligence'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('No benchmark records yet'), 300);
    expect(find.text('No benchmark records yet'), findsOneWidget);
  });
}
