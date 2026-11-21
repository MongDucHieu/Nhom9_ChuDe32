/// Lớp trừu tượng hoá việc lưu trữ key-value cục bộ.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Bọc quanh `SharedPreferences` để các tầng trên không phụ thuộc trực tiếp
/// vào plugin lưu trữ, thuận tiện cho việc thay thế bằng fake trong test.
class LocalStore {
  /// Tạo cửa hỏ lưu trữ dựa trên [prefs] (mặc định dùng `SharedPreferencesAsync`).
  ///
  /// Đối tượng `SharedPreferencesAsync` được tạo lazily để việc khởi tạo
  /// `LocalStore` không phụ thuộc vào việc plugin lưu trữ đã sẵn sàng hay chưa.
  LocalStore({this.prefs});

  /// Cửa hỏ lưu trữ do người gọi cung cấp (nếu có).
  final SharedPreferencesAsync? prefs;

  SharedPreferencesAsync? _prefs;

  /// Cửa hỏ lưu trữ thực tế, được tạo lazily.
  SharedPreferencesAsync get _store => _prefs ??= prefs ?? SharedPreferencesAsync();

  /// Đọc chuỗi theo [key], trả về `null` nếu không có.
  Future<String?> getString(String key) => _store.getString(key);

  /// Ghi chuỗi.
  Future<void> setString(String key, String value) => _store.setString(key, value);

  /// Đọc bool.
  Future<bool?> getBool(String key) => _store.getBool(key);

  /// Ghi bool.
  Future<void> setBool(String key, {required bool value}) => _store.setBool(key, value);

  /// Đọc số nguyên.
  Future<int?> getInt(String key) => _store.getInt(key);

  /// Ghi số nguyên.
  Future<void> setInt(String key, {required int value}) => _store.setInt(key, value);

  /// Xóa một khoá.
  Future<void> remove(String key) => _store.remove(key);

  /// Xóa toàn bộ dữ liệu đã lưu.
  Future<void> clear() => _store.clear();

  /// Đọc danh sách chuỗi.
  Future<List<String>?> getStringList(String key) => _store.getStringList(key);

  /// Ghi danh sách chuỗi.
  Future<void> setStringList(String key, List<String> value) => _store.setStringList(key, value);

  /// Đọc đối tượng JSON đã mã hoá.
  Future<Map<String, dynamic>?> getJsonMap(String key) async {
    final String? raw = await getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  /// Ghi đối tượng JSON.
  Future<void> setJsonMap(String key, Map<String, dynamic> value) =>
      setString(key, jsonEncode(value));

  /// Đọc danh sách đối tượng JSON đã mã hoá.
  Future<List<Map<String, dynamic>>> getJsonList(String key) async {
    final String? raw = await getString(key);
    if (raw == null || raw.isEmpty) return const <Map<String, dynamic>>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const <Map<String, dynamic>>[];
      return decoded.whereType<Map<String, dynamic>>().toList(growable: false);
    } on FormatException {
      return const <Map<String, dynamic>>[];
    }
  }

  /// Ghi danh sách đối tượng JSON.
  Future<void> setJsonList(String key, List<Map<String, dynamic>> value) =>
      setString(key, jsonEncode(value));
}
