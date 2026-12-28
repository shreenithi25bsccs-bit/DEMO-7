import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = HobbyHuntStore();
  await store.load();
  runApp(HobbyHuntApp(store: store));
}
