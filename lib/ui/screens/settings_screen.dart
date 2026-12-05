/// Màn hình cài đặt: ngôn ngữ, mặc định Thi thử, dữ liệu và thông tin AI (Giao diện hiện đại).
library;

import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/repositories/history_repository_impl.dart';
import 'package:bilingual_quiz_app/data/repositories/wrong_repository_impl.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/logic/providers/settings_provider.dart';
import 'package:bilingual_quiz_app/ui/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.provider});
  final SettingsProvider? provider;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsProvider _provider;
  bool _ownsProvider = false;

  @override
  void initState() {
    super.initState();
    if (widget.provider != null) {
      _provider = widget.provider!;
    } else {
      const store = LocalStore();
      _provider = SettingsProvider(
        store: store,
        historyRepository: const HistoryRepositoryImpl(store),
        wrongRepository: const WrongRepositoryImpl(store),
      );
      _ownsProvider = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.load();
    });
  }

  @override
  void dispose() {
    if (_ownsProvider) _provider.dispose();
    super.dispose();
  }

  Future<void> _confirm({
    required String message,
    required String label,
    required Future<void> Function() action,
  }) async {
    final strings = AppStringsScope.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.confirmDelete),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(label),
          ),
        ],
      ),
    );
    if (accepted == true && mounted) await action();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStringsScope.of(context);
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(strings.settings),
          leading: BackButton(
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth >= 760 ? 720 : double.infinity,
              ),
              child: _body(strings),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(AppStrings strings) {
    if (_provider.isLoading) return LoadingView(message: strings.loading);
    if (_provider.hasError) {
      return ErrorView(
        message: _provider.errorMessage ?? strings.errorBody,
        onRetry: _provider.load,
        retryLabel: strings.retry,
      );
    }
    final selected = context.watch<LanguageProvider>().language;
    final labels = {
      AppLang.vi: strings.vietnamese,
      AppLang.en: strings.english,
      AppLang.both: strings.bilingual,
    };
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      children: [
        _Section(
          title: strings.language,
          icon: Icons.language_rounded,
          child: RadioGroup<AppLang>(
            groupValue: selected,
            onChanged: (value) {
              if (value != null) {
                context.read<LanguageProvider>().setLanguage(value);
              }
            },
            child: Column(
              children: [
                for (final option in AppLang.values)
                  RadioListTile<AppLang>(
                    value: option,
                    title: Text(
                      labels[option]!,
                      style: TextStyle(
                        fontWeight: selected == option
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _Section(
          title: strings.examDefaults,
          icon: Icons.tune_rounded,
          child: _examDefaults(strings),
        ),
        const SizedBox(height: 12),
        _Section(
          title: strings.myData,
          icon: Icons.storage_rounded,
          child: _myData(strings),
        ),
        const SizedBox(height: 12),
        _Section(
          title: strings.about,
          icon: Icons.info_outline_rounded,
          child: _about(strings),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _examDefaults(AppStrings strings) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        strings.defaultQuestionCount,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.inkSecondary,
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final value in [10, 20, 30, 50])
            ChoiceChip(
              label: Text('$value câu'),
              selected: _provider.examQuestionCount == value,
              selectedColor: AppColors.accentSoft,
              side: BorderSide(
                color: _provider.examQuestionCount == value
                    ? AppColors.accent
                    : AppColors.hairlineStrong,
              ),
              onSelected: (_) => _provider.setExamQuestionCount(value),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        strings.defaultMinutes,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.inkSecondary,
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final value in [10, 15, 30, 45])
            ChoiceChip(
              label: Text('$value phút'),
              selected: _provider.examMinutes == value,
              selectedColor: AppColors.accentSoft,
              side: BorderSide(
                color: _provider.examMinutes == value
                    ? AppColors.accent
                    : AppColors.hairlineStrong,
              ),
              onSelected: (_) => _provider.setExamMinutes(value),
            ),
        ],
      ),
    ],
  );

  Widget _myData(AppStrings strings) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    strings.completedAttempts,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_provider.historyCount}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    strings.savedWrongQuestions,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_provider.wrongQuestionCount}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(
        strings.storageLocation,
        style: const TextStyle(fontSize: 13, color: AppColors.inkMuted),
      ),
      const SizedBox(height: 2),
      Text(
        strings.questionDataLocation,
        style: const TextStyle(fontSize: 12, color: AppColors.inkFaint),
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          onPressed: () => _confirm(
            message: strings.confirmClearHistory,
            label: strings.delete,
            action: _provider.clearHistory,
          ),
          child: Text(strings.clearHistory),
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          onPressed: () => _confirm(
            message: strings.confirmClearWrongQuestions,
            label: strings.delete,
            action: _provider.clearWrongQuestions,
          ),
          child: Text(strings.clearWrongQuestions),
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.danger,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          onPressed: () => _confirm(
            message: strings.confirmResetAll,
            label: strings.reset,
            action: _provider.resetAll,
          ),
          child: Text(strings.resetAll),
        ),
      ),
    ],
  );

  Widget _about(AppStrings strings) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        strings.usingAi,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        strings.aiTools,
        style: const TextStyle(
          fontSize: 13.5,
          color: AppColors.inkSecondary,
          height: 1.4,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        strings.aiDocs,
        style: const TextStyle(
          fontSize: 13.5,
          color: AppColors.inkSecondary,
          height: 1.4,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        strings.aiSummary,
        style: const TextStyle(
          fontSize: 13.5,
          color: AppColors.inkSecondary,
          height: 1.4,
        ),
      ),
    ],
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.icon});
  final String title;
  final Widget child;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.hairline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: AppColors.accent),
              const SizedBox(width: 8),
            ],
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}
