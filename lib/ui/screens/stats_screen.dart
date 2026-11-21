/// Màn hình thống kê lịch sử học tập theo 20 khối kiến thức.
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
    _provider = widget.provider ??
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
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PracticeSetupScreen()),
    );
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
            leading: BackButton(onPressed: () => Navigator.of(context).maybePop()),
          ),
          body: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth >= 760 ? 720 : double.infinity),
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
      padding: const EdgeInsets.all(16),
      children: [
        _OverviewCard(summary: stats.summary, strings: strings),
        if (stats.weakestBlock case final weakest?) ...[
          const SizedBox(height: 8),
          _SuggestionCard(block: weakest, strings: strings, lang: lang),
        ],
        const SizedBox(height: 8),
        for (final block in stats.blocks)
          _BlockProgressTile(block: block, strings: strings, lang: lang),
        const SizedBox(height: 16),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.statsOverview, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _Metric(label: strings.attempts, value: '${summary.attempts}'),
                _Metric(label: strings.averageScore, value: '${summary.avgScore10.toStringAsFixed(1)} / 10'),
                _Metric(label: strings.totalQuestionsDone, value: '${summary.totalQuestions}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.block, required this.strings, required this.lang});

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
    return Card(
      color: Colors.amber.shade50,
      child: ListTile(
        minVerticalPadding: 12,
        leading: const Icon(Icons.lightbulb_outline, color: Colors.amber),
        title: Text(strings.studySuggestion, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Khối ${block.block}: $title — ${block.accuracyPercent}% (${block.correct}/${block.total})'),
      ),
    );
  }
}

class _BlockProgressTile extends StatelessWidget {
  const _BlockProgressTile({required this.block, required this.strings, required this.lang});

  final BlockStats block;
  final AppStrings strings;
  final AppLang lang;

  Color _color() {
    if (block.total == 0 || block.accuracy < .5) return Colors.red.shade700;
    if (block.accuracy < .8) return Colors.amber.shade800;
    return Colors.green.shade700;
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
    return Card(
      child: Semantics(
        label: 'Khối ${block.block}: $title, $details',
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Khối ${block.block}: $title', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    block.total == 0 ? '—' : '${block.accuracyPercent}%',
                    style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: block.total == 0 ? 0 : block.accuracy,
                minHeight: 10,
                color: color,
                backgroundColor: color.withValues(alpha: .15),
              ),
              const SizedBox(height: 6),
              Text(details, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
