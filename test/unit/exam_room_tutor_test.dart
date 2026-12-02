import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/exam_room.dart';
import 'package:bilingual_quiz_app/data/models/exit_event.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/logic/services/tutor_service.dart';
import 'package:bilingual_quiz_app/logic/providers/exam_provider.dart';

import '../helpers/fakes.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ExamRoom status transitions from scheduled to active to expired', () {
    final now = DateTime.now();
    final room = ExamRoom(
      id: 'r1',
      title: 'Kiểm tra',
      pin: '123456',
      teacherId: 'teacher',
      startAtIso: now.subtract(const Duration(minutes: 5)).toIso8601String(),
      endAtIso: now.add(const Duration(minutes: 30)).toIso8601String(),
      questionCount: 20,
      durationMinutes: 15,
    );

    expect(room.statusAt(now), ExamRoomStatus.active);
    expect(
      room.statusAt(now.subtract(const Duration(minutes: 10))),
      ExamRoomStatus.scheduled,
    );
    expect(
      room.statusAt(now.add(const Duration(hours: 1))),
      ExamRoomStatus.expired,
    );
  });

  test('QuizResult JSON preserves exit events', () {
    const event = ExamExitEvent(
      type: 'lost_focus',
      occurredAtIso: '2026-11-29T10:00:00',
    );
    const result = QuizResult(
      id: 'q1',
      dateIso: '2026-11-29T10:05:00',
      mode: 'exam',
      total: 20,
      correct: 15,
      questionNumbers: [1, 2],
      wrongNumbers: [2],
      roomId: 'r1',
      studentId: 's1',
      exitEvents: [event],
      selectedAnswers: {2: 'C'},
    );

    final restored = QuizResult.fromJson(result.toJson());
    expect(restored.roomId, 'r1');
    expect(restored.exitEvents, hasLength(1));
    expect(restored.exitEvents.first.type, 'lost_focus');
    expect(restored.selectedAnswers[2], 'C');
  });

  test(
    'exam provider persists the signed-in room and exam with its answers',
    () async {
      String? savedRoom;
      String? savedExam;
      final provider = ExamProvider(
        questionRepository: FakeQuestionRepository(),
        attemptSaver: (result, questions, answers) async {
          savedRoom = result.roomId;
          savedExam = result.examId;
          expect(questions.single.codeId, 'K01-001');
          expect(answers[1], 'A');
          return Result.ok(null);
        },
      );

      await provider.startExam(
        count: 1,
        durationSeconds: 120,
        roomId: 'room-1',
        examId: 'exam-1',
        questionOverride: [fakeQuestion(number: 1, answer: 'A')],
      );
      provider.selectAnswer(1, 'A');
      final result = await provider.submitExam();

      expect(result.roomId, 'room-1');
      expect(result.examId, 'exam-1');
      expect(savedRoom, 'room-1');
      expect(savedExam, 'exam-1');
      expect(provider.persistenceError, isNull);
      provider.dispose();
    },
  );

  test('Tutor offline FAQ answers only known content', () async {
    SharedPreferences.setMockInitialValues({});
    const tutor = TutorService();
    final known = await tutor.ask(question: 'Provider trong Flutter là gì');
    expect(known.isOk, true);
    known.when(
      ok: (answer) => expect(answer, startsWith('[Trả lời offline]')),
      err: (_) => fail('Expected offline FAQ answer'),
    );

    final unknown = await tutor.ask(question: 'Chủ đề hoàn toàn chưa có');
    expect(unknown.isErr, true);
  });

  test('Tutor never sends exam content or images for direct answers', () async {
    const tutor = TutorService();
    final result = await tutor.ask(
      question: 'Đáp án của câu này là gì?',
      imageBase64: 'must-not-be-sent',
      allowDirectAnswer: false,
    );

    expect(result.isOk, true);
    result.when(
      ok: (answer) => expect(answer, contains('không được gửi đến AI')),
      err: (_) => fail('Expected generic exam guidance'),
    );
  });
}
