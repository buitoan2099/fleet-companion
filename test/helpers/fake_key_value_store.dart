import 'package:fleet_companion/shared/storage/shared_prefs_store.dart';

/// [KeyValueStore] trong bộ nhớ – test đọc lại [data] để kiểm tra.
class FakeKeyValueStore implements KeyValueStore {
  FakeKeyValueStore([Map<String, Object>? data]) : data = data ?? {};

  final Map<String, Object> data;

  @override
  String? getString(String key) => data[key] as String?;

  @override
  Future<void> setString(String key, String value) async => data[key] = value;

  @override
  bool? getBool(String key) => data[key] as bool?;

  @override
  Future<void> setBool(String key, {required bool value}) async =>
      data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);
}
