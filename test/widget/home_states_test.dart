/// Widget test cho các trạng thái Loading / Error / Empty của [HomeScreen].
library;

import 'package:bilingual_quiz_app/app.dart';
import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/question_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/settings_repository.dart';
import 'package:bilingual_quiz_app/logic/services/quiz_service.dart';
import 'package:bilingual_quiz_app/logic/services/stats_service.dart';
import 'package:bilingual_quiz_app/ui/screens/home_screen.dart';
import 'package:bilingual_quiz_app/ui/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../helpers/fakes.dart';
import '../helpers/test_setup.dart';

void main() {
  setUp(setupSharedPreferencesMock);

  Future<void> pumpHome(
    WidgetTester tester,
    FakeQuestionRepository questionRepository,
  ) async {
    final FakeHistoryRepository historyRepository = FakeHistoryRepository();
    final FakeSettingsRepository settingsRepository = FakeSettingsRepository();

    await tester.pumpWidget(
      MultiProvider(
        providers: <SingleChildWidget>[
          Provider<QuestionRepository>.value(value: questionRepository),
          Provider<HistoryRepository>.value(value: historyRepository),
          Provider<SettingsRepository>.value(value: settingsRepository),
          Provider<QuizService>(
            create: (_) => QuizService(
              questionRepository: questionRepository,
              historyRepository: historyRepository,
            ),
          ),
          Provider<StatsService>(
            create: (_) => StatsService(historyRepository: historyRepository),
          ),
          ChangeNotifierProvider<AppState>(
            create: (_) => AppState(settingsRepository: settingsRepository),
          ),
          ChangeNotifierProvider<LanguageProvider>(
            create: (_) => LanguageProvider(
              settingsRepository: settingsRepository,
            ),
          ),
        ],
        child: MaterialApp(
          builder: (BuildContext context, Widget? child) {
            return AppStringsScope(child: child ?? const SizedBox.shrink());
          },
          home: const HomeScreen(),
        ),
      ),
    );
  }

  testWidgets('hiển thị LoadingView khi đang tải câu hỏi', (
    WidgetTester tester,
  ) async {
    final FakeQuestionRepository repository = FakeQuestionRepository();
    await pumpHome(tester, repository);

    // Chưa pump xong -> đang ở trạng thái loading.
    expect(find.byType(LoadingView), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(LoadingView), findsNothing);
  });

  testWidgets('hiển thị ErrorView khi repository lỗi, bấm thử lại được', (
    WidgetTester tester,
  ) async {
    final FakeQuestionRepository repository = FakeQuestionRepository();
    repository.failure = AppError.data(
      message: 'Không thể tải câu hỏi. Vui lòng thử lại sau.',
      code: 'question_load_failed',
    );

    await pumpHome(tester, repository);
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Không thể tải câu hỏi. Vui lòng thử lại sau.'),
        findsOneWidget);

    // Bấm nút "Thử lại" -> repository được gọi lại.
    final int before = repository.loadQuestionsCallCount;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(repository.loadQuestionsCallCount, greaterThan(before));
  });

  testWidgets('hiển thị EmptyView khi bộ câu hỏi rỗng', (
    WidgetTester tester,
  ) async {
    final FakeQuestionRepository repository =
        FakeQuestionRepository(questions: <Question>[]);
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();

    expect(find.byType(EmptyView), findsOneWidget);
  });

  testWidgets('nút hành động trong ErrorView/EmptyView cao tối thiểu 48dp', (
    WidgetTester tester,
  ) async {
    final FakeQuestionRepository repository = FakeQuestionRepository();
    repository.failure = AppError.data(message: 'Lỗi');
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();

    final Finder button = find.ancestor(
      of: find.text('Thử lại'),
      matching: find.byType(FilledButton),
    );
    expect(button, findsOneWidget);

    final Size size = tester.getSize(button);
    expect(size.height, greaterThanOrEqualTo(48));
  });
}
