/// Màn hình thống kê lịch sử học tập theo 20 khối kiến thức (Giao diện hiện đại).
library;

import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/repositories/history_repository_impl.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/logic/providers/stats_provider.dart';
import 'package:bilingual_quiz_app/logic/services/stats_service.dart';
import 'package:bilingual_quiz_app/ui/screens/practice_setup_screen.dart';
import 'package:bilingual_quiz_app/ui/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';

/// Hiển thị tổng quan, gợi ý ôn và độ chính xác của từng khối.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, this.provider});

  final StatsProvider? provider;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late final StatsProvider _provider;
  bool _ownsProvider = false;

  @override
  void initState() {
    super.initState();
    _provider =
        widget.provider ??
        StatsProvider(
          historyRepository: const HistoryRepositoryImpl(LocalStore()),
        );
    _ownsProvider = widget.provider == null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.load();
    });
  }

  @override
  void dispose() {
    if (_ownsProvider) _provider.dispose();
    super.dispose();
  }

  void _openPractice() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PracticeSetupScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStringsScope.of(context);
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(strings.stats),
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
                child: _buildBody(context, strings),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AppStrings strings) {
    if (_provider.isLoading) {
      return LoadingView(message: strings.loading);
    }
    if (_provider.hasError) {
      return ErrorView(
        message: _provider.errorMessage ?? strings.errorBody,
        retryLabel: strings.clearCorruptedData,
        onRetry: _provider.clearCorruptedHistory,
      );
    }
    if (_provider.isEmpty) {
      return EmptyView(
        message: strings.emptyHistory,
        actionLabel: strings.practiceNow,
        onAction: _openPractice,
      );
    }

    final stats = _provider.stats!;
    final lang = context.watch<LanguageProvider>().language;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      children: [
        _OverviewCard(summary: stats.summary, strings: strings),
        if (stats.weakestBlock case final weakest?) ...[
          const SizedBox(height: 12),
          _SuggestionCard(block: weakest, strings: strings, lang: lang),
        ],
        const SizedBox(height: 16),
        Text(
          'Tiến độ 20 khối kiến thức',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 10),
        for (final block in stats.blocks)
          _BlockProgressTile(block: block, strings: strings, lang: lang),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.summary, required this.strings});

  final StatsSummary summary;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.hairline, width: AppBorder.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: AppColors.accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  strings.statsOverview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 450;
              if (isNarrow) {
                return Column(
                  children: [
                    _Metric(
                      label: strings.attempts,
                      value: '${summary.attempts}',
                      icon: Icons.history_rounded,
                    ),
                    const SizedBox(height: 8),
                    _Metric(
                      label: strings.averageScore,
                      value: '${summary.avgScore10.toStringAsFixed(1)} / 10',
                      icon: Icons.star_rounded,
                      valueColor: AppColors.accent,
                    ),
                    const SizedBox(height: 8),
                    _Metric(
                      label: strings.totalQuestionsDone,
                      value: '${summary.totalQuestions}',
                      icon: Icons.quiz_rounded,
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: _Metric(
                      label: strings.attempts,
                      value: '${summary.attempts}',
                      icon: Icons.history_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Metric(
                      label: strings.averageScore,
                      value: '${summary.avgScore10.toStringAsFixed(1)} / 10',
                      icon: Icons.star_rounded,
                      valueColor: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Metric(
                      label: strings.totalQuestionsDone,
                      value: '${summary.totalQuestions}',
                      icon: Icons.quiz_rounded,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: AppColors.inkMuted),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: valueColor ?? AppColors.ink,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.block,
    required this.strings,
    required this.lang,
  });

  final BlockStats block;
  final AppStrings strings;
  final AppLang lang;

  @override
  Widget build(BuildContext context) {
    final title = lang == AppLang.en
        ? block.titleEn
        : lang == AppLang.both
        ? '${block.titleVi} / ${block.titleEn}'
        : block.titleVi;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.warningBorder, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.warningBorder,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: AppColors.warning,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.studySuggestion,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Khối ${block.block}: $title — ${block.accuracyPercent}% (${block.correct}/${block.total})',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.warning,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockProgressTile extends StatelessWidget {
  const _BlockProgressTile({
    required this.block,
    required this.strings,
    required this.lang,
  });

  final BlockStats block;
  final AppStrings strings;
  final AppLang lang;

  Color _color() {
    if (block.total == 0 || block.accuracy < .5) return AppColors.danger;
    if (block.accuracy < .8) return AppColors.warning;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    final title = lang == AppLang.en
        ? block.titleEn
        : lang == AppLang.both
        ? '${block.titleVi} / ${block.titleEn}'
        : block.titleVi;
    final color = _color();
    final details = block.total == 0
        ? strings.noAttemptedQuestions
        : '${block.accuracyPercent}% · ${block.correct}/${block.total}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Semantics(
        label: 'Khối ${block.block}: $title, $details',
        child: Container(
          padding: const EdgeInsets.all(14),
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
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(
                      'K${block.block.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Khối ${block.block}: $title',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(
                      block.total == 0 ? '—' : '${block.accuracyPercent}%',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: LinearProgressIndicator(
                  value: block.total == 0 ? 0 : block.accuracy,
                  minHeight: 8,
                  color: color,
                  backgroundColor: AppColors.surfaceMuted,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                details,
                style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
