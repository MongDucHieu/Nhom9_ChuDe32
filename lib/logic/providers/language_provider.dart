/// Provider quản lý ngôn ngữ hiển thị của ứng dụng.
library;

import 'package:flutter/foundation.dart';

import '../../core/result.dart';
import '../../data/models/quiz_result.dart';
import '../../l10n/app_strings.dart';
import '../repositories/settings_repository.dart';

/// Quản lý ngôn ngữ hiện tại và đồng bộ với bộ nhớ cục bộ.
///
/// Provider này thay thế phần ngôn ngữ nằm trong `AppState` ở TV1, giữ cho
/// trách nhiệm đổi ngôn ngữ nằm gọn trong một lớp riêng.
class LanguageProvider extends ChangeNotifier {
  /// Tạo provider với [settingsRepository] dùng để lưu/đọc ngôn ngữ.
  LanguageProvider({required this.settingsRepository})
      : _language = AppLanguage.vi;

  /// Khoá lưu cấu hình.
  final SettingsRepository settingsRepository;
  AppLanguage _language;
  bool _initialized = false;

  /// Ngôn ngữ hiện tại.
  AppLanguage get language => _language;

  /// Mã ngôn ngữ hiện tại.
  String get languageCode => _language.code;

  /// Bộ chuỗi hiển thị theo ngôn ngữ hiện tại.
  AppStrings get strings => AppStrings(_language);

  /// Đã nạp ngôn ngữ từ bộ nhớ cục bộ hay chưa.
  bool get initialized => _initialized;

  /// Đọc ngôn ngữ đã lưu từ `shared_preferences`.
  ///
  /// Gọi một lần khi ứng dụng khởi động.
  Future<void> load() async {
    final Result<AppSettings> result = await settingsRepository.getSettings();
    final AppSettings? settings = result.valueOrNull;
    if (settings != null) {
      _language = AppLanguage.fromCode(settings.languageCode);
    }
    _initialized = true;
    notifyListeners();
  }

  /// Đổi ngôn ngữ hiển thị và lưu lại vào bộ nhớ cục bộ.
  ///
  /// Trả về `true` nếu ngôn ngữ đã được thay đổi.
  Future<bool> setLanguage(AppLanguage language) async {
    if (_language == language) return false;
    _language = language;
    notifyListeners();

    final Result<void> saved = await settingsRepository.setLanguage(language.code);
    return saved.isSuccess;
  }

  /// Đổi ngôn ngữ theo mã [code].
  Future<bool> setLanguageCode(String code) =>
      setLanguage(AppLanguage.fromCode(code));

  /// Đặt lại ngôn ngữ về mặc định (Tiếng Việt).
  Future<bool> resetLanguage() => setLanguage(AppLanguage.vi);
}
