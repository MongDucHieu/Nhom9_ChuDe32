import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';
import 'package:bilingual_quiz_app/data/repositories/account_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:bilingual_quiz_app/ui/screens/teacher_dashboard_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Hồi quy cho lỗi "màn hình đỏ" khi bấm "Lưu" trong hộp thoại nhập email
/// học sinh. Nguyên nhân gốc: `TextEditingController.dispose()` được gọi ngay
/// sau `await showDialog(...)` trong khi animation thoát của dialog vẫn đang
/// chạy, khiến `EditableText` còn sống trong cây widget bị dùng lại sau khi
/// đã dispose -> ErrorWidget màu đỏ.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('adding a student by email closes the dialog without crashing', (
    tester,
  ) async {
    final learning = _RecordingLearningRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: TeacherDashboardScreen(
          profile: const UserProfile(
            id: 'teacher-1',
            role: UserRole.teacher,
            displayName: 'Teacher',
          ),
          repository: _FakeAccounts(),
          learningRepository: learning,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Mở menu "Thêm học sinh bằng email" của lớp đầu tiên.
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thêm học sinh bằng email'));
    await tester.pumpAndSettle();

    expect(find.text('Email tài khoản học sinh'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'student@example.test');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    // Hộp thoại phải đóng lại, không có ErrorWidget đỏ và RPC được gọi.
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
    expect(learning.addedStudentEmails, ['student@example.test']);
    expect(find.text('Đã thêm học sinh.'), findsOneWidget);
  });

  testWidgets('empty student email is rejected by validation', (tester) async {
    final learning = _RecordingLearningRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: TeacherDashboardScreen(
          profile: const UserProfile(
            id: 'teacher-1',
            role: UserRole.teacher,
            displayName: 'Teacher',
          ),
          repository: _FakeAccounts(),
          learningRepository: learning,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thêm học sinh bằng email'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Nhập Email tài khoản học sinh.'), findsOneWidget);
    expect(learning.addedStudentEmails, isEmpty);
    expect(tester.takeException(), isNull);
  });
}

class _FakeAccounts implements AccountRepository {
  @override
  String? get currentUserId => 'teacher-1';

  @override
  Stream<void> get authChanges => const Stream<void>.empty();

  @override
  Future<Result<UserProfile>> signIn(String email, String password) async =>
      Result.err(const AppError('Not used'));

  @override
  Future<Result<void>> signUp({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async => Result.err(const AppError('Not used'));

  @override
  Future<Result<UserProfile>> getProfile() async => Result.ok(
    const UserProfile(
      id: 'teacher-1',
      role: UserRole.teacher,
      displayName: 'Teacher',
    ),
  );

  @override
  Future<void> signOut() async {}
}

class _RecordingLearningRepository implements LearningRepository {
  final List<String> addedStudentEmails = [];

  @override
  Future<Result<List<LearningClass>>> getTeacherClasses() async => Result.ok(
    const [
      LearningClass(
        id: 'class-1',
        name: 'Lớp 1',
        createdAt: '2026-12-01T00:00:00Z',
        memberCount: 0,
      ),
    ],
  );

  @override
  Future<Result<void>> addStudent(String classId, String email) async {
    addedStudentEmails.add(email);
    return Result.ok(null);
  }

  @override
  Future<Result<List<ClassStudent>>> getClassStudents(String classId) async =>
      Result.ok(const []);

  @override
  Future<Result<LearningClass>> createClass(String name) async =>
      Result.err(const AppError('Not used'));

  @override
  Future<Result<void>> removeStudent(String classId, String studentId) async =>
      Result.err(const AppError('Not used'));

  @override
  Future<Result<List<RoomSummary>>> getTeacherRooms() async =>
      Result.ok(const []);

  @override
  Future<Result<List<AttemptSummary>>> getTeacherAttempts() async =>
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
  Future<Result<List<AttemptSummary>>> getStudentAttempts() async =>
      Result.ok(const []);

  @override
  Future<Result<List<SectionProgress>>> getStudentSectionProgress() async =>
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
