import 'dart:async';

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/models/exit_event.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';
import 'package:bilingual_quiz_app/data/repositories/account_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/ui/screens/auth_gate.dart';
import 'package:bilingual_quiz_app/ui/screens/auth_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/teacher_exam_stats_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('registration validates input and sends the selected role', (
    tester,
  ) async {
    final accounts = _FakeAccounts();
    await tester.pumpWidget(
      MaterialApp(home: AuthScreen(repository: accounts)),
    );

    await tester.tap(find.text('Chưa có tài khoản? Đăng ký'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng ký').first);
    await tester.pumpAndSettle();
    expect(find.text('Nhập họ tên.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Nguyen Van A');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'teacher@example.test',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');
    await tester.tap(find.byType(DropdownButton<UserRole>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giáo viên').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng ký').first);
    await tester.pumpAndSettle();

    expect(accounts.registeredRole, UserRole.teacher);
    expect(find.textContaining('Tài khoản đã tạo'), findsOneWidget);
  });

  testWidgets('authenticated users are routed to their role dashboard', (
    tester,
  ) async {
    final accounts = _FakeAccounts(
      profile: const UserProfile(
        id: 'teacher-1',
        role: UserRole.teacher,
        displayName: 'Teacher',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(
          repository: accounts,
          learningRepository: _FakeLearningRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Trang giáo viên'), findsOneWidget);

    await accounts.signOut();
    await tester.pumpAndSettle();
    expect(find.text('Chưa có tài khoản? Đăng ký'), findsOneWidget);
  });

  testWidgets('student profile opens the student dashboard', (tester) async {
    final accounts = _FakeAccounts(
      profile: const UserProfile(
        id: 'student-1',
        role: UserRole.student,
        displayName: 'Student',
      ),
    );
    final learning = _FakeLearningRepository()
      ..studentAttempts = const [
        AttemptSummary(
          id: 'student-attempt-1',
          mode: 'exam',
          score: 8,
          total: 10,
          correct: 8,
          durationSeconds: 240,
          submittedAt: '2026-12-02T15:58:00Z',
          title: 'Test 2',
        ),
      ];
    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(repository: accounts, learningRepository: learning),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Trang học sinh'), findsOneWidget);
    expect(find.textContaining('22:58 02/12/2026'), findsOneWidget);
  });

  testWidgets('teacher exam statistics show saved result and exit events', (
    tester,
  ) async {
    final repository = _FakeLearningRepository()
      ..examAttempts = const [
        AttemptDetail(
          summary: AttemptSummary(
            id: 'attempt-1',
            mode: 'exam',
            score: 8,
            total: 10,
            correct: 8,
            durationSeconds: 240,
            submittedAt: '2026-11-29T10:00:00Z',
            title: 'Flutter basics',
            studentName: 'Student One',
          ),
          exitEvents: [
            ExamExitEvent(
              type: 'lost_focus',
              occurredAtIso: '2026-11-29T09:55:00Z',
            ),
          ],
        ),
      ];
    const room = RoomSummary(
      id: 'room-1',
      examId: 'exam-1',
      title: 'Flutter basics',
      pin: '123456',
      startsAt: '2026-11-29T09:00:00Z',
      endsAt: '2026-11-29T11:00:00Z',
      closed: false,
      participantCount: 2,
      participants: [
        ClassStudent(id: 'student-1', displayName: 'Student One'),
        ClassStudent(id: 'student-2', displayName: 'Student Two'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TeacherExamStatsScreen(room: room, repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tham gia'), findsOneWidget);
    expect(find.text('Đã nộp'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    final resultRow = find.text('Student One').last;
    await tester.tap(resultRow);
    await tester.pumpAndSettle();
    expect(find.textContaining('17:00 29/11/2026'), findsNWidgets(2));
    expect(find.textContaining('lost_focus'), findsOneWidget);
    expect(find.textContaining('16:55 29/11/2026'), findsOneWidget);
  });
}

class _FakeAccounts implements AccountRepository {
  _FakeAccounts({UserProfile? profile}) : profile = profile {
    if (profile != null) userId = profile.id;
  }

  final _changes = StreamController<void>.broadcast();
  UserProfile? profile;
  String? userId;
  UserRole? registeredRole;

  @override
  String? get currentUserId => userId;

  @override
  Stream<void> get authChanges => _changes.stream;

  @override
  Future<Result<UserProfile>> signIn(String email, String password) async {
    if (password != 'password123') {
      return Result.err(const AppError('Email hoặc mật khẩu không đúng.'));
    }
    profile = const UserProfile(
      id: 'student-1',
      role: UserRole.student,
      displayName: 'Student',
    );
    userId = profile!.id;
    _changes.add(null);
    return Result.ok(profile!);
  }

  @override
  Future<Result<void>> signUp({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async {
    registeredRole = role;
    return Result.ok(null);
  }

  @override
  Future<Result<UserProfile>> getProfile() async => profile == null
      ? Result.err(const AppError('Profile missing'))
      : Result.ok(profile!);

  @override
  Future<void> signOut() async {
    userId = null;
    profile = null;
    _changes.add(null);
  }
}

class _FakeLearningRepository implements LearningRepository {
  List<AttemptDetail> examAttempts = const [];
  List<AttemptSummary> studentAttempts = const [];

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
  Future<Result<List<AttemptSummary>>> getStudentAttempts() async =>
      Result.ok(studentAttempts);

  @override
  Future<Result<List<SectionProgress>>> getStudentSectionProgress() async =>
      Result.ok(const []);

  @override
  Future<Result<List<AttemptSummary>>> getTeacherAttempts() async =>
      Result.ok(const []);

  @override
  Future<Result<List<AttemptDetail>>> getTeacherExamAttempts(
    String examId,
  ) async => Result.ok(examAttempts);

  @override
  Future<Result<QuizResult?>> saveAttempt({
    required QuizResult result,
    required List<Question> questions,
    required Map<int, String> answers,
  }) async => Result.ok(null);
}
