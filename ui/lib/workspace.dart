import 'package:material_ui/material_ui.dart';
import 'performance.dart';

class Workspace extends StatefulWidget {
  const Workspace({super.key});
  @override
  State<Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<Workspace> {
  int selected = 0;
  final PerformanceSource source = PerformanceSource();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              backgroundColor: const Color(0xff131d2e),
              selectedIndex: selected,
              onDestinationSelected: (index) => setState(() => selected = index),
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.all(20),
                child: Icon(Icons.auto_awesome, size: 32),
              ),
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.home_outlined), label: Text('Home')),
                NavigationRailDestination(icon: Icon(Icons.insights_outlined), label: Text('Performance')),
              ],
            ),
            Expanded(
              child: selected == 0
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Container(
                              width: 150, height: 150,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(colors: [Color(0xff1d6472), Color(0xff101b30)]),
                              ),
                              child: const Icon(Icons.smart_toy_outlined, size: 64, color: Color(0xff99f6e4)),
                            ),
                            const SizedBox(height: 24),
                            Text('KESARA', style: Theme.of(context).textTheme.headlineLarge),
                            const Text('Personal AI workspace'),
                            const SizedBox(height: 16),
                            const Text('Preview workspace • use the existing companion for conversations and PC actions.'),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: () => setState(() => selected = 1),
                              icon: const Icon(Icons.insights),
                              label: const Text('View performance'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : PerformancePage(source: source),
            ),
          ],
        ),
      ),
    );
  }
}
