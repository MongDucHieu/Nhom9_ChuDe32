/// Màn hình luyện tập: chọn chế độ luyện tập rồi làm bài.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../l10n/app_strings.dart';
import '../../logic/services/quiz_service.dart';
import '../theme/app_theme.dart';
import 'quiz_runner_screen.dart';

/// Màn hình luyện tập.
class PracticeScreen extends StatelessWidget {
  /// Tạo PracticeScreen.
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppState appState = context.watch<AppState>();
    final AppStrings strings = appState.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.practiceTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(
              strings.practiceTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              strings.appSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 24),
            _ModeOption(
              icon: Icons.list_alt_outlined,
              title: strings.practice,
              subtitle: strings.next,
              color: AppTheme.primary,
              onTap: () => _start(context, null),
            ),
            const SizedBox(height: 12),
            _ModeOption(
              icon: Icons.looks_one_outlined,
              title: '10',
              subtitle: strings.questionProgress(1, 10),
              color: AppTheme.secondary,
              onTap: () => _start(context, 10),
            ),
            const SizedBox(height: 12),
            _ModeOption(
              icon: Icons.looks_5_outlined,
              title: '20',
              subtitle: strings.questionProgress(1, 20),
              color: const Color(0xFFF57C00),
              onTap: () => _start(context, 20),
            ),
          ],
        ),
      ),
    );
  }

  void _start(BuildContext context, int? count) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizRunnerScreen(
          mode: QuizMode.practice,
          questionCount: count,
        ),
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
