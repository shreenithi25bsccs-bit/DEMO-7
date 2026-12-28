import 'package:material_ui/material_ui.dart';

import 'data/store.dart';
import 'data/store_scope.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

class HobbyHuntApp extends StatelessWidget {
  const HobbyHuntApp({super.key, required this.store});

  final HobbyHuntStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final override = store.darkModeOverride;
        return MaterialApp(
          title: 'HobbyHunt',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: override == null
              ? ThemeMode.system
              : (override ? ThemeMode.dark : ThemeMode.light),
          home: HobbyHuntScope(
            store: store,
            child: const AppShell(),
          ),
        );
      },
    );
  }
}
