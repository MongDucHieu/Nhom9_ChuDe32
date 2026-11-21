/// Màn hình thi thử.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../l10n/app_strings.dart';
import '../../logic/services/quiz_service.dart';
import 'quiz_runner_screen.dart';

/// Màn hình thi thử với bộ đề ngẫu nhiên.
class ExamScreen extends StatelessWidget {
  /// Tạo ExamScreen.
  const ExamScreen({super.key});

  /// Số câu mặc định của một bài thi.
  static const int defaultQuestionCount = 20;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppState appState = context.watch<AppState>();
    final AppStrings strings = appState.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.examTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Card(
              color: theme.colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.info_outline,
                        color: theme.colorScheme.onTertiaryContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        strings.examTitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              strings.questionProgress(1, defaultQuestionCount),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _start(context),
              icon: const Icon(Icons.play_arrow),
              label: Text(strings.exam),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _start(context, 10),
              icon: const Icon(Icons.timer_outlined),
              label: Text('10'),
            ),
            const SizedBox(height: 20),
            Text(
              strings.explanation,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              strings.showAnswer,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _start(BuildContext context, [int count = defaultQuestionCount]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizRunnerScreen(
          mode: QuizMode.exam,
          questionCount: count,
        ),
      ),
    );
  }
}
