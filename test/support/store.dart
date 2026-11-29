import 'package:shared_preferences/shared_preferences.dart';
import 'package:oyunradar/core/storage/local_store.dart';

/// SharedPreferences has no platform implementation in tests, so each test
/// installs its own in-memory store before opening a [LocalStore].
Future<LocalStore> openTestStore([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return LocalStore.open();
}
