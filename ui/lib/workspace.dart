import 'package:material_ui/material_ui.dart';
import 'core/bridge.dart';
import 'features/chat.dart';
import 'performance.dart';
import 'core/theme.dart';
import 'features/home.dart';

class Workspace extends StatefulWidget {
  const Workspace({super.key, this.connectBackend = true});
  final bool connectBackend;
  @override
  State<Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<Workspace> {
  int selected = 0;
  final PerformanceSource source = PerformanceSource();
  final Bridge bridge = Bridge();

  @override
  void dispose() {
    bridge.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: Row(children: [
        NavigationRail(
          backgroundColor: NeuralTheme.surface,
          selectedIndex: selected,
          onDestinationSelected: (index) => setState(() => selected = index),
          labelType: NavigationRailLabelType.all,
          leading: const Padding(padding: EdgeInsets.all(18), child: Icon(Icons.auto_awesome, size: 30)),
          destinations: const [
            NavigationRailDestination(icon: Icon(Icons.home_outlined), label: Text('Home')),
            NavigationRailDestination(icon: Icon(Icons.chat_bubble_outline), label: Text('Workspace')),
            NavigationRailDestination(icon: Icon(Icons.insights_outlined), label: Text('Performance')),
          ],
        ),
        Expanded(child: IndexedStack(index: selected, children: [
          TickerMode(enabled: selected == 0, child: HomePage(onWorkspace: () => setState(() => selected = 1), onPerformance: () => setState(() => selected = 2), animate: widget.connectBackend && selected == 0)),
          if (widget.connectBackend) TickerMode(enabled: selected == 1, child: ChatWorkspace(bridge: bridge))
          else const Center(child: Text('KESARA')),
          PerformancePage(source: source),
        ])),
      ])),
    );
  }
}
