/// Lớp trừu tượng hoá việc lưu trữ key-value cục bộ.
///
/// Tách backend ra khỏi [LocalStore] để có thể thay bằng bản triển khai in-memory
/// trong unit test, mô phỏng việc "tắt app rồi mở lại" mà không cần plugin
/// native.
library;

/// Backend lưu trữ key-value.
abstract interface class LocalStorageBackend {
  /// Đọc chuỗi theo [key], trả về `null` nếu không có.
  Future<String?> getString(String key);

  /// Ghi chuỗi.
  Future<void> setString(String key, String value);

  /// Đọc bool.
  Future<bool?> getBool(String key);

  /// Ghi bool.
  Future<void> setBool(String key, {required bool value});

  /// Đọc số nguyên.
  Future<int?> getInt(String key);

  /// Ghi số nguyên.
  Future<void> setInt(String key, {required int value});

  /// Đọc danh sách chuỗi.
  Future<List<String>?> getStringList(String key);

  /// Ghi danh sách chuỗi.
  Future<void> setStringList(String key, List<String> value);

  /// Xóa một khoá.
  Future<void> remove(String key);

  /// Xóa toàn bộ dữ liệu.
  Future<void> clear();
}

/// Backend lưu trữ trong bộ nhớ (dùng cho test và fallback).
class InMemoryStorageBackend implements LocalStorageBackend {
  /// Tạo backend với dữ liệu ban đầu [initialData].
  InMemoryStorageBackend([Map<String, Object>? initialData])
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
