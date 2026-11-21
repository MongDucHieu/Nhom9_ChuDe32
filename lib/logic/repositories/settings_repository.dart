/// Hop dong luu tru cau dat ung dung.
library;

import '../../core/result.dart';
import '../../data/models/quiz_result.dart';

/// Interface cua repository cau dat.
abstract interface class SettingsRepository {
  /// Nap cau dat hien tai.
  ///
  /// Neu chua co du lieu luu, tra ve cau dat mac dinh.
  Future<Result<AppSettings>> getSettings();

  /// Luu cau dat.
  Future<Result<void>> saveSettings(AppSettings settings);

  /// Cap nhat ma ngon ngu [languageCode].
  Future<Result<void>> setLanguage(String languageCode);

  /// Cap nhat so cau cua mot bai thi [questionCount].
  Future<Result<void>> setExamQuestionCount(int questionCount);

  /// Cap nhat so phut cho mot bai thi [durationMinutes].
  Future<Result<void>> setExamDurationMinutes(int durationMinutes);

  /// Xoa toan bo cau dat, dua ve mac dinh.
  Future<Result<void>> resetSettings();
}
