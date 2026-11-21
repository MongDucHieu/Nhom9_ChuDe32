/// Màn hình cài đặt: ngôn ngữ, cấu hình bài thi và các tuỳ chọn hiển thị.
///
/// Mọi thay đổi ở đây đều được lưu ngay vào bộ nhớ cục bộ qua
/// [SettingsRepository], nên tắt app rồi mở lại vẫn giữ nguyên.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../data/models/quiz_result.dart';
import '../../l10n/app_strings.dart';
import '../../logic/providers/language_provider.dart';
import '../../logic/repositories/history_repository.dart';
import '../../logic/repositories/settings_repository.dart';
import '../theme/app_theme.dart';

/// Màn hình cài đặt.
class SettingsScreen extends StatelessWidget {
  /// Tạo SettingsScreen.
  const SettingsScreen({super.key});

  /// Các lựa chọn số câu cho một bài thi.
  static const List<int> questionCountOptions = <int>[10, 15, 20, 30, 50, 100];

  /// Các lựa chọn số phút cho một bài thi.
  static const List<int> durationOptions = <int>[5, 10, 15, 30, 45, 60, 90];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppState appState = context.watch<AppState>();
    final AppStrings strings = context.watch<AppStrings>();
    final LanguageProvider languageProvider = context.watch<LanguageProvider>();
    final AppSettings settings = appState.settings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(
              strings.languageSection,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: RadioGroup<String>(
                groupValue: languageProvider.languageCode,
                onChanged: (String? value) {
                  if (value == null) return;
                  languageProvider.setLanguage(AppLanguage.fromCode(value));
                },
                child: Column(
                  children: <Widget>[
                    for (final AppLanguage language in AppLanguage.values)
                      RadioListTile<String>(
                        value: language.code,
                        title: Text(language.label),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              strings.examSettingsSection,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: <Widget>[
                  _NumberSettingTile(
                    icon: Icons.quiz_outlined,
                    label: strings.questionCount,
                    value: settings.examQuestionCount,
                    options: questionCountOptions,
                    suffix: strings.questions,
                    onChanged: (int value) async {
                      final SettingsRepository repository =
                          context.read<SettingsRepository>();
                      final AppSettings current = appState.settings;
                      final ScaffoldMessengerState messenger =
                          ScaffoldMessenger.of(context);
                      final result =
                          await repository.setExamQuestionCount(value);
                      await appState.updateSettings(
                        current.copyWith(examQuestionCount: value),
                      );
                      if (!context.mounted) return;
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            result.isSuccess ? strings.saveSuccess : strings.saveFailed,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  _NumberSettingTile(
                    icon: Icons.timer_outlined,
                    label: strings.examDuration,
                    value: settings.examDurationMinutes,
                    options: durationOptions,
                    suffix: strings.minutes,
                    onChanged: (int value) async {
                      final SettingsRepository repository =
                          context.read<SettingsRepository>();
                      final AppSettings current = appState.settings;
                      final ScaffoldMessengerState messenger =
                          ScaffoldMessenger.of(context);
                      final result =
                          await repository.setExamDurationMinutes(value);
                      await appState.updateSettings(
                        current.copyWith(examDurationMinutes: value),
                      );
                      if (!context.mounted) return;
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            result.isSuccess ? strings.saveSuccess : strings.saveFailed,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              strings.generalSection,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    value: settings.showEnglish,
                    title: Text(strings.showEnglish),
                    secondary: const Icon(Icons.translate),
                    onChanged: (bool value) => appState.updateSettings(
                      settings.copyWith(showEnglish: value),
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: settings.showExplanations,
                    title: Text(strings.showExplanations),
                    secondary: const Icon(Icons.lightbulb_outline),
                    onChanged: (bool value) => appState.updateSettings(
                      settings.copyWith(showExplanations: value),
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: settings.shuffleOptions,
                    title: Text(strings.shuffleOptions),
                    secondary: const Icon(Icons.shuffle),
                    onChanged: (bool value) => appState.updateSettings(
                      settings.copyWith(shuffleOptions: value),
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: settings.examTimerEnabled,
                    title: Text(strings.examTimer),
                    secondary: const Icon(Icons.timer_outlined),
                    onChanged: (bool value) => appState.updateSettings(
                      settings.copyWith(examTimerEnabled: value),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: AppTheme.minButtonHeight,
              child: OutlinedButton.icon(
                onPressed: () => _confirm(
                  context,
                  title: strings.clearHistory,
                  onConfirm: () => _clearHistory(context),
                ),
                icon: const Icon(Icons.delete_outline),
                label: Text(strings.clearHistory),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: AppTheme.minButtonHeight,
              child: OutlinedButton.icon(
                onPressed: () => _confirm(
                  context,
                  title: strings.clearWrongAnswers,
                  onConfirm: () => _clearWrong(context),
                ),
                icon: const Icon(Icons.delete_sweep_outlined),
                label: Text(strings.clearWrongAnswers),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: AppTheme.minButtonHeight,
              child: TextButton.icon(
                onPressed: () => appState.resetSettings(),
                icon: const Icon(Icons.restart_alt),
                label: Text(strings.resetData),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required Future<void> Function() onConfirm,
  }) async {
    final AppStrings strings = context.read<AppStrings>();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(strings.confirmDelete),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.close),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.confirmDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await onConfirm();
  }

  Future<void> _clearHistory(BuildContext context) async {
    final HistoryRepository repository = context.read<HistoryRepository>();
    final result = await repository.clearHistory();
    if (!context.mounted) return;
    final AppStrings strings = context.read<AppStrings>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isSuccess ? strings.dataCleared : strings.saveFailed,
        ),
      ),
    );
  }

  Future<void> _clearWrong(BuildContext context) async {
    final HistoryRepository repository = context.read<HistoryRepository>();
    final result = await repository.clearWrongQuestions();
    if (!context.mounted) return;
    final AppStrings strings = context.read<AppStrings>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isSuccess ? strings.dataCleared : strings.saveFailed,
        ),
      ),
    );
  }
}

/// Ô chọn nhanh một giá trị số trong danh sách [options].
class _NumberSettingTile extends StatelessWidget {
  const _NumberSettingTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.options,
    required this.suffix,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final int value;
  final List<int> options;
  final String suffix;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$value $suffix',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final int option in options)
                ChoiceChip(
                  key: ValueKey<String>('$label-$option'),
                  label: Text('$option'),
                  selected: option == value,
                  onSelected: (bool selected) {
                    if (selected) onChanged(option);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
