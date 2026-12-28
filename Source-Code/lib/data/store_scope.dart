import 'package:flutter/widgets.dart';

import 'store.dart';

/// Simple inherited widget so every screen shares one offline store.
class HobbyHuntScope extends InheritedNotifier<HobbyHuntStore> {
  const HobbyHuntScope({
    super.key,
    required HobbyHuntStore store,
    required super.child,
  }) : super(notifier: store);

  static HobbyHuntStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HobbyHuntScope>()!.notifier!;
}
