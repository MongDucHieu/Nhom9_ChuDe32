/// Lop truong hoa viec luu tru key-value cuc bo.
///
/// Lop nay boc quanh `shared_preferences` de cac tang tren khong phu thuoc
/// truc tiep vao plugin luu tru, thuan tien cho viec thay the bang fake trong
/// test.
///
/// Cac khoa luu tru duoc quy dinh ro rang va duy tri trong class:
/// - [historyKey]         : danh sach `QuizResult` (JSON list)
/// - [wrongQuestionCodesKey] : danh sach ma cau sai (list string `K..`)
/// - [settingsKey]        : cau hinh ung dung (JSON map)
library;

import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';

import 'local_storage_backend.dart';

export 'local_storage_backend.dart';

/// Lop bao quanh `SharedPreferences`.
class LocalStore {
  /// Tao cua ho luu tru dua tren backend [backend].
  ///
  /// Neu [backend] khong duoc cung cap, mac dinh dung `SharedPreferencesAsync`.
  /// [prefs] van duoc giu lai de tuong thich voi code cu va de test.
  LocalStore({this.backend, this.prefs});

  /// Khoa luu danh sach lich su lam bai.
  static const String historyKey = 'history_list';

  /// Khoa luu danh sach ma cau sai.
  static const String wrongQuestionCodesKey = 'wrong_question_codes';

  /// Khoa luu cau hinh ung dung.
  static const String settingsKey = 'settings';

  /// Tien to log de de loc khi debug.
  static const String logTag = '[LocalStore]';

  /// Cua ho luu tru do nguoi goi cung cap (neu co).
  final SharedPreferencesAsync? prefs;

  /// Backend luu tru dung cho unit test (neu co).
  ///
  /// Neu `null`, [LocalStore] se dung `SharedPreferencesAsync`.
  final LocalStorageBackend? backend;

  SharedPreferencesAsync? _prefs;

  /// Backend luu tru thuc te.
  ///
  /// Neu khong co backend injected thi dung `SharedPreferencesAsync`, duoc tao
  /// lazily de viec khoi tao `LocalStore` khong phu thuoc vao viec plugin luu
  /// tru da san sang hay chua.
  LocalStorageBackend get _store {
    final LocalStorageBackend? injected = backend;
    if (injected != null) return injected;
    return _sharedPreferencesBackend;
  }

  /// Adapter boc `SharedPreferencesAsync` thanh backend.
  late final LocalStorageBackend _sharedPreferencesBackend =
      _SharedPreferencesBackend(_prefs ??= prefs ?? SharedPreferencesAsync());

  // ------------------------------------------------------------------
  // Doc/ghi co ban
  // ------------------------------------------------------------------

  /// Doc chuoi theo [key], tra ve `null` neu khong co.
  Future<String?> getString(String key) => _store.getString(key);

  /// Ghi chuoi.
  Future<void> setString(String key, String value) =>
      _store.setString(key, value);

  /// Doc bool.
  Future<bool?> getBool(String key) => _store.getBool(key);

  /// Ghi bool.
  Future<void> setBool(String key, {required bool value}) =>
      _store.setBool(key, value: value);

  /// Doc so nguyen.
  Future<int?> getInt(String key) => _store.getInt(key);

  /// Ghi so nguyen.
  Future<void> setInt(String key, {required int value}) =>
      _store.setInt(key, value: value);

  /// Xoa mot khoa.
  Future<void> remove(String key) => _store.remove(key);

  /// Xoa toan bo du lieu da luu.
  Future<void> clear() => _store.clear();

  /// Doc danh sach chuoi.
  Future<List<String>?> getStringList(String key) => _store.getStringList(key);

  /// Ghi danh sach chuoi.
  Future<void> setStringList(String key, List<String> value) =>
      _store.setStringList(key, value);

