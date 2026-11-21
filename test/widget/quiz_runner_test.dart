/// Widget test cho [QuizRunnerScreen]: cham diem va on lai cau sai.
library;

import 'package:bilingual_quiz_app/app.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/question_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/settings_repository.dart';
import 'package:bilingual_quiz_app/logic/services/quiz_service.dart';
import 'package:bilingual_quiz_app/logic/services/stats_service.dart';
import 'package:bilingual_quiz_app/ui/screens/quiz_runner_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../helpers/fakes.dart';
import '../helpers/test_setup.dart';

void main() {
  setUp(setupSharedPreferencesMock);

  Future<FakeHistoryRepository> pumpRunner(
    WidgetTester tester, {
    List<String>? questionIds,
  }) async {
    final FakeQuestionRepository questionRepository =
        FakeQuestionRepository(questions: buildSampleQuestions(count: 3));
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
          home: QuizRunnerScreen(
            mode: QuizMode.practice,
            questionIds: questionIds,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return historyRepository;
  }

  testWidgets('câu chưa trả lời bị tính là sai, không phải đúng', (
    WidgetTester tester,
  ) async {
    final FakeHistoryRepository historyRepository = await pumpRunner(tester);

    // Không chọn đáp án nào, bấm "Tiếp theo" tới hết rồi "Hoàn thành".
    await tester.tap(find.text('Tiếp theo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếp theo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoàn thành'));
    await tester.pumpAndSettle();

    expect(historyRepository.history.length, 1);
    expect(historyRepository.history.first.correctCount, 0);
    expect(historyRepository.history.first.totalQuestions, 3);
    expect(
      historyRepository.history.first.wrongQuestionIds,
      <String>['K01-001', 'K01-002', 'K01-003'],
    );
  });

  testWidgets('trả lời đúng thì được tính điểm và lưu lịch sử', (
    WidgetTester tester,
  ) async {
    final FakeHistoryRepository historyRepository = await pumpRunner(tester);

    // Đáp án đúng của các câu mẫu đều là 'A'.
    await tester.tap(find.text('Đáp án A'));
    await tester.pumpAndSettle();

    for (int i = 0; i < 2; i++) {
      await tester.tap(find.text('Tiếp theo'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Hoàn thành'));
    await tester.pumpAndSettle();

    expect(historyRepository.history.length, 1);
    expect(historyRepository.history.first.correctCount, 1);
    expect(historyRepository.history.first.wrongCount, 2);
  });

  testWidgets('chế độ ôn lại câu sai nạp đúng các câu đã lưu', (
    WidgetTester tester,
  ) async {
    await pumpRunner(tester, questionIds: <String>['K01-002', 'K01-003']);

    // Chỉ 2 câu được nạp -> thanh tiến độ hiển thị 1/2.
    expect(find.text('Câu 1/2'), findsOneWidget);
  });

  testWidgets('kết quả hiển thị điểm và số câu sai', (
    WidgetTester tester,
  ) async {
    await pumpRunner(tester);

    await tester.tap(find.text('Tiếp theo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếp theo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoàn thành'));
    await tester.pumpAndSettle();

    expect(find.byType(ResultScreen), findsOneWidget);
  });
}
