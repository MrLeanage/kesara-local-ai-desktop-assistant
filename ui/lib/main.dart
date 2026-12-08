import 'package:material_ui/material_ui.dart';
import 'workspace.dart';
import 'core/theme.dart';

void main() => runApp(const KesaraApp());

class KesaraApp extends StatelessWidget {
  const KesaraApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kesara',
      theme: NeuralTheme.build(),
      home: const Workspace(),
    );
  }
}
