/// Hợp đồng lưu trữ cài đặt ứng dụng.
library;

import '../../core/result.dart';
import '../../data/models/quiz_result.dart';

/// Interface của repository cài đặt.
abstract interface class SettingsRepository {
  /// Nạp cài đặt hiện tại.
  Future<Result<AppSettings>> getSettings();

  /// Lưu cài đặt.
  Future<Result<void>> saveSettings(AppSettings settings);

  /// Cập nhật mã ngôn ngữ [languageCode].
  Future<Result<void>> setLanguage(String languageCode);

  /// Xóa toàn bộ cài đặt, đưa về mặc định.
  Future<Result<void>> resetSettings();

  /// TODO(tv2): bổ sung tuỳ chọn "chủ đề yêu thích" và "giữ điểm mục đích"
  /// để người dùng có thể luyện riêng một phần bộ đề.
}
