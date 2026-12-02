import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';

abstract interface class LearningRepository {
  Future<Result<List<LearningClass>>> getTeacherClasses();
  Future<Result<LearningClass>> createClass(String name);
  Future<Result<void>> addStudent(String classId, String email);
  Future<Result<void>> removeStudent(String classId, String studentId);
  Future<Result<List<ClassStudent>>> getClassStudents(String classId);
  Future<Result<List<RoomSummary>>> getTeacherRooms();
  Future<Result<void>> closeRoom(String roomId);
  Future<Result<RoomSummary>> createExamRoom({
    required String classId,
    required String title,
    required DateTime startsAt,
    required DateTime endsAt,
    required int durationMinutes,
    required int questionCount,
    required List<Question> questionBank,
  });
  Future<Result<JoinedRoom>> joinRoom(String pin);
  Future<Result<List<AttemptSummary>>> getStudentAttempts();
  Future<Result<List<SectionProgress>>> getStudentSectionProgress();
  Future<Result<List<AttemptSummary>>> getTeacherAttempts();
  Future<Result<List<AttemptDetail>>> getTeacherExamAttempts(String examId);
  Future<Result<QuizResult?>> saveAttempt({
    required QuizResult result,
    required List<Question> questions,
    required Map<int, String> answers,
  });
}
