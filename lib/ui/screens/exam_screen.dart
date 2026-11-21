/// Màn hình thi thử.
///
/// Số câu và thời gian thi được đọc từ cài đặt đã lưu (xem màn hình Cài đặt),
/// người dùng có thể chọn nhanh một bộ khác.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../l10n/app_strings.dart';
import '../../logic/services/quiz_service.dart';
import '../theme/app_theme.dart';
import 'quiz_runner_screen.dart';

/// Màn hình thi thử với bộ đề ngẫu nhiên.
class ExamScreen extends StatelessWidget {
  /// Tạo ExamScreen.
  const ExamScreen({super.key});

  /// Số câu mặc định của một bài thi khi chưa có cài đặt.
  static const int defaultQuestionCount = 20;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings strings = context.watch<AppStrings>();
    final AppState appState = context.watch<AppState>();
    final int savedCount = appState.examQuestionCount;
    final int savedMinutes = appState.examDurationMinutes;

    return Scaffold(
      appBar: AppBar(title: Text(strings.exam)),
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
                        '$savedCount ${strings.questions} · '
                        '$savedMinutes ${strings.minutes}',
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
              strings.questionProgress(1, savedCount),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: AppTheme.minButtonHeight,
              child: FilledButton.icon(
                onPressed: () => _start(context, savedCount),
                icon: const Icon(Icons.play_arrow),
                label: Text(strings.startExam),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: AppTheme.minButtonHeight,
              child: OutlinedButton.icon(
                onPressed: () => _start(context, 10),
                icon: const Icon(Icons.timer_outlined),
                label: Text('10 ${strings.questions}'),
              ),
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

  void _start(BuildContext context, int count) {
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
