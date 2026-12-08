import 'package:material_ui/material_ui.dart';
import 'workspace.dart';

void main() => runApp(const KesaraApp());

class KesaraApp extends StatelessWidget {
  const KesaraApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kesara',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff5eead4),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xff0b101c),
      ),
      home: const Workspace(),
    );
  }
}
