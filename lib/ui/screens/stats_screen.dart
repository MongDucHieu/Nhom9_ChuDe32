/// Màn hình thống kê tiến độ học tập.
///
/// Hiển thị tổng quan (tổng câu đã làm, độ chính xác, số bài, chuỗi đúng tốt
/// nhất), tiến độ theo cấp độ và tiến độ theo **20 khối** của bộ đề.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../logic/providers/language_provider.dart';
import '../../logic/services/stats_service.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

/// Màn hình thống kê.
class StatsScreen extends StatefulWidget {
  /// Tạo StatsScreen.
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  QuizStats? _stats;
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    final StatsService service = context.read<StatsService>();
    final result = await service.computeStatsWithBlocks();
    if (!mounted) return;

    setState(() {
      _loading = false;
      if (result.isSuccess) {
        _stats = result.valueOrNull;
      } else {
        _errorMessage = result.errorOrNull?.message ?? 'Unknown error';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings strings = context.watch<AppStrings>();

    return Scaffold(
      appBar: AppBar(title: Text(strings.stats)),
      body: SafeArea(
        child: _loading
            ? LoadingView(message: strings.loading)
            : _errorMessage != null
                ? ErrorView(
                    message: _errorMessage!,
                    retryLabel: strings.retry,
                    onRetry: _load,
                  )
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: <Widget>[
                        _StatGrid(stats: _stats ?? _emptyStats, strings: strings),
                        const SizedBox(height: 20),
                        Text(
                          strings.progressByLevel,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: <Widget>[
                                _LevelBar(
                                  label: strings.levelRemember,
                                  value: (_stats?.levelProgress['remember'] ?? 0),
                                  color: AppTheme.primary,
                                ),
                                const SizedBox(height: 12),
                                _LevelBar(
                                  label: strings.levelUnderstand,
                                  value: (_stats?.levelProgress['understand'] ?? 0),
                                  color: AppTheme.secondary,
                                ),
                                const SizedBox(height: 12),
                                _LevelBar(
                                  label: strings.levelApply,
                                  value: (_stats?.levelProgress['apply'] ?? 0),
                                  color: const Color(0xFFF57C00),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          strings.blockProgress,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: <Widget>[
                                for (final BlockStat block
                                    in (_stats?.orderedBlockStats ?? const <BlockStat>[]))
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _BlockBar(
                                      stat: block,
                                      isVietnamese:
                                          context.watch<LanguageProvider>().language ==
                                              AppLanguage.vi,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  static const QuizStats _emptyStats = QuizStats(
    totalAnswered: 0,
    totalCorrect: 0,
    sessionCount: 0,
    bestStreak: 0,
    averageAccuracy: 0,
  );
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats, required this.strings});

  final QuizStats stats;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: <Widget>[
        _StatCard(
          icon: Icons.checklist_outlined,
          label: strings.totalAnswered,
          value: '${stats.totalAnswered}',
          color: AppTheme.primary,
        ),
        _StatCard(
          icon: Icons.percent,
          label: strings.averageAccuracy,
          value: '${(stats.averageAccuracy * 100).round()}%',
          color: AppTheme.secondary,
        ),
        _StatCard(
          icon: Icons.event_note_outlined,
          label: strings.sessionsCount,
          value: '${stats.sessionCount}',
          color: const Color(0xFF6A1B9A),
        ),
        _StatCard(
          icon: Icons.local_fire_department_outlined,
          label: strings.bestStreak,
          value: '${stats.bestStreak}',
          color: const Color(0xFFF57C00),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: color, size: 22),
            const Spacer(),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelBar extends StatelessWidget {
  const _LevelBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double clamped = value.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${(clamped * 100).round()}%',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: 8,
            color: color,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

/// Thanh tiến độ của một khối (block).
class _BlockBar extends StatelessWidget {
  const _BlockBar({required this.stat, required this.isVietnamese});

  final BlockStat stat;
  final bool isVietnamese;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String title = stat.title(isVietnamese);
    final String label = title.isEmpty
        ? 'Khối ${stat.block}'
        : '${stat.block}. $title';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${stat.correct}/${stat.answered}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 44,
              child: Text(
                '${stat.accuracyPercent.round()}%',
                textAlign: TextAlign.end,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: stat.accuracy.clamp(0.0, 1.0),
            minHeight: 6,
            color: AppTheme.primary,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}
