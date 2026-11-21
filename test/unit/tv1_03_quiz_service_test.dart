/// TV1-03: trộn câu không trùng, chấm điểm đúng.
///
/// Test này bắt lỗi khi hàm xáo trộn trả về câu trùng lặp (làm người dùng
/// gặp lại câu cũ), hoặc khi chấm điểm tính nhầm câu chưa trả lời là đúng.
library;

import 'dart:math';

import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/logic/services/quiz_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  QuizService buildService({
    required FakeQuestionRepository questionRepository,
    FakeHistoryRepository? historyRepository,
    int seed = 7,
  }) {
    return QuizService(
      questionRepository: questionRepository,
      historyRepository: historyRepository ?? FakeHistoryRepository(),
      random: Random(seed),
    );
  }

  group('Xáo trộn câu hỏi', () {
    test('trộn câu không sinh câu trùng lặp', () {
      final List<Question> questions = buildSampleQuestions(count: 20);
      final QuizService service = buildService(
        questionRepository: FakeQuestionRepository(questions: questions),
      );

      final List<Question> shuffled = service.shuffleQuestions(questions);

      expect(shuffled.length, questions.length);
      expect(
        shuffled.map((Question q) => q.id).toSet().length,
        questions.length,
        reason: 'Mỗi câu phải xuất hiện đúng một lần sau khi trộn.',
      );
    });

    test('trộn nhiều lần vẫn không mất hay thêm câu nào', () {
      final List<Question> questions = buildSampleQuestions(count: 30);
      final QuizService service = buildService(
        questionRepository: FakeQuestionRepository(questions: questions),
      );
      final Set<String> original =
          questions.map((Question q) => q.id).toSet();

      for (int i = 0; i < 20; i++) {
        final List<Question> shuffled = service.shuffleQuestions(questions);
        expect(shuffled.map((Question q) => q.id).toSet(), original);
      }
    });

    test('trộn đáp án giữ nguyên đáp án đúng và đủ 4 lựa chọn', () {
      final QuizService service = buildService(
        questionRepository: FakeQuestionRepository(),
      );
      final Question question = buildSampleQuestion(answer: 'C');

      final Question shuffled = service.shuffleOptions(question);

      expect(shuffled.answer, 'C');
      expect(shuffled.options.length, question.options.length);
      expect(
        shuffled.options.map((QuestionOption o) => o.label).toSet(),
        <String>{'A', 'B', 'C', 'D'},
      );
      expect(shuffled.id, question.id);
    });

    test('xáo trộn đáp án của cả bộ giữ nguyên đáp án đúng từng câu', () {
      final List<Question> questions = <Question>[
        buildSampleQuestion(id: 'K01-001', number: 1, answer: 'A'),
        buildSampleQuestion(id: 'K01-002', number: 2, answer: 'B'),
        buildSampleQuestion(id: 'K01-003', number: 3, answer: 'D'),
      ];
      final QuizService service = buildService(
        questionRepository: FakeQuestionRepository(questions: questions),
      );

      final List<Question> shuffled = service.shuffleAllOptions(questions);

      expect(shuffled[0].answer, 'A');
      expect(shuffled[1].answer, 'B');
      expect(shuffled[2].answer, 'D');
    });
  });

  group('Chấm điểm', () {
    test('chấm đúng số câu đúng và câu sai', () {
      final QuizService service = buildService(
        questionRepository: FakeQuestionRepository(),
      );
      final List<Question> questions = buildSampleQuestions(count: 4);

      final QuizOutcome outcome = service.grade(
        questions: questions,
        answers: <String, String>{
          'K01-001': 'A', // đúng
          'K01-002': 'B', // sai
          'K01-003': 'A', // đúng
          'K01-004': 'A', // đúng
        },
      );

      expect(outcome.total, 4);
      expect(outcome.correctCount, 3);
      expect(outcome.wrongCount, 1);
      expect(outcome.accuracy, closeTo(0.75, 0.001));
      expect(outcome.score, closeTo(7.5, 0.01));
      expect(outcome.wrongQuestionIds, <String>['K01-002']);
    });

    test('câu chưa trả lời bị tính là sai chứ không phải đúng', () {
      final QuizService service = buildService(
        questionRepository: FakeQuestionRepository(),
      );
      final List<Question> questions = buildSampleQuestions(count: 3);

      final QuizOutcome outcome = service.grade(
        questions: questions,
        answers: <String, String>{'K01-001': 'A'},
      );

      expect(outcome.correctCount, 1);
      expect(outcome.wrongCount, 2);
      expect(outcome.wrongQuestionIds, <String>['K01-002', 'K01-003']);
    });

    test('trả lời sai vẫn bị ghi vào danh sách câu sai', () async {
      final FakeHistoryRepository historyRepository = FakeHistoryRepository();
      final QuizService service = buildService(
        questionRepository: FakeQuestionRepository(),
        historyRepository: historyRepository,
      );
      final List<Question> questions = buildSampleQuestions(count: 3);

      await service.finalize(
        questions: questions,
        answers: <String, String>{
          'K01-001': 'A',
          'K01-002': 'B',
          'K01-003': 'C',
        },
        mode: QuizMode.practice,
        startedAt: DateTime.now(),
      );

      expect(historyRepository.history.first.correctCount, 1);
      expect(
        historyRepository.history.first.wrongQuestionIds,
        <String>['K01-002', 'K01-003'],
      );
      expect(
        historyRepository.wrongQuestionIds,
        containsAll(<String>['K01-002', 'K01-003']),
      );
    });

    test('điểm thang 10 tính đúng khi trả lời hết đúng', () {
      final QuizService service = buildService(
        questionRepository: FakeQuestionRepository(),
      );
      final List<Question> questions = buildSampleQuestions(count: 10);

      final QuizOutcome outcome = service.grade(
        questions: questions,
        answers: <String, String>{
          for (final Question q in questions) q.id: 'A',
        },
      );

      expect(outcome.correctCount, 10);
      expect(outcome.accuracy, 1.0);
      expect(outcome.score, 10.0);
      expect(outcome.wrongQuestionIds, isEmpty);
    });
  });
}
