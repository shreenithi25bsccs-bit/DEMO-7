import 'package:material_ui/material_ui.dart';

import '../data/hobbies.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../data/store_scope.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenStudio});

  final VoidCallback onOpenStudio;

  @override
  Widget build(BuildContext context) {
    final store = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final available = HobbyHuntData.hobbies;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
          sliver: SliverList.list(children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text('HobbyHunt ✨', style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  )),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Toggle light / dark',
                  icon: Icon(theme.brightness == Brightness.dark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_outlined),
                  onPressed: () => store.setDarkMode(theme.brightness != Brightness.dark),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Hi there 👋', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
              'Feeling stuck or bored? Pick something small and fun to try today.',
              style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 22),
            _SparkCard(store: store, onOpenStudio: onOpenStudio),
            const SizedBox(height: 26),
            Text('Three little hobbies', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Easy to start, no experience needed.', style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 14),
          ]),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverList.separated(
            itemCount: available.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _HobbyTile(
              hobby: available[index],
              index: index,
              onOpenStudio: onOpenStudio,
            ),
          ),
        ),
      ],
    );
  }
}

class _SparkCard extends StatelessWidget {
  const _SparkCard({required this.store, required this.onOpenStudio});

  final HobbyHuntStore store;
  final VoidCallback onOpenStudio;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hobby = HobbyHuntData.byId(store.activeHobbyId);
    final done = store.completedDays[hobby.id]?.length ?? 0;
    final progress = done / hobby.challengeDays.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(hobby.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your 7-day ${hobby.name} spark',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text('Day ${done + 1} of 7 • 5 min is enough',
                          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: scheme.primary.withValues(alpha: 0.14),
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onOpenStudio,
              icon: const Icon(Icons.brush_rounded, size: 18),
              label: const Text('Open Drawing Studio'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HobbyTile extends StatelessWidget {
  const _HobbyTile({required this.hobby, required this.index, required this.onOpenStudio});

  final Hobby hobby;
  final int index;
  final VoidCallback onOpenStudio;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ready = hobby.id == 'drawing';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: ready ? onOpenStudio : () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${hobby.name} studio is coming next ✨')),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: hobby.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(hobby.emoji, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hobby.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(hobby.tagline, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    ready
                        ? Text('Ready to play →', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scheme.primary))
                        : Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text('Coming soon', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant)),
                          ),
                  ],
                ),
              ),
              Icon(ready ? Icons.chevron_right_rounded : Icons.auto_awesome_outlined,
                  color: ready ? scheme.primary : scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
