/// Unit test cho [QuizService] và [StatsService].
library;

import 'package:bilingual_quiz_app/logic/services/quiz_service.dart';
import 'package:bilingual_quiz_app/logic/services/stats_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  group('QuizService', () {
    test('buildPracticeSet trả về toàn bộ câu hỏi khi count bằng null', () async {
      final FakeQuestionRepository questionRepository =
          FakeQuestionRepository(questions: buildSampleQuestions(count: 7));
      final QuizService service = QuizService(
        questionRepository: questionRepository,
        historyRepository: FakeHistoryRepository(),
      );

      final result = await service.buildPracticeSet();

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull?.length, 7);
    });

    test('buildExamSet giới hạn số câu', () async {
      final FakeQuestionRepository questionRepository =
          FakeQuestionRepository(questions: buildSampleQuestions(count: 20));
      final QuizService service = QuizService(
        questionRepository: questionRepository,
        historyRepository: FakeHistoryRepository(),
      );

      final result = await service.buildExamSet(count: 5);

      expect(result.valueOrNull?.length, 5);
    });

    test('buildWrongRetrySet lấy đúng các câu đã lưu', () async {
      final FakeQuestionRepository questionRepository =
          FakeQuestionRepository(questions: buildSampleQuestions(count: 3));
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        wrongQuestionIds: <String>['K01-001', 'K01-003'],
      );
      final QuizService service = QuizService(
        questionRepository: questionRepository,
        historyRepository: historyRepository,
      );

      final result = await service.buildWrongRetrySet();

      expect(result.valueOrNull?.length, 2);
      expect(result.valueOrNull?.first.id, 'K01-001');
    });

    test('finalize tính điểm và lưu lịch sử', () async {
      final FakeHistoryRepository historyRepository = FakeHistoryRepository();
      final QuizService service = QuizService(
        questionRepository: FakeQuestionRepository(),
        historyRepository: historyRepository,
      );
      final List<dynamic> questions = buildSampleQuestions(count: 4);
      final Map<String, String> answers = <String, String>{
        'K01-001': 'A',
        'K01-002': 'A',
        'K01-003': 'A',
        'K01-004': 'B',
      };

      final result = await service.finalize(
        questions: questions.cast(),
        answers: answers,
        mode: QuizMode.practice,
        startedAt: DateTime.now(),
      );

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull?.correctCount, 3);
      expect(result.valueOrNull?.wrongCount, 1);
      expect(result.valueOrNull?.wrongQuestionIds, <String>['K01-004']);
      expect(historyRepository.history.length, 1);
    });

    test('shuffleOptions giữ nguyên đáp án đúng', () {
      final QuizService service = QuizService(
        questionRepository: FakeQuestionRepository(),
        historyRepository: FakeHistoryRepository(),
      );

      final shuffled = service.shuffleOptions(buildSampleQuestion());

      expect(shuffled.answer, 'A');
      expect(shuffled.options.length, 4);
    });
  });

  group('StatsService', () {
    test('computeStats tổng hợp lịch sử', () async {
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        history: <dynamic>[
          buildSampleResult(totalQuestions: 10, correctCount: 8),
          buildSampleResult(totalQuestions: 10, correctCount: 6),
        ].cast(),
      );
      final StatsService service = StatsService(historyRepository: historyRepository);

      final result = await service.computeStats();

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull?.totalAnswered, 20);
      expect(result.valueOrNull?.totalCorrect, 14);
      expect(result.valueOrNull?.sessionCount, 2);
      expect(result.valueOrNull?.averageAccuracy, closeTo(0.7, 0.001));
    });

    test('computeStats xử lý lịch sử rỗng', () async {
      final StatsService service =
          StatsService(historyRepository: FakeHistoryRepository());

      final result = await service.computeStats();

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull?.totalAnswered, 0);
      expect(result.valueOrNull?.averageAccuracy, 0);
    });
  });
}
