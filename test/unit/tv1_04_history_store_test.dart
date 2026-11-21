/// TV1-04: lưu rồi đọc lại lịch sử / câu sai qua fake không mất.
///
/// Test này bắt lỗi khi repository ghi xuống bộ nhớ nhưng đọc lại lại trả
/// về rỗng (sai khoá lưu trữ, sai định dạng JSON), khiến người dùng tắt app
/// mở lại là mất toàn bộ lịch sử làm bài.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/repositories/history_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_local_store.dart';

void main() {
  group('Lịch sử qua fake lưu trữ', () {
    test('ghi lịch sử rồi đọc lại vẫn còn nguyên', () async {
      final FakeLocalStore store = FakeLocalStore();
      final HistoryRepositoryImpl repository =
          HistoryRepositoryImpl(store: LocalStore(backend: store));

      final Result<void> saved = await repository.addResult(
        QuizResult(
          id: 'session-1',
          timestamp: DateTime(2026, 5, 1, 10),
          totalQuestions: 10,
          correctCount: 8,
          mode: 'practice',
          durationSeconds: 90,
          wrongQuestionIds: const <String>['K01-009', 'K01-010'],
          answers: const <String, String>{'K01-001': 'C'},
        ),
      );
      expect(saved.isSuccess, isTrue);

      final Result<List<QuizResult>> history = await repository.getHistory();
      expect(history.isSuccess, isTrue);
      expect(history.valueOrNull!.length, 1);

      final QuizResult restored = history.valueOrNull!.first;
      expect(restored.id, 'session-1');
      expect(restored.totalQuestions, 10);
      expect(restored.correctCount, 8);
      expect(restored.mode, 'practice');
      expect(restored.wrongQuestionIds, <String>['K01-009', 'K01-010']);
    });

    test('dữ liệu không mất khi "tắt app rồi mở lại"', () async {
      // Lần 1: ghi dữ liệu vào bộ nhớ.
      final FakeLocalStore store = FakeLocalStore();
      final HistoryRepositoryImpl first =
          HistoryRepositoryImpl(store: LocalStore(backend: store));
      await first.addResult(
        QuizResult(
          id: 'session-persist',
          timestamp: DateTime(2026, 5, 2, 8),
          totalQuestions: 20,
          correctCount: 15,
          mode: 'exam',
          wrongQuestionIds: const <String>['K07-120'],
        ),
      );

      // Lần 2: mở lại app -> tạo mới store + repository trên CÙNG bộ nhớ.
      final FakeLocalStore reopened = FakeLocalStore(store.data);
      final HistoryRepositoryImpl second =
          HistoryRepositoryImpl(store: LocalStore(backend: reopened));

      final Result<List<QuizResult>> history = await second.getHistory();
      expect(history.valueOrNull!.length, 1);
      expect(history.valueOrNull!.first.id, 'session-persist');
      expect(history.valueOrNull!.first.correctCount, 15);

      final Result<List<String>> wrong = await second.getWrongQuestionIds();
      expect(wrong.valueOrNull, contains('K07-120'));
    });

    test('danh sách câu sai được gộp và không trùng lặp', () async {
      final FakeLocalStore store = FakeLocalStore();
      final HistoryRepositoryImpl repository =
          HistoryRepositoryImpl(store: LocalStore(backend: store));

      await repository.addResult(
        QuizResult(
          id: 's1',
          timestamp: DateTime(2026, 5, 1),
          totalQuestions: 2,
          correctCount: 0,
          mode: 'practice',
          wrongQuestionIds: const <String>['K01-001', 'K01-002'],
        ),
      );
      await repository.addResult(
        QuizResult(
          id: 's2',
          timestamp: DateTime(2026, 5, 2),
          totalQuestions: 2,
          correctCount: 0,
          mode: 'practice',
          wrongQuestionIds: const <String>['K01-002', 'K01-003'],
        ),
      );

      final Result<List<String>> wrong = await repository.getWrongQuestionIds();
      expect(wrong.valueOrNull!.length, 3,
          reason: 'Câu sai trùng lặp giữa 2 phiên chỉ được lưu 1 lần.');
      expect(wrong.valueOrNull, containsAll(<String>[
        'K01-001',
        'K01-002',
        'K01-003',
      ]));
    });

    test('xóa lịch sử và câu sai thì đọc lại ra rỗng', () async {
      final FakeLocalStore store = FakeLocalStore();
      final HistoryRepositoryImpl repository =
          HistoryRepositoryImpl(store: LocalStore(backend: store));

      await repository.addResult(
        QuizResult(
          id: 's1',
          timestamp: DateTime(2026, 5, 1),
          totalQuestions: 1,
          correctCount: 0,
          mode: 'practice',
          wrongQuestionIds: const <String>['K01-001'],
        ),
      );

      await repository.clearHistory();
      await repository.clearWrongQuestions();

      expect((await repository.getHistory()).valueOrNull, isEmpty);
      expect((await repository.getWrongQuestionIds()).valueOrNull, isEmpty);
    });

    test('lịch sử mới nhất được đặt lên đầu danh sách', () async {
      final FakeLocalStore store = FakeLocalStore();
      final HistoryRepositoryImpl repository =
          HistoryRepositoryImpl(store: LocalStore(backend: store));

      await repository.addResult(
        QuizResult(
          id: 'old',
          timestamp: DateTime(2026, 1, 1),
          totalQuestions: 1,
          correctCount: 1,
          mode: 'practice',
        ),
      );
      await repository.addResult(
        QuizResult(
          id: 'new',
          timestamp: DateTime(2026, 6, 1),
          totalQuestions: 1,
          correctCount: 0,
          mode: 'practice',
        ),
      );

      final Result<List<QuizResult>> history = await repository.getHistory();
      expect(history.valueOrNull!.first.id, 'new');
      expect(history.valueOrNull!.last.id, 'old');
    });

    test('dùng đúng khoá lưu trữ theo đặc tả', () async {
      final FakeLocalStore store = FakeLocalStore();
      final HistoryRepositoryImpl repository =
          HistoryRepositoryImpl(store: LocalStore(backend: store));

      await repository.addResult(
        QuizResult(
          id: 's1',
          timestamp: DateTime(2026, 5, 1),
          totalQuestions: 1,
          correctCount: 0,
          mode: 'practice',
          wrongQuestionIds: const <String>['K01-001'],
        ),
      );

      expect(store.data.containsKey('history_list'), isTrue);
      expect(store.data.containsKey('wrong_question_codes'), isTrue);
    });
  });
}
