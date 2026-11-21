/// Widget test cho [HomeScreen].
library;

import 'package:bilingual_quiz_app/app.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/question_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/settings_repository.dart';
import 'package:bilingual_quiz_app/logic/services/quiz_service.dart';
import 'package:bilingual_quiz_app/logic/services/stats_service.dart';
import 'package:bilingual_quiz_app/ui/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../helpers/fakes.dart';
import '../helpers/test_setup.dart';

void main() {
  setUp(setupSharedPreferencesMock);

  Future<void> pumpHome(WidgetTester tester) async {
    final FakeQuestionRepository questionRepository =
        FakeQuestionRepository(questions: buildSampleQuestions(count: 12));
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
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();
  }

  testWidgets('trang chủ hiển thị tiêu đề và số câu hỏi', (
    WidgetTester tester,
  ) async {
    await pumpHome(tester);

    expect(find.text('Flutter Quizizz'), findsWidgets);
    expect(find.text('Trang chủ'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('trang chủ hiển thị các lối vào chức năng', (
    WidgetTester tester,
  ) async {
    await pumpHome(tester);

    expect(find.text('Luyện tập'), findsWidgets);
    expect(find.text('Thi thử'), findsWidgets);
    expect(find.text('Thống kê'), findsWidgets);

    // Cuộn xuống để kiểm tra nhóm "Công cụ".
    await tester.scrollUntilVisible(find.text('Cài đặt'), 200);
    expect(find.text('Cài đặt'), findsWidgets);
    expect(find.text('Ôn lại câu sai'), findsOneWidget);
  });

  testWidgets('bấm vào Luyện tập mở màn hình luyện tập', (
    WidgetTester tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.text('Luyện tập').first);
    await tester.pumpAndSettle();

    expect(find.text('Luyện tập'), findsWidgets);
  });
}
