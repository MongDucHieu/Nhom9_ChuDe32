/// Unit-test TV2: Timer của ca thi thật trong ExamProvider: hết giờ tự nộp, tạm dừng và tiếp tục.
library;

import 'package:bilingual_quiz_app/logic/providers/exam_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  group('TV2 04: Timer Test', () {
    test('ExamProvider khi hết giờ tự động nộp bài và gán isTimeUp = true', () async {
      final questions = [
        fakeQuestion(number: 1, answer: 'A'),
        fakeQuestion(number: 2, answer: 'B'),
      ];
      final qRepo = FakeQuestionRepository(questions);
      final hRepo = FakeHistoryRepo();
      final provider = ExamProvider(
        questionRepository: qRepo,
        historyRepository: hRepo,
      );

      // Khởi động bài thi với thời gian cực ngắn (1 giây)
      await provider.startExam(count: 2, durationSeconds: 1);
      provider.selectAnswer(1, 'A');

      expect(provider.isSubmitted, isFalse);
      expect(provider.isTimeUp, isFalse);

      // Chờ hết 1 giây để provider tự nộp bài
      await Future<void>.delayed(const Duration(milliseconds: 1300));

      expect(provider.isTimeUp, isTrue);
      expect(provider.isSubmitted, isTrue);
      expect(provider.result, isNotNull);
      expect(provider.result?.total, 2);
      expect(provider.result?.correct, 1);
      expect(hRepo.results.length, 1);

      provider.dispose();
    });

    test('ExamProvider pause() dừng đếm giờ, resume() đếm tiếp', () async {
      final provider = ExamProvider(
        questionRepository: FakeQuestionRepository(),
        historyRepository: FakeHistoryRepo(),
      );

      await provider.startExam(count: 2, durationSeconds: 60);
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(provider.remainingSeconds, lessThan(60));

      provider.pause();
      final pausedAt = provider.remainingSeconds;
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(provider.remainingSeconds, pausedAt);

      provider.resume();
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(provider.remainingSeconds, lessThan(pausedAt));

      provider.dispose();
    });
  });
}
