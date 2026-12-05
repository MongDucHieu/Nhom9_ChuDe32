/// Kiểm tra căn chỉnh thực tế của phần "Điểm" trên Trang học sinh:
/// các hàng lượt làm bài có điểm khác độ dài (`8`, `9.5`, `10`, `8/10`, `10/10`)
/// vẫn phải nằm cùng một trục ngang — không lệch và không nhảy layout.
///
/// Đồng thời kiểm tra nút "Làm lại câu sai" hiển thị đúng số câu sai.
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
import 'package:bilingual_quiz_app/ui/widgets/shared_dashboard_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap(Widget child) => AppStringsScope(
  strings: AppStrings.of(AppLang.vi),
  child: MaterialApp(home: child),
);

/// Cuộn danh sách xuống tới mục "Lịch sử thi thử" để các huy hiệu điểm
/// nằm trong khung nhìn và có thể đo được toạ độ.
Future<void> _scrollToHistory(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -260));
    await tester.pumpAndSettle();
    if (find.byType(ScoreBadge).evaluate().isNotEmpty) return;
  }
  await tester.pumpAndSettle();
}

/// Trả về toạ độ tâm của huy hiệu điểm tương ứng với [score].
Offset _badgeCenter(WidgetTester tester, double score) {
  final finder = find.byWidgetPredicate(
    (w) => w is ScoreBadge && (w.score - score).abs() < 0.001,
  );
  expect(finder, findsOneWidget, reason: 'phải có đúng 1 ScoreBadge cho $score');
  return tester.getCenter(finder);
}

void main() {
  testWidgets('các điểm khác độ dài vẫn thẳng hàng trên cùng trục', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    // 4 lượt làm bài với điểm khác nhau: 8, 9.5, 10, 7.
    const scores = [8.0, 9.5, 10.0, 7.0];
    await tester.pumpWidget(
      _wrap(
        StudentDashboardScreen(
          profile: const UserProfile(
            id: 'student-1',
            role: UserRole.student,
            displayName: 'Student',
          ),
          repository: _FakeAccounts(),
          learningRepository: _FakeLearningRepository(
            attempts: [
              for (var i = 0; i < scores.length; i++)
                AttemptSummary(
                  id: 'attempt-$i',
                  mode: 'exam',
                  score: scores[i],
                  total: 10,
                  correct: scores[i].round(),
                  durationSeconds: 120,
                  submittedAt: '2026-12-0${i + 1}T10:00:00Z',
                  title: 'Bài thi ${i + 1}',
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Cuộn xuống cuối để các thẻ lượt làm bài (nơi có huy hiệu điểm) được dựng.
    await _scrollToHistory(tester);

    // Mỗi lượt làm bài là một hàng riêng, nên huy hiệu điểm ở các hàng khác
    // nhau về chiều dọc. Điều cần bảo đảm là chúng phải nằm CÙNG MỘT CỘT
    // (cùng toạ độ X) để cột điểm thẳng hàng, bất kể điểm dài hay ngắn.
    final centers = [for (final s in scores) _badgeCenter(tester, s)];
    final expectedX = centers.first.dx;
    for (final center in centers) {
      expect(
        center.dx,
        closeTo(expectedX, 0.5),
        reason: 'các huy hiệu điểm phải cùng nằm trên một trục dọc',
      );
    }

    // Mỗi huy hiệu phải nằm trong giới hạn chiều dọc của thẻ chứa nó
    // và được canh giữa theo cùng một quy tắc (không trôi lên/xuống).
    final badgeCenters = <double>[];
    for (var i = 0; i < scores.length; i++) {
      final badgeFinder = find.byWidgetPredicate(
        (w) => w is ScoreBadge && (w.score - scores[i]).abs() < 0.001,
      );
      final badgeRect = tester.getRect(badgeFinder);
      final tileRect = tester.getRect(
        find.ancestor(of: badgeFinder, matching: find.byType(ListTile)),
      );
      // Nằm trọn trong thẻ.
      expect(
        badgeRect.top >= tileRect.top - 0.5 &&
            badgeRect.bottom <= tileRect.bottom + 0.5,
        isTrue,
        reason: 'huy hiệu điểm phải nằm gọn trong thẻ lượt làm bài',
      );
      // Lệch so với tâm thẻ phải giống nhau ở mọi hàng → cột điểm thẳng hàng.
      badgeCenters.add(badgeRect.center.dy - tileRect.center.dy);
    }
    final expectedOffset = badgeCenters.first;
    for (final offset in badgeCenters) {
      expect(
        offset,
        closeTo(expectedOffset, 1.0),
        reason: 'huy hiệu điểm phải được canh giữa nhất quán trong mọi thẻ',
      );
    }
  });

  testWidgets('điểm hiển thị dạng X/10 và bỏ .0 với điểm nguyên', (
    tester,
  ) async {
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
          learningRepository: _FakeLearningRepository(
            attempts: const [
              AttemptSummary(
                id: 'a1',
                mode: 'exam',
                score: 8,
                total: 10,
                correct: 8,
                durationSeconds: 120,
                submittedAt: '2026-12-01T10:00:00Z',
                title: 'Điểm 8',
              ),
              AttemptSummary(
                id: 'a2',
                mode: 'exam',
                score: 9.5,
                total: 10,
                correct: 9,
                durationSeconds: 120,
                submittedAt: '2026-12-02T10:00:00Z',
                title: 'Điểm 9.5',
              ),
              AttemptSummary(
                id: 'a3',
                mode: 'exam',
                score: 10,
                total: 10,
                correct: 10,
                durationSeconds: 120,
                submittedAt: '2026-12-03T10:00:00Z',
                title: 'Điểm 10',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _scrollToHistory(tester);

    expect(find.text('8/10'), findsOneWidget);
    expect(find.text('9.5/10'), findsOneWidget);
    expect(find.text('10/10'), findsOneWidget);
    // Không hiển thị dạng "8.0/10".
    expect(find.text('8.0/10'), findsNothing);
  });

  testWidgets('ngày giờ hiển thị theo chuẩn DD/MM/YYYY HH:mm', (
    tester,
  ) async {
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
          learningRepository: _FakeLearningRepository(
            attempts: const [
              AttemptSummary(
                id: 'a1',
                mode: 'exam',
                score: 8,
                total: 10,
                correct: 8,
                durationSeconds: 120,
                submittedAt: '2026-12-02T15:58:00Z',
                title: 'Bài thi',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _scrollToHistory(tester);

    expect(find.textContaining('02/12/2026 22:58'), findsOneWidget);
  });

  testWidgets('nút Làm lại câu sai hiện khi lịch sử có câu sai', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'history_list',
      jsonEncode([
        QuizResult(
          id: 'h1',
          dateIso: '2026-12-02T15:58:00Z',
          mode: 'practice',
          total: 4,
          correct: 2,
          questionNumbers: const [7, 9, 11, 12],
          wrongNumbers: const [7, 9],
        ).toJson(),
      ]),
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

    expect(find.text('Làm lại câu sai (2)'), findsOneWidget);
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
  _FakeLearningRepository({this.attempts = const []});

  final List<AttemptSummary> attempts;

  @override
  Future<Result<List<AttemptSummary>>> getStudentAttempts() async =>
      Result.ok(attempts);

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
