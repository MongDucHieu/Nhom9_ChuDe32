/// Unit-test TV3: lưu mặc định Thi thử và xóa dữ liệu từ SettingsProvider.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/logic/providers/settings_provider.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/wrong_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore extends LocalStore {
  Map<String, dynamic> settings = {};
  @override
  Future<Result<Map<String, dynamic>>> loadSettings() async =>
      Result.ok(settings);
  @override
  Future<Result<void>> saveSettings(Map<String, dynamic> value) async {
    settings = Map.of(value);
    return Result.ok(null);
  }

  @override
  Future<Result<void>> clearSettings() async {
    settings = {};
    return Result.ok(null);
  }
}

class _History implements HistoryRepository {
  _History(this.items);
  final List<QuizResult> items;
  @override
  Future<Result<void>> addResult(QuizResult result) async => Result.ok(null);
  @override
  Future<Result<void>> clear() async {
    items.clear();
    return Result.ok(null);
  }

  @override
  Future<Result<List<QuizResult>>> getHistory() async => Result.ok(items);
}

class _Wrong implements WrongRepository {
  _Wrong(this.items);
  final List<int> items;
  @override
  Future<Result<void>> addWrongQuestion(
    int questionNumber, {
    String? codeId,
  }) async => Result.ok(null);
  @override
  Future<Result<void>> clear() async {
    items.clear();
    return Result.ok(null);
  }

  @override
  Future<Result<List<int>>> getWrongQuestionNumbers() async => Result.ok(items);
  @override
  Future<Result<void>> removeWrongQuestion(
    int questionNumber, {
    String? codeId,
  }) async => Result.ok(null);
}

void main() {
  test('lưu mặc định Thi thử và reset toàn bộ dữ liệu', () async {
    final store = _MemoryStore();
    final history = _History([
      const QuizResult(
        id: '1',
        dateIso: '',
        mode: 'exam',
        total: 1,
        correct: 1,
        questionNumbers: [1],
        wrongNumbers: [],
      ),
    ]);
    final wrong = _Wrong([2, 3]);
    final provider = SettingsProvider(
      store: store,
      historyRepository: history,
      wrongRepository: wrong,
    );
    await provider.load();
    expect(provider.historyCount, 1);
    await provider.setExamQuestionCount(30);
    await provider.setExamMinutes(45);
    expect(store.settings, {'examQuestionCount': 30, 'examMinutes': 45});
    await provider.resetAll();
    expect(provider.historyCount, 0);
    expect(provider.wrongQuestionCount, 0);
    expect(provider.examQuestionCount, 20);
    expect(provider.examMinutes, 15);
    provider.dispose();
  });
}
