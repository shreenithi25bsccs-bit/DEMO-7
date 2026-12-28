import 'package:material_ui/material_ui.dart';

import '../screens/home_screen.dart';
import '../screens/placeholder_screen.dart';
import '../studio/studio_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  void _openStudio() => setState(() => _tab = 2);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onOpenStudio: _openStudio),
      PlaceholderScreen(
        emoji: '🧩',
        title: 'Your interest quiz',
        subtitle: 'Four playful questions are coming soon to match you with the hobby that fits you best.',
        cta: 'Try Drawing now',
        onCta: _openStudio,
      ),
      const StudioScreen(),
      PlaceholderScreen(
        emoji: '💛',
        title: 'Mood & what suits you',
        subtitle: 'Soon you can log how each activity felt and see which one lifts your mood the most.',
        cta: 'Start with a doodle',
        onCta: _openStudio,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        top: false,
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.quiz_outlined), selectedIcon: Icon(Icons.quiz_rounded), label: 'Quiz'),
          NavigationDestination(icon: Icon(Icons.palette_outlined), selectedIcon: Icon(Icons.palette_rounded), label: 'Play'),
          NavigationDestination(icon: Icon(Icons.mood_outlined), selectedIcon: Icon(Icons.mood_rounded), label: 'Mood'),
        ],
      ),
    );
  }
}
