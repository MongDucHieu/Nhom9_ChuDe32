/// Unit test cho [QuizService] và [StatsService].
library;

import 'package:bilingual_quiz_app/data/models/question.dart';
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
      final List<Question> questions = buildSampleQuestions(count: 4);
      final Map<String, String> answers = <String, String>{
        'K01-001': 'A',
        'K01-002': 'A',
        'K01-003': 'A',
        'K01-004': 'B',
      };

      final result = await service.finalize(
        questions: questions,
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

    test('shuffleQuestions không tạo câu trùng lặp', () {
      final QuizService service = QuizService(
        questionRepository: FakeQuestionRepository(),
        historyRepository: FakeHistoryRepository(),
      );
      final List<Question> questions = buildSampleQuestions(count: 10);

      final List<Question> shuffled = service.shuffleQuestions(questions);

      expect(shuffled.length, questions.length);
      expect(shuffled.map((Question q) => q.id).toSet().length, questions.length);
    });

    test('grade chấm điểm và tính tổng', () {
      final QuizService service = QuizService(
        questionRepository: FakeQuestionRepository(),
        historyRepository: FakeHistoryRepository(),
      );
      final List<Question> questions = buildSampleQuestions(count: 4);

      final QuizOutcome outcome = service.grade(
        questions: questions,
        answers: <String, String>{
          'K01-001': 'A', // đúng
          'K01-002': 'B', // sai
          'K01-003': 'A', // đúng
          // K01-004 chưa trả lời -> sai
        },
      );

      expect(outcome.correctCount, 2);
      expect(outcome.wrongCount, 2);
      expect(outcome.total, 4);
      expect(outcome.accuracy, closeTo(0.5, 0.001));
      expect(outcome.score, closeTo(5.0, 0.01));
      expect(outcome.wrongQuestionIds, containsAll(<String>['K01-002', 'K01-004']));
    });

    test('buildBlockSet lọc câu theo mã khối', () async {
      final List<Question> questions = <Question>[
        buildSampleQuestion(id: 'K01-001', number: 1, block: 1),
        buildSampleQuestion(id: 'K01-002', number: 2, block: 1),
        buildSampleQuestion(id: 'K02-003', number: 3, block: 2),
      ];
      final QuizService service = QuizService(
        questionRepository: FakeQuestionRepository(questions: questions),
        historyRepository: FakeHistoryRepository(),
      );

      final result = await service.buildBlockSet(block: 1);

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull?.length, 2);
      expect(result.valueOrNull?.every((Question q) => q.block == 1), isTrue);
    });

    test('buildBlockSet trả Failure khi khối không có câu hỏi', () async {
      final QuizService service = QuizService(
        questionRepository: FakeQuestionRepository(),
        historyRepository: FakeHistoryRepository(),
      );

      final result = await service.buildBlockSet(block: 20);

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull?.code, 'block_not_found');
    });

    test('buildMultiBlockSet gộp nhiều khối', () async {
      final List<Question> questions = <Question>[
        buildSampleQuestion(id: 'K01-001', number: 1, block: 1),
        buildSampleQuestion(id: 'K02-002', number: 2, block: 2),
        buildSampleQuestion(id: 'K03-003', number: 3, block: 3),
      ];
      final QuizService service = QuizService(
        questionRepository: FakeQuestionRepository(questions: questions),
        historyRepository: FakeHistoryRepository(),
      );

      final result = await service.buildMultiBlockSet(blocks: <int>[1, 3]);

      expect(result.valueOrNull?.length, 2);
      expect(
        result.valueOrNull!.map((Question q) => q.block).toSet(),
        <int>{1, 3},
      );
    });

    test('markWrongQuestionResolved xoá câu sai khỏi kho', () async {
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        wrongQuestionIds: <String>['K01-001', 'K01-002'],
      );
      final QuizService service = QuizService(
        questionRepository: FakeQuestionRepository(),
        historyRepository: historyRepository,
      );

      final result = await service.markWrongQuestionResolved('K01-001');

      expect(result.isSuccess, isTrue);
      expect(historyRepository.wrongQuestionIds, <String>['K01-002']);
    });
  });

  group('StatsService', () {
    test('computeStats tổng hợp lịch sử', () async {
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        history: <QuizResult>[
          buildSampleResult(totalQuestions: 10, correctCount: 8),
          buildSampleResult(totalQuestions: 10, correctCount: 6),
        ],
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

    test('computeBlockStats tính % đúng cho 20 khối', () async {
      final List<Question> questions = <Question>[
        buildSampleQuestion(id: 'K01-001', number: 1, block: 1),
        buildSampleQuestion(id: 'K01-002', number: 2, block: 1),
        buildSampleQuestion(id: 'K02-003', number: 3, block: 2),
      ];
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        history: <QuizResult>[
          QuizResult(
            id: 's1',
            timestamp: DateTime(2026, 5, 1),
            totalQuestions: 3,
            correctCount: 2,
            mode: 'practice',
            wrongQuestionIds: const <String>['K01-002'],
            answers: const <String, String>{
              'K01-001': 'A',
              'K01-002': 'B',
              'K02-003': 'A',
            },
          ),
        ],
      );
      final StatsService service = StatsService(
        historyRepository: historyRepository,
        questionRepository: FakeQuestionRepository(questions: questions),
      );

      final result = await service.computeBlockStats();

      expect(result.isSuccess, isTrue);
      final Map<int, BlockStat> stats = result.valueOrNull!;
      expect(stats.length, StatsService.totalBlocks);
      expect(stats[1]!.answered, 2);
      expect(stats[1]!.correct, 1);
      expect(stats[1]!.accuracy, closeTo(0.5, 0.001));
      expect(stats[2]!.answered, 1);
      expect(stats[2]!.correct, 1);
      expect(stats[3]!.answered, 0);
      expect(stats[3]!.accuracy, 0);
    });

    test('computeBlockStats trả Failure khi thiếu questionRepository', () async {
      final StatsService service =
          StatsService(historyRepository: FakeHistoryRepository());

      final result = await service.computeBlockStats();

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull?.code, 'block_stats_unavailable');
    });

    test('computeStatsWithBlocks gộp cả hai', () async {
      final List<Question> questions = <Question>[
        buildSampleQuestion(id: 'K01-001', number: 1, block: 1),
      ];
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        history: <QuizResult>[
          QuizResult(
            id: 's1',
            timestamp: DateTime(2026, 5, 1),
            totalQuestions: 1,
            correctCount: 1,
            mode: 'practice',
            answers: const <String, String>{'K01-001': 'A'},
          ),
        ],
      );
      final StatsService service = StatsService(
        historyRepository: historyRepository,
        questionRepository: FakeQuestionRepository(questions: questions),
      );

      final result = await service.computeStatsWithBlocks();

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull?.totalAnswered, 1);
      expect(result.valueOrNull?.blockStats.length, StatsService.totalBlocks);
      expect(result.valueOrNull?.orderedBlockStats.length,
          StatsService.totalBlocks);
      expect(result.valueOrNull?.orderedBlockStats.first.block, 1);
    });
  });
}
