/// Unit-test TV3: thống kê tổng quan và gom đúng 20 khối bằng question_range.
library;

import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/logic/services/stats_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = StatsService();

  test('buildDetailed gom câu theo question_range và tìm khối yếu nhất', () {
    final details = service.buildDetailed([
      const QuizResult(
        id: 'one',
        dateIso: '2026-11-22',
        mode: 'practice',
        total: 4,
        correct: 2,
        questionNumbers: [1, 20, 21, 143],
        wrongNumbers: [20, 21],
      ),
      const QuizResult(
        id: 'two',
        dateIso: '2026-11-22',
        mode: 'exam',
        total: 2,
        correct: 1,
        questionNumbers: [162, 265],
        wrongNumbers: [265],
      ),
    ]);

    expect(details.summary.attempts, 2);
    expect(details.summary.totalQuestions, 6);
    expect(details.summary.totalCorrect, 3);
    expect(details.summary.avgScore10, closeTo(5.0, .001));

    final first = details.blocks[0];
    final second = details.blocks[1];
    final ninth = details.blocks[8];
    final seventeenth = details.blocks[16];
    expect(first.correct, 1);
    expect(first.total, 2);
    expect(second.correct, 0);
    expect(second.total, 1);
    expect(ninth.correct, 2);
    expect(ninth.total, 2);
    expect(seventeenth.correct, 0);
    expect(seventeenth.total, 1);
    expect(details.weakestBlock?.block, 2);
  });

  test('buildDetailed luôn trả về đủ 20 khối khi lịch sử rỗng', () {
    final details = service.buildDetailed(const []);

    expect(details.blocks, hasLength(20));
    expect(details.summary.attempts, 0);
    expect(details.weakestBlock, isNull);
  });
}
