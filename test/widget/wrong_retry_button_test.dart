/// Kiểm tra tính năng "Làm lại câu sai" trên Trang học sinh:
///
/// - Nút chỉ hiển thị khi lịch sử làm bài có ít nhất 1 câu sai.
/// - Số lượng câu sai hiển thị trên nút khớp với dữ liệu lịch sử.
/// - Bấm nút mở đúng màn hình [WrongRetryScreen].
library;

import 'dart:convert';

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';
import 'package:bilingual_quiz_app/data/repositories/account_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/ui/screens/student_dashboard_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/wrong_retry_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bọc cây widget với bảng chuỗi tiếng Việt — [WrongRetryScreen] cần scope này.
Widget _wrap(Widget child) => AppStringsScope(
  strings: AppStrings.of(AppLang.vi),
  child: MaterialApp(home: child),
);

Map<String, dynamic> _resultWithWrong(List<int> wrong) => QuizResult(
  id: 'attempt-1',
  dateIso: '2026-12-02T15:58:00Z',
  mode: 'practice',
  total: wrong.length + 2,
  correct: 2,
  questionNumbers: [...wrong, 99, 100],
  wrongNumbers: wrong,
).toJson();

void main() {
  testWidgets('nút không hiện khi chưa có câu sai nào', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      _wrap(
        StudentDashboardScreen(
          profile: const UserProfile(
            id: 'student-1',
            role: UserRole.student,
            displayName: 'Student',
          ),
          repository: _FakeAccounts(),
          learningRepository: _FakeLearningRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Làm lại câu sai'), findsNothing);
  });

  testWidgets('nút hiện kèm số lượng câu sai khi có câu sai', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'history_list',
      jsonEncode([_resultWithWrong(const [7, 9])]),
    );

    await tester.pumpWidget(
      _wrap(
        StudentDashboardScreen(
          profile: const UserProfile(
            id: 'student-1',
            role: UserRole.student,
            displayName: 'Student',
          ),
          repository: _FakeAccounts(),
          learningRepository: _FakeLearningRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 2 câu sai → nút hiển thị kèm số lượng.
    expect(find.text('Làm lại câu sai (2)'), findsOneWidget);
  });

  testWidgets('bấm nút mở màn hình Làm lại câu sai', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'history_list',
      jsonEncode([_resultWithWrong(const [7])]),
    );

    await tester.pumpWidget(
      _wrap(
        StudentDashboardScreen(
          profile: const UserProfile(
            id: 'student-1',
            role: UserRole.student,
            displayName: 'Student',
          ),
          repository: _FakeAccounts(),
          learningRepository: _FakeLearningRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Làm lại câu sai (1)'));
    // Không dùng pumpAndSettle: WrongRetryScreen hiển thị spinner tải ngân
    // hàng câu hỏi nên sẽ không bao giờ "settle". Chỉ cần pump vài frame.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(WrongRetryScreen), findsOneWidget);
  });
}

class _FakeAccounts implements AccountRepository {
  @override
  String? get currentUserId => 'student-1';

  @override
  Stream<void> get authChanges => const Stream<void>.empty();

  @override
  Future<Result<UserProfile>> signIn(String email, String password) async =>
      Result.err(const AppError('Not used'));

  @override
  Future<Result<void>> signOut() async => Result.ok(null);

  @override
  Future<Result<UserProfile>> signUp({
    required String email,
    required String password,
    required UserRole role,
    String? displayName,
  }) async => Result.err(const AppError('Not used'));

  @override
  Future<Result<UserProfile>> getProfile() async =>
      Result.err(const AppError('Not used'));
}

class _FakeLearningRepository implements LearningRepository {
  @override
  Future<Result<List<AttemptSummary>>> getStudentAttempts() async =>
      Result.ok(const []);

  @override
  Future<Result<List<SectionProgress>>> getStudentSectionProgress() async =>
      Result.ok(const []);

  @override
  Future<Result<List<LearningClass>>> getTeacherClasses() async =>
      Result.ok(const []);

  @override
  Future<Result<LearningClass>> createClass(String name) async =>
      Result.err(const AppError('Not used'));

  @override
  Future<Result<void>> addStudent(String classId, String email) async =>
      Result.err(const AppError('Not used'));

  @override
  Future<Result<void>> removeStudent(String classId, String studentId) async =>
      Result.err(const AppError('Not used'));

  @override
  Future<Result<List<ClassStudent>>> getClassStudents(String classId) async =>
      Result.ok(const []);

  @override
  Future<Result<List<RoomSummary>>> getTeacherRooms() async =>
      Result.ok(const []);

  @override
  Future<Result<void>> closeRoom(String roomId) async =>
      Result.err(const AppError('Not used'));

  @override
  Future<Result<RoomSummary>> createExamRoom({
    required String classId,
    required String title,
    required DateTime startsAt,
    required DateTime endsAt,
    required int durationMinutes,
    required int questionCount,
    required List<Question> questionBank,
  }) async => Result.err(const AppError('Not used'));

  @override
  Future<Result<JoinedRoom>> joinRoom(String pin) async =>
      Result.err(const AppError('Not used'));

  @override
  Future<Result<List<AttemptSummary>>> getTeacherAttempts() async =>
      Result.ok(const []);

  @override
  Future<Result<List<AttemptDetail>>> getTeacherExamAttempts(
    String examId,
  ) async => Result.ok(const []);

  @override
  Future<Result<QuizResult?>> saveAttempt({
    required QuizResult result,
    required List<Question> questions,
    required Map<int, String> answers,
  }) async => Result.ok(null);
}
