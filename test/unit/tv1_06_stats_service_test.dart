/// TV1-06: % đúng theo khối và tổng quan tính đúng.
///
/// Test này bắt lỗi khi tỉ lệ đúng theo khối bị tính sai (chia nhầm mẫu số,
/// hoặc gộp nhầm câu của khối khác) và khi số liệu tổng quan không khớp với
/// tổng các phiên đã làm.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/logic/services/stats_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  /// Tạo một câu hỏi thuộc [block] với mã `K{block}-...`.
  Question questionOfBlock(int block, int index, {String answer = 'A'}) {
    return Question(
      id: 'K${block.toString().padLeft(2, '0')}-'
          '${index.toString().padLeft(3, '0')}',
      number: block * 100 + index,
      viQuestion: 'Câu $block-$index',
      enQuestion: 'Question $block-$index',
      options: const <QuestionOption>[
        QuestionOption(label: 'A', vi: 'A', en: 'A'),
        QuestionOption(label: 'B', vi: 'B', en: 'B'),
      ],
      answer: answer,
      block: block,
      level: 'remember',
    );
  }

  group('Tổng quan', () {
    test('tính đúng tổng số câu, số câu đúng và số phiên', () async {
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        history: <QuizResult>[
          buildSampleResult(totalQuestions: 10, correctCount: 8),
          buildSampleResult(totalQuestions: 20, correctCount: 12),
        ],
      );
      final StatsService service =
          StatsService(historyRepository: historyRepository);

      final Result<QuizStats> result = await service.computeStats();

      expect(result.isSuccess, isTrue);
      final QuizStats stats = result.valueOrNull!;
      expect(stats.totalAnswered, 30);
      expect(stats.totalCorrect, 20);
      expect(stats.totalWrong, 10);
      expect(stats.sessionCount, 2);
      expect(stats.overallAccuracy, closeTo(20 / 30, 0.001));
      expect(stats.averageAccuracy, closeTo(20 / 30, 0.001));
    });

    test('lịch sử rỗng thì trả về số 0, không chia 0', () async {
      final StatsService service =
          StatsService(historyRepository: FakeHistoryRepository());

      final Result<QuizStats> result = await service.computeStats();

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.totalAnswered, 0);
      expect(result.valueOrNull!.averageAccuracy, 0);
      expect(result.valueOrNull!.overallAccuracy, 0);
    });

    test('chuỗi đúng tốt nhất được tính theo thứ tự trả lời', () async {
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        history: <QuizResult>[
          QuizResult(
            id: 's1',
            timestamp: DateTime(2026, 5, 1),
            totalQuestions: 5,
            correctCount: 3,
            mode: 'practice',
            wrongQuestionIds: const <String>['K01-002'],
            answers: const <String, String>{
              'K01-001': 'A',
              'K01-002': 'B',
              'K01-003': 'A',
              'K01-004': 'A',
              'K01-005': 'A',
            },
          ),
        ],
      );
      final StatsService service =
          StatsService(historyRepository: historyRepository);

      final Result<QuizStats> result = await service.computeStats();

      expect(result.valueOrNull!.bestStreak, 3);
    });
  });

  group('% đúng theo khối', () {
    test('tính đúng phần trăm đúng của từng khối', () async {
      // Khối 1: 2 câu, đúng 1 (50%). Khối 2: 4 câu, đúng 3 (75%).
      final List<Question> questions = <Question>[
        questionOfBlock(1, 1),
        questionOfBlock(1, 2),
        questionOfBlock(2, 1),
        questionOfBlock(2, 2),
        questionOfBlock(2, 3),
        questionOfBlock(2, 4),
      ];
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        history: <QuizResult>[
          QuizResult(
            id: 's1',
            timestamp: DateTime(2026, 5, 1),
            totalQuestions: 6,
            correctCount: 4,
            mode: 'practice',
            wrongQuestionIds: const <String>['K01-002'],
            answers: const <String, String>{
              'K01-001': 'A',
              'K01-002': 'B',
              'K02-001': 'A',
              'K02-002': 'A',
              'K02-003': 'A',
              'K02-004': 'B',
            },
          ),
        ],
      );
      final StatsService service = StatsService(
        historyRepository: historyRepository,
        questionRepository: FakeQuestionRepository(questions: questions),
      );

      final Result<Map<int, BlockStat>> result =
          await service.computeBlockStats();

      expect(result.isSuccess, isTrue);
      final Map<int, BlockStat> stats = result.valueOrNull!;

      expect(stats[1]!.answered, 2);
      expect(stats[1]!.correct, 1);
      expect(stats[1]!.accuracy, closeTo(0.5, 0.001));
      expect(stats[1]!.accuracyPercent, closeTo(50, 0.01));

      expect(stats[2]!.answered, 4);
      expect(stats[2]!.correct, 3);
      expect(stats[2]!.accuracy, closeTo(0.75, 0.001));
      expect(stats[2]!.accuracyPercent, closeTo(75, 0.01));
    });

    test('luôn trả về đủ 20 khối, khối chưa làm có tỉ lệ 0', () async {
      final StatsService service = StatsService(
        historyRepository: FakeHistoryRepository(),
        questionRepository: FakeQuestionRepository(
          questions: <Question>[questionOfBlock(1, 1)],
        ),
      );

      final Result<Map<int, BlockStat>> result =
          await service.computeBlockStats();

      expect(result.valueOrNull!.length, 20);
      expect(result.valueOrNull![5]!.answered, 0);
      expect(result.valueOrNull![5]!.accuracy, 0);
    });

    test('câu trả lời sai vẫn được tính vào mẫu số của khối', () async {
      final List<Question> questions = <Question>[
        questionOfBlock(3, 1),
        questionOfBlock(3, 2),
      ];
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        history: <QuizResult>[
          QuizResult(
            id: 's1',
            timestamp: DateTime(2026, 5, 1),
            totalQuestions: 2,
            correctCount: 0,
            mode: 'practice',
            wrongQuestionIds: const <String>['K03-001', 'K03-002'],
            answers: const <String, String>{
              'K03-001': 'B',
              'K03-002': 'B',
            },
          ),
        ],
      );
      final StatsService service = StatsService(
        historyRepository: historyRepository,
        questionRepository: FakeQuestionRepository(questions: questions),
      );

      final Result<Map<int, BlockStat>> result =
          await service.computeBlockStats();

      expect(result.valueOrNull![3]!.answered, 2);
      expect(result.valueOrNull![3]!.correct, 0);
      expect(result.valueOrNull![3]!.accuracy, 0);
    });

    test('computeStatsWithBlocks gộp cả tổng quan lẫn tiến độ 20 khối', () async {
      final List<Question> questions = <Question>[
        questionOfBlock(1, 1),
        questionOfBlock(2, 1),
      ];
      final FakeHistoryRepository historyRepository = FakeHistoryRepository(
        history: <QuizResult>[
          QuizResult(
            id: 's1',
            timestamp: DateTime(2026, 5, 1),
            totalQuestions: 2,
            correctCount: 2,
            mode: 'practice',
            answers: const <String, String>{
              'K01-001': 'A',
              'K02-001': 'A',
            },
          ),
        ],
      );
      final StatsService service = StatsService(
        historyRepository: historyRepository,
        questionRepository: FakeQuestionRepository(questions: questions),
      );

      final Result<QuizStats> result = await service.computeStatsWithBlocks();

      expect(result.isSuccess, isTrue);
      final QuizStats stats = result.valueOrNull!;
      expect(stats.totalAnswered, 2);
      expect(stats.totalCorrect, 2);
      expect(stats.sessionCount, 1);
      expect(stats.blockStats.length, 20);
      expect(stats.orderedBlockStats.length, 20);
      expect(stats.orderedBlockStats.first.block, 1);
      expect(stats.orderedBlockStats.first.accuracy, 1.0);
    });

    test('thiếu questionRepository thì trả Failure thay vì crash', () async {
      final StatsService service =
          StatsService(historyRepository: FakeHistoryRepository());

      final Result<Map<int, BlockStat>> result =
          await service.computeBlockStats();

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull!.code, 'block_stats_unavailable');
    });
  });
}