  /// Doc doi tuong JSON da ma hoa.
  ///
  /// Tra ve `null` neu gia tri khong ton tai hoac JSON khong hop le.
  Future<Map<String, dynamic>?> getJsonMap(String key) async {
    final String? raw = await getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException catch (error) {
      debugPrint('$logTag JSON khong hop le o khoa "$key": $error');
      return null;
    }
  }

  /// Ghi doi tuong JSON.
  Future<void> setJsonMap(String key, Map<String, dynamic> value) =>
      setString(key, jsonEncode(value));

  /// Doc danh sach doi tuong JSON da ma hoa.
  ///
  /// Cac phan tu khong phai map se bi bo qua. Neu JSON hong, tra ve danh sach
  /// rong thay vi nem loi ra tang UI.
  Future<List<Map<String, dynamic>>> getJsonList(String key) async {
    final String? raw = await getString(key);
    if (raw == null || raw.isEmpty) return const <Map<String, dynamic>>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const <Map<String, dynamic>>[];
      return decoded.whereType<Map<String, dynamic>>().toList(growable: false);
    } on FormatException catch (error) {
      debugPrint('$logTag JSON khong hop le o khoa "$key": $error');
      return const <Map<String, dynamic>>[];
    }
  }

  /// Ghi danh sach doi tuong JSON.
  Future<void> setJsonList(String key, List<Map<String, dynamic>> value) =>
      setString(key, jsonEncode(value));

  // ------------------------------------------------------------------
  // Lich su lam bai
  // ------------------------------------------------------------------

  /// Doc danh sach lich su lam bai (moi nhat truoc).
  Future<List<Map<String, dynamic>>> readHistory() => getJsonList(historyKey);

  /// Ghi danh sach lich su lam bai.
  Future<void> writeHistory(List<Map<String, dynamic>> value) =>
      setJsonList(historyKey, value);

  /// Xoa lich su lam bai.
  Future<void> clearHistory() => remove(historyKey);

  // ------------------------------------------------------------------
  // Danh sach cau sai
  // ------------------------------------------------------------------

  /// Doc danh sach ma cau sai.
  Future<List<String>> readWrongQuestionCodes() async {
    final List<String>? codes = await getStringList(wrongQuestionCodesKey);
    if (codes == null) return const <String>[];
    return codes.where((String code) => code.isNotEmpty).toList(growable: false);
  }

  /// Ghi danh sach ma cau sai.
  Future<void> writeWrongQuestionCodes(List<String> value) =>
      setStringList(wrongQuestionCodesKey, value);

  /// Xoa danh sach ma cau sai.
  Future<void> clearWrongQuestionCodes() => remove(wrongQuestionCodesKey);

  // ------------------------------------------------------------------
  // Cau hinh
  // ------------------------------------------------------------------

  /// Doc cau hinh ung dung.
  Future<Map<String, dynamic>?> readSettings() => getJsonMap(settingsKey);

  /// Ghi cau hinh ung dung.
  Future<void> writeSettings(Map<String, dynamic> value) =>
      setJsonMap(settingsKey, value);

  /// Xoa cau hinh ung dung.
  Future<void> clearSettings() => remove(settingsKey);

  // ------------------------------------------------------------------
  // Tien ich
  // ------------------------------------------------------------------

  /// Xoa toan bo du lieu cua ung dung (lich su, cau sai, cau hinh).
  Future<void> clearAll() async {
    await clearHistory();
    await clearWrongQuestionCodes();
    await clearSettings();
  }
}

/// Adapter boc `SharedPreferencesAsync` thanh [LocalStorageBackend].
class _SharedPreferencesBackend implements LocalStorageBackend {
  _SharedPreferencesBackend(this._prefs);

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<bool?> getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, {required bool value}) =>
      _prefs.setBool(key, value);

  @override
  Future<int?> getInt(String key) => _prefs.getInt(key);

  @override
  Future<void> setInt(String key, {required int value}) =>
      _prefs.setInt(key, value);

  @override
  Future<List<String>?> getStringList(String key) => _prefs.getStringList(key);

  @override
  Future<void> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);

  @override
  Future<void> clear() => _prefs.clear();
}
