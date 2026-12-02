/// Lưu trữ cục bộ bằng SharedPreferences (lịch sử + cài đặt).
library;

import 'dart:convert';

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/models/exam_room.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Key lưu trong SharedPreferences.
abstract class LocalStoreKeys {
  static const String history = 'history_list';
  static const String wrongQuestions = 'wrong_question_codes';
  static const String settings = 'settings';
  static const String examRooms = 'exam_rooms';
  static const String appRole = 'app_role';
  static const String tutorCache = 'tutor_cache';
  static const String questionPageCache = 'question_page_cache_v1';
  static const String pendingAttemptOutbox = 'pending_attempt_outbox_v1';
  static const String spacedRepetition = 'spaced_repetition_schedule_v1';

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
      final raw =
          prefs.getString(LocalStoreKeys.history) ??
          prefs.getString(LocalStoreKeys._legacyHistory);
      if (raw == null || raw.isEmpty) return Result.ok(const []);
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return Result.err(
          const AppError(
            'Lịch sử bị lỗi định dạng.',
            code: AppErrorCode.storage,
          ),
        );
      }
      final items = decoded
          .whereType<Map<String, dynamic>>()
          .map(QuizResult.fromJson)
          .toList();
      return Result.ok(items);
    } catch (_) {
      return Result.err(
        const AppError('Không đọc được lịch sử.', code: AppErrorCode.storage),
      );
    }
  }

  Future<Result<void>> saveHistory(List<QuizResult> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(items.map((e) => e.toJson()).toList());
      await prefs.setString(LocalStoreKeys.history, raw);
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError('Không lưu được lịch sử.', code: AppErrorCode.storage),
      );
    }
  }

  Future<Result<List<ExamRoom>>> loadExamRooms() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(LocalStoreKeys.examRooms);
      if (raw == null || raw.isEmpty) return Result.ok(const []);
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return Result.err(
          const AppError(
            'Danh sách phòng thi bị lỗi định dạng.',
            code: AppErrorCode.storage,
          ),
        );
      }
      return Result.ok(
        decoded
            .whereType<Map>()
            .map((e) => ExamRoom.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
    } catch (_) {
      return Result.err(
        const AppError('Không đọc được phòng thi.', code: AppErrorCode.storage),
      );
    }
  }

  Future<Result<void>> saveExamRooms(List<ExamRoom> rooms) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        LocalStoreKeys.examRooms,
        jsonEncode(rooms.map((e) => e.toJson()).toList()),
      );
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError('Không lưu được phòng thi.', code: AppErrorCode.storage),
      );
    }
  }

  Future<Result<String?>> loadRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return Result.ok(prefs.getString(LocalStoreKeys.appRole));
    } catch (_) {
      return Result.err(
        const AppError('Không đọc được vai trò.', code: AppErrorCode.storage),
      );
    }
  }

  Future<Result<void>> saveRole(String role) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(LocalStoreKeys.appRole, role);
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError('Không lưu được vai trò.', code: AppErrorCode.storage),
      );
    }
  }

  Future<Result<List<Map<String, dynamic>>>> loadTutorCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(LocalStoreKeys.tutorCache);
      if (raw == null || raw.isEmpty) return Result.ok(const []);
      final decoded = jsonDecode(raw);
      if (decoded is! List) return Result.ok(const []);
      return Result.ok(
        decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList(),
      );
    } catch (_) {
      return Result.err(
        const AppError(
          'Không đọc được lịch sử gia sư.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<void>> saveTutorCache(List<Map<String, dynamic>> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(LocalStoreKeys.tutorCache, jsonEncode(items));
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError(
          'Không lưu được lịch sử gia sư.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<Map<String, dynamic>?>> loadQuestionPage(
    String cacheKey,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(LocalStoreKeys.questionPageCache);
      if (raw == null || raw.isEmpty) return Result.ok(null);
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return Result.err(
          const AppError(
            'Bộ nhớ đệm câu hỏi bị lỗi định dạng.',
            code: AppErrorCode.storage,
          ),
        );
      }
      final value = decoded[cacheKey];
      if (value is! Map) return Result.ok(null);
      return Result.ok(Map<String, dynamic>.from(value));
    } catch (_) {
      return Result.err(
        const AppError(
          'Không đọc được bộ nhớ đệm câu hỏi.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<void>> saveQuestionPage(
    String cacheKey,
    Map<String, dynamic> page,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(LocalStoreKeys.questionPageCache);
      final decoded = raw == null || raw.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(raw);
      if (decoded is! Map) {
        return Result.err(
          const AppError(
            'Bộ nhớ đệm câu hỏi bị lỗi định dạng.',
            code: AppErrorCode.storage,
          ),
        );
      }
      final pages = Map<String, dynamic>.from(decoded)..remove(cacheKey);
      pages[cacheKey] = page;
      while (pages.length > 10) {
        pages.remove(pages.keys.first);
      }
      await prefs.setString(
        LocalStoreKeys.questionPageCache,
        jsonEncode(pages),
      );
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError(
          'Không lưu được bộ nhớ đệm câu hỏi.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<List<Map<String, dynamic>>>> loadPendingAttempts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(LocalStoreKeys.pendingAttemptOutbox);
      if (raw == null || raw.isEmpty) return Result.ok(const []);
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return Result.err(
          const AppError(
            'Hàng đợi đồng bộ bị lỗi định dạng.',
            code: AppErrorCode.storage,
          ),
        );
      }

      return Result.ok(
        decoded
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(),
      );
    } catch (_) {
      return Result.err(
        const AppError(
          'Không đọc được hàng đợi đồng bộ.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<void>> enqueueAttempt(Map<String, dynamic> attempt) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await loadPendingAttempts();
      if (current case Err<List<Map<String, dynamic>>>(:final error)) {
        return Result.err(error);
      }
      final entries = (current as Ok<List<Map<String, dynamic>>>).value
          .where(
            (item) =>
                item['request_id'] != attempt['request_id'] ||
                item['student_id'] != attempt['student_id'],
          )
          .toList();
      entries.add(attempt);
      await prefs.setString(
        LocalStoreKeys.pendingAttemptOutbox,
        jsonEncode(entries),
      );
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError(
          'Không thể lưu lượt làm bài chờ đồng bộ.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<void>> removePendingAttempt(
    String requestId, {
    required String studentId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await loadPendingAttempts();
      if (current case Err<List<Map<String, dynamic>>>(:final error)) {
        return Result.err(error);
      }
      final entries = (current as Ok<List<Map<String, dynamic>>>).value
          .where(
            (item) =>
                item['request_id'] != requestId ||
                item['student_id'] != studentId,
          )
          .toList();
      await prefs.setString(
        LocalStoreKeys.pendingAttemptOutbox,
        jsonEncode(entries),
      );
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError(
          'Không thể cập nhật hàng đợi đồng bộ.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<Map<String, Map<String, dynamic>>>>
  loadSpacedRepetitionSchedules() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(LocalStoreKeys.spacedRepetition);
      if (raw == null || raw.isEmpty) return Result.ok(const {});
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return Result.err(
          const AppError(
            'Lịch ôn tập bị lỗi định dạng.',
            code: AppErrorCode.storage,
          ),
        );
      }
      return Result.ok({
        for (final entry in decoded.entries)
          if (entry.value is Map)
            entry.key.toString(): Map<String, dynamic>.from(entry.value as Map),
      });
    } on Exception {
      return Result.err(
        const AppError(
          'Không đọc được lịch ôn tập.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<void>> saveSpacedRepetitionSchedules(
    Map<String, Map<String, dynamic>> schedules,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        LocalStoreKeys.spacedRepetition,
        jsonEncode(schedules),
      );
      return Result.ok(null);
    } on Exception {
      return Result.err(
        const AppError(
          'Không lưu được lịch ôn tập.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<String>> loadLang() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settings = _readSettings(prefs);
      return Result.ok(
        settings['lang']?.toString() ??
            prefs.getString(LocalStoreKeys._legacyLang) ??
            'vi',
      );
    } catch (_) {
      return Result.err(
        const AppError('Không đọc được ngôn ngữ.', code: AppErrorCode.storage),
      );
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
      return Result.err(
        const AppError('Không lưu được ngôn ngữ.', code: AppErrorCode.storage),
      );
    }
  }

  Future<Result<List<int>>> loadWrongQuestionNumbers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list =
          prefs.getStringList(LocalStoreKeys.wrongQuestions) ??
          prefs.getStringList(LocalStoreKeys._legacyWrongQuestions);
      if (list == null || list.isEmpty) return Result.ok(const []);
      final numbers = list
          .map((e) => int.tryParse(e) ?? 0)
          .where((n) => n > 0)
          .toList();
      return Result.ok(numbers);
    } catch (_) {
      return Result.err(
        const AppError(
          'Không đọc được danh sách câu sai.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<void>> saveWrongQuestionNumbers(List<int> numbers) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final strList = numbers.map((e) => e.toString()).toList();
      await prefs.setStringList(LocalStoreKeys.wrongQuestions, strList);
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError(
          'Không lưu được danh sách câu sai.',
          code: AppErrorCode.storage,
        ),
      );
    }
  }

  Future<Result<Map<String, dynamic>>> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return Result.ok(_readSettings(prefs));
    } catch (_) {
      return Result.err(
        const AppError('Không đọc được cài đặt.', code: AppErrorCode.storage),
      );
    }
  }

  Future<Result<void>> saveSettings(Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(LocalStoreKeys.settings, jsonEncode(settings));
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError('Không lưu được cài đặt.', code: AppErrorCode.storage),
      );
    }
  }

  Future<Result<void>> clearSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(LocalStoreKeys.settings);
      await prefs.remove(LocalStoreKeys._legacyLang);
      return Result.ok(null);
    } catch (_) {
      return Result.err(
        const AppError('Không xóa được cài đặt.', code: AppErrorCode.storage),
      );
    }
  }

  Map<String, dynamic> _readSettings(SharedPreferences prefs) {
    final raw = prefs.getString(LocalStoreKeys.settings);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic>
        ? Map.of(decoded)
        : <String, dynamic>{};
  }
}
