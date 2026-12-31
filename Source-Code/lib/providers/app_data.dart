import '../services/local_store.dart';
import 'app_settings.dart';
import 'community_store.dart';
import 'respite_store.dart';
import 'task_store.dart';
import 'wellbeing_store.dart';

/// Opens the on-device store and loads every feature's saved data.
///
/// Called once from `main()` before the first frame. Tests can call it again
/// with mocked preferences to simulate an app restart.
Future<void> bootstrapAppData() async {
  final store = await LocalStore.open();
  appSettings.hydrate(store);
  respiteStore.hydrate(store);
  taskStore.hydrate(store);
  communityStore.hydrate(store);
  wellbeingStore.hydrate(store);
}
