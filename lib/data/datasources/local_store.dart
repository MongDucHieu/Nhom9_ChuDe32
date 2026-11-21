/// Lưu trữ cục bộ bằng SharedPreferences (lịch sử + cài đặt).
library;

import 'dart:convert';

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Key lưu trong SharedPreferences.
abstract class LocalStoreKeys {
  static const String history = 'history_list';
  static const String wrongQuestions = 'wrong_question_codes';
  static const String settings = 'settings';

  static const String _legacyHistory = 'quiz_history_v1';
  static const String _legacyLang = 'app_lang_v1';
  static const String _legacyWrongQuestions = 'wrong_questions_v1';
}

/// Lớp bọc SharedPreferences để tầng Repository không phụ thuộc trực tiếp plugin.
class LocalStore {
  const LocalStore();

  Future<Result<List<QuizResult>>> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(LocalStoreKeys.history) ??
          prefs.getString(LocalStoreKeys._legacyHistory);
      if (raw == null || raw.isEmpty) return Result.ok(const []);
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return Result.err(const AppError('Lịch sử bị lỗi định dạng.', code: AppErrorCode.storage));
      }
      final items = decoded.whereType<Map<String, dynamic>>().map(QuizResult.fromJson).toList();
      return Result.ok(items);
    } catch (_) {
      return Result.err(const AppError('Không đọc được lịch sử.', code: AppErrorCode.storage));
    }
  }

  Future<Result<void>> saveHistory(List<QuizResult> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(items.map((e) => e.toJson()).toList());
      await prefs.setString(LocalStoreKeys.history, raw);
      return Result.ok(null);
    } catch (_) {
      return Result.err(const AppError('Không lưu được lịch sử.', code: AppErrorCode.storage));
    }
  }

  Future<Result<String>> loadLang() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settings = _readSettings(prefs);
      return Result.ok(settings['lang']?.toString() ??
          prefs.getString(LocalStoreKeys._legacyLang) ??
          'vi');
    } catch (_) {
      return Result.err(const AppError('Không đọc được ngôn ngữ.', code: AppErrorCode.storage));
    }
  }

  Future<Result<void>> saveLang(String lang) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settings = _readSettings(prefs)..['lang'] = lang;
      await prefs.setString(LocalStoreKeys.settings, jsonEncode(settings));
      await prefs.remove(LocalStoreKeys._legacyLang);
      return Result.ok(null);
    } catch (_) {
      return Result.err(const AppError('Không lưu được ngôn ngữ.', code: AppErrorCode.storage));
    }
  }

  Future<Result<List<int>>> loadWrongQuestionNumbers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(LocalStoreKeys.wrongQuestions) ??
          prefs.getStringList(LocalStoreKeys._legacyWrongQuestions);
      if (list == null || list.isEmpty) return Result.ok(const []);
      final numbers = list.map((e) => int.tryParse(e) ?? 0).where((n) => n > 0).toList();
      return Result.ok(numbers);
    } catch (_) {
      return Result.err(const AppError('Không đọc được danh sách câu sai.', code: AppErrorCode.storage));
    }
  }

  Future<Result<void>> saveWrongQuestionNumbers(List<int> numbers) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final strList = numbers.map((e) => e.toString()).toList();
      await prefs.setStringList(LocalStoreKeys.wrongQuestions, strList);
      return Result.ok(null);
    } catch (_) {
      return Result.err(const AppError('Không lưu được danh sách câu sai.', code: AppErrorCode.storage));
    }
  }

  Future<Result<Map<String, dynamic>>> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return Result.ok(_readSettings(prefs));
    } catch (_) {
      return Result.err(const AppError('Không đọc được cài đặt.', code: AppErrorCode.storage));
    }
  }

  Future<Result<void>> saveSettings(Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(LocalStoreKeys.settings, jsonEncode(settings));
      return Result.ok(null);
    } catch (_) {
      return Result.err(const AppError('Không lưu được cài đặt.', code: AppErrorCode.storage));
    }
  }

  Future<Result<void>> clearSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(LocalStoreKeys.settings);
      await prefs.remove(LocalStoreKeys._legacyLang);
      return Result.ok(null);
    } catch (_) {
      return Result.err(const AppError('Không xóa được cài đặt.', code: AppErrorCode.storage));
    }
  }

  Map<String, dynamic> _readSettings(SharedPreferences prefs) {
    final raw = prefs.getString(LocalStoreKeys.settings);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? Map.of(decoded) : <String, dynamic>{};
  }
}
