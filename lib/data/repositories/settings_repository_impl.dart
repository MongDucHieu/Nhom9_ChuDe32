/// Hien thuc [SettingsRepository] luu cau dat vao bo nho cuc bo.
///
/// Moi thao tac ghi deu co try/catch. Khi that bai, tra ve [Failure] voi
/// thong diep tieng Viet than thien de UI hien thi duoc ngay.
library;

import 'package:flutter/foundation.dart' show debugPrint;

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/datasources/local_store.dart';
import '../../data/models/quiz_result.dart';
import '../../logic/repositories/settings_repository.dart';

/// Hien thuc repository cau dat.
class SettingsRepositoryImpl implements SettingsRepository {
  /// Tao repository voi [store].
  SettingsRepositoryImpl({required this.store});

  /// Khoa luu cau dat.
  static const String settingsKey = LocalStore.settingsKey;

  /// Bo nho cuc bo dung de luu cau dat.
  final LocalStore store;

  @override
  Future<Result<AppSettings>> getSettings() async {
    try {
      final Map<String, dynamic>? raw = await store.readSettings();
      if (raw == null) {
        return Success<AppSettings>(const AppSettings());
      }
      return Success<AppSettings>(AppSettings.fromJson(raw));
    } catch (error) {
      debugPrint('[SettingsRepositoryImpl] Khong doc duoc cau dat: $error');
      return Failure<AppSettings>(
        AppError.storage(
          message: 'Không thể đọc cài đặt. Vui lòng thử lại sau.',
          code: 'settings_read_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> saveSettings(AppSettings settings) async {
    try {
      await store.writeSettings(settings.toJson());
      return const Success<void>(null);
    } catch (error) {
      debugPrint('[SettingsRepositoryImpl] Khong ghi duoc cau dat: $error');
      return Failure<void>(
        AppError.storage(
          message: 'Không thể lưu cài đặt. Vui lòng thử lại sau.',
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
  Future<Result<void>> setExamQuestionCount(int questionCount) async {
    if (questionCount < 1 || questionCount > 300) {
      return const Failure<void>(
        AppError.data(
          message: 'Số câu phải nằm trong khoảng 1 đến 300.',
          code: 'settings_invalid_question_count',
        ),
      );
    }
    final Result<AppSettings> current = await getSettings();
    final AppSettings settings = current.valueOrNull ?? const AppSettings();
    return saveSettings(settings.copyWith(examQuestionCount: questionCount));
  }

  @override
  Future<Result<void>> setExamDurationMinutes(int durationMinutes) async {
    if (durationMinutes < 1 || durationMinutes > 180) {
      return const Failure<void>(
        AppError.data(
          message: 'Số phút phải nằm trong khoảng 1 đến 180.',
          code: 'settings_invalid_duration',
        ),
      );
    }
    final Result<AppSettings> current = await getSettings();
    final AppSettings settings = current.valueOrNull ?? const AppSettings();
    return saveSettings(settings.copyWith(examDurationMinutes: durationMinutes));
  }

  @override
  Future<Result<void>> resetSettings() async {
    try {
      await store.clearSettings();
      return const Success<void>(null);
    } catch (error) {
      debugPrint('[SettingsRepositoryImpl] Khong dat lai duoc cau dat: $error');
      return Failure<void>(
        AppError.storage(
          message: 'Không thể đặt lại cài đặt. Vui lòng thử lại sau.',
          code: 'settings_reset_failed',
          cause: error,
        ),
      );
    }
  }
}
