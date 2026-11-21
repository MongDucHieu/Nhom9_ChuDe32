/// Fake lưu trữ dùng chung cho unit test.
///
/// Mô phỏng `shared_preferences` bằng một `Map<String, Object>` trong bộ nhớ.
/// Nhờ vậy test có thể "tắt app rồi mở lại" bằng cách tạo một
/// [FakeLocalStore] mới trên **cùng một map** và kiểm tra dữ liệu vẫn còn.
library;

import 'package:bilingual_quiz_app/data/datasources/local_storage_backend.dart';

/// Bộ nhớ giả lưu trữ key-value, tương đương `shared_preferences`.
class FakeLocalStore implements LocalStorageBackend {
  /// Tạo bộ nhớ giả với dữ liệu ban đầu [initialData].
  FakeLocalStore([Map<String, Object>? initialData])
      : data = <String, Object>{...?initialData};

  /// Dữ liệu đang lưu.
  final Map<String, Object> data;

  @override
  Future<String?> getString(String key) async {
    final Object? value = data[key];
    return value is String ? value : null;
  }

  @override
  Future<void> setString(String key, String value) async {
    data[key] = value;
  }

  @override
  Future<bool?> getBool(String key) async {
    final Object? value = data[key];
    return value is bool ? value : null;
  }

  @override
  Future<void> setBool(String key, {required bool value}) async {
    data[key] = value;
  }

  @override
  Future<int?> getInt(String key) async {
    final Object? value = data[key];
    return value is int ? value : null;
  }

  @override
  Future<void> setInt(String key, {required int value}) async {
    data[key] = value;
  }

  @override
  Future<List<String>?> getStringList(String key) async {
    final Object? value = data[key];
    if (value is List<String>) return List<String>.of(value);
    return null;
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    data[key] = List<String>.of(value);
  }

  @override
  Future<void> remove(String key) async {
    data.remove(key);
  }

  @override
  Future<void> clear() async {
    data.clear();
  }
}
