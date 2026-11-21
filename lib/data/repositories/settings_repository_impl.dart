/// Hiện thực [SettingsRepository] lưu cài đặt vào bộ nhớ cục bộ.
library;

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/datasources/local_store.dart';
import '../../data/models/quiz_result.dart';
import '../../logic/repositories/settings_repository.dart';

/// Hiện thực repository cài đặt.
class SettingsRepositoryImpl implements SettingsRepository {
  /// Tạo repository với [store].
  SettingsRepositoryImpl({required this.store});

  /// Khoá lưu cài đặt.
  static const String settingsKey = 'app_settings_v1';

  /// Bộ nhớ cục bộ dùng để lưu cài đặt.
  final LocalStore store;

  @override
  Future<Result<AppSettings>> getSettings() async {
    try {
      final Map<String, dynamic>? raw = await store.getJsonMap(settingsKey);
      if (raw == null) {
        return Success<AppSettings>(const AppSettings());
      }
      return Success<AppSettings>(AppSettings.fromJson(raw));
    } catch (error) {
      return Failure<AppSettings>(
        AppError.storage(
          message: 'Unable to read settings: $error',
          code: 'settings_read_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> saveSettings(AppSettings settings) async {
    try {
      await store.setJsonMap(settingsKey, settings.toJson());
      return const Success<void>(null);
    } catch (error) {
      return Failure<void>(
        AppError.storage(
          message: 'Unable to save settings: $error',
          code: 'settings_write_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> setLanguage(String languageCode) async {
    final Result<AppSettings> current = await getSettings();
    final AppSettings settings = current.valueOrNull ?? const AppSettings();
    return saveSettings(settings.copyWith(languageCode: languageCode));
  }

  @override
  Future<Result<void>> resetSettings() async {
    try {
      await store.remove(settingsKey);
      return const Success<void>(null);
    } catch (error) {
      return Failure<void>(
        AppError.storage(
          message: 'Unable to reset settings: $error',
          code: 'settings_reset_failed',
          cause: error,
        ),
      );
    }
  }
}
