/// Màn hình trang chủ của ứng dụng.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/result.dart';
import '../../data/models/question.dart';
import '../../l10n/app_strings.dart';
import '../../logic/providers/language_provider.dart';
import '../../logic/repositories/question_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';
import 'exam_screen.dart';
import 'practice_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'wrong_retry_screen.dart';

/// Trạng thái dữ liệu của trang chủ.
enum _HomeStatus {
  /// Đang tải bộ câu hỏi.
  loading,

  /// Tải thành công.
  success,

  /// Tải thất bại.
  error,

  /// Bộ câu hỏi rỗng.
  empty,
}

/// Trang chủ: hiển thị tiêu đề và các lối vào chức năng.
class HomeScreen extends StatefulWidget {
  /// Tạo HomeScreen.
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _HomeStatus _status = _HomeStatus.loading;
  int _totalQuestions = 0;
  int _totalBlocks = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Luôn gọi repository trong initState, KHÔNG gọi trong build().
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    if (mounted) {
      setState(() {
        _status = _HomeStatus.loading;
        _errorMessage = null;
      });
    }

    final QuestionRepository repository = context.read<QuestionRepository>();
    final Result<List<Question>> result = await repository.loadQuestions();
    if (!mounted) return;

    final List<Question>? questions = result.valueOrNull;
    setState(() {
      if (result.isFailure) {
        _status = _HomeStatus.error;
        _errorMessage = result.errorOrNull?.message;
        _totalQuestions = 0;
        _totalBlocks = 0;
      } else if (questions == null || questions.isEmpty) {
        _status = _HomeStatus.empty;
        _totalQuestions = 0;
        _totalBlocks = 0;
      } else {
        _status = _HomeStatus.success;
        _totalQuestions = questions.length;
        // Đếm số khối chủ đề có thật trong bộ đề (mỗi câu mang `block` 1..20).
        _totalBlocks = questions
            .map((Question q) => q.block)
            .where((int block) => block > 0)
            .toSet()
            .length;
      }
    });
  }

  void _openPractice() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PracticeScreen()),
    );
  }

  void _openExam() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ExamScreen()),
    );
  }

  void _openStats() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const StatsScreen()),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  void _openWrongRetry() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const WrongRetryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings strings = context.watch<AppStrings>();
    final LanguageProvider languageProvider = context.watch<LanguageProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appTitle),
        actions: <Widget>[
          IconButton(
            tooltip: strings.openSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadQuestions,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              _HeaderCard(
                title: strings.appTitle,
                subtitle: strings.appSubtitle,
                sectionLabel: strings.home,
                totalQuestions: _totalQuestions,
                totalBlocks: _totalBlocks,
                loading: _status == _HomeStatus.loading,
                languageLabel: languageProvider.language.label,
                questionsLabel: strings.questions,
                blocksLabel: strings.blocks,
              ),
              const SizedBox(height: 16),
              _buildStatusView(strings),
              const SizedBox(height: 24),
              Text(
                strings.mainFeatures,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _FeatureCard(
                icon: Icons.school_outlined,
                title: strings.practice,
                subtitle: strings.practice,
                color: AppTheme.primary,
                onTap: _openPractice,
              ),
              const SizedBox(height: 12),
              _FeatureCard(
                icon: Icons.timer_outlined,
                title: strings.exam,
                subtitle: strings.exam,
                color: const Color(0xFFF57C00),
                onTap: _openExam,
              ),
              const SizedBox(height: 12),
              _FeatureCard(
                icon: Icons.insights_outlined,
                title: strings.stats,
                subtitle: strings.stats,
                color: AppTheme.secondary,
                onTap: _openStats,
              ),
              const SizedBox(height: 24),
              Text(
                strings.tools,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _FeatureCard(
                icon: Icons.replay_outlined,
                title: strings.wrongRetry,
                subtitle: strings.noWrongQuestions,
                color: const Color(0xFFC62828),
                onTap: _openWrongRetry,
              ),
              const SizedBox(height: 12),
              _FeatureCard(
                icon: Icons.settings_outlined,
                title: strings.settings,
                subtitle: strings.generalSection,
                color: const Color(0xFF6A1B9A),
                onTap: _openSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Dựng view tương ứng với 3 trạng thái: Loading / Error / Empty.
  Widget _buildStatusView(AppStrings strings) {
    switch (_status) {
      case _HomeStatus.loading:
        return SizedBox(
          height: 220,
          child: LoadingView(message: strings.loading),
        );
      case _HomeStatus.error:
        return SizedBox(
          height: 220,
          child: ErrorView(
            message: _errorMessage ?? strings.errorBody,
            retryLabel: strings.retry,
            onRetry: _loadQuestions,
          ),
        );
      case _HomeStatus.empty:
        return SizedBox(
          height: 220,
          child: EmptyView(
            message: strings.emptyBody,
            actionLabel: strings.retry,
            onAction: _loadQuestions,
          ),
        );
      case _HomeStatus.success:
        return const SizedBox.shrink();
    }
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.title,
    required this.subtitle,
    required this.sectionLabel,
    required this.totalQuestions,
    required this.totalBlocks,
    required this.loading,
    required this.languageLabel,
    required this.questionsLabel,
    required this.blocksLabel,
  });

  final String title;
  final String subtitle;
  final String sectionLabel;
  final int totalQuestions;
  final int totalBlocks;
  final bool loading;
  final String languageLabel;
  final String questionsLabel;
  final String blocksLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              sectionLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Icon(
                  Icons.quiz_outlined,
                  size: 18,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 6),
                Text(
                  loading ? '...' : '$totalQuestions',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  questionsLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.grid_view_outlined,
                  size: 18,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 6),
                Text(
                  loading ? '...' : '$totalBlocks',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  blocksLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.translate,
                  size: 18,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 6),
                Text(
                  languageLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
