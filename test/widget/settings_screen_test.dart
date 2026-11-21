/// Widget test cho [SettingsScreen]: lưu cài đặt vào bộ nhớ và tải lại.
library;

import 'package:bilingual_quiz_app/app.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/question_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/settings_repository.dart';
import 'package:bilingual_quiz_app/logic/services/quiz_service.dart';
import 'package:bilingual_quiz_app/logic/services/stats_service.dart';
import 'package:bilingual_quiz_app/ui/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeSettingsRepository settingsRepository;
  late FakeQuestionRepository questionRepository;

  Future<void> pumpSettings(WidgetTester tester) async {
    settingsRepository = FakeSettingsRepository();
    questionRepository = FakeQuestionRepository();
    final FakeHistoryRepository historyRepository = FakeHistoryRepository();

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
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('hiển thị số câu và số phút thi đang lưu', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);

    expect(find.text('Số câu'), findsOneWidget);
    expect(find.text('Thời gian thi'), findsOneWidget);
    expect(find.text('20 câu'), findsOneWidget);
    expect(find.text('30 phút'), findsOneWidget);
  });

  testWidgets('chọn số câu khác thì lưu vào repository', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);

    final Finder chip = find.byKey(const ValueKey<String>('Số câu-30'));
    await tester.scrollUntilVisible(chip, 200);
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(settingsRepository.current.examQuestionCount, 30);
    expect(find.text('30 câu'), findsOneWidget);
  });

  testWidgets('chọn số phút khác thì lưu vào repository', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);

    final Finder chip = find.byKey(const ValueKey<String>('Thời gian thi-45'));
    await tester.scrollUntilVisible(chip, 200);
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(settingsRepository.current.examDurationMinutes, 45);
    expect(find.text('45 phút'), findsOneWidget);
  });

  testWidgets('đổi ngôn ngữ vẫn giữ nguyên cấu hình bài thi', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(settingsRepository.current.languageCode, 'en');
    expect(settingsRepository.current.examQuestionCount, 20);
    expect(settingsRepository.current.examDurationMinutes, 30);
  });

  testWidgets('AppSettings mặc định có số câu và số phút thi', (
    WidgetTester tester,
  ) async {
    const AppSettings settings = AppSettings();
    expect(settings.examQuestionCount, 20);
    expect(settings.examDurationMinutes, 30);
  });
}
