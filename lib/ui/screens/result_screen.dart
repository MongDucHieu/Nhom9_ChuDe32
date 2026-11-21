/// Màn hình hiển thị kết quả sau khi làm bài.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/question.dart';
import '../../data/models/quiz_result.dart';
import '../../l10n/app_strings.dart';
import '../../logic/providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/option_tile.dart';
import '../widgets/question_card.dart';
import '../widgets/state_views.dart';

/// Màn hình kết quả.
class ResultScreen extends StatefulWidget {
  /// Tạo ResultScreen từ [result] và danh sách [questions] đã làm.
  const ResultScreen({super.key, required this.result, this.questions = const <Question>[]});

  /// Kết quả phiên làm bài.
  final QuizResult result;

  /// Các câu hỏi đã làm (tuỳ chọn, dùng để xem lại).
  final List<Question> questions;

  // TODO(tv2): thêm biểu đồ phân bố điểm theo cấp độ và nút chia sẻ kết quả.

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _reviewWrong = false;

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = context.watch<AppStrings>();
    final LanguageProvider languageProvider = context.watch<LanguageProvider>();
    final QuizResult result = widget.result;

    final List<Question> wrongQuestions = widget.questions
        .where((Question q) => result.wrongQuestionIds.contains(q.id))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.result),
        leading: IconButton(
          icon: const Icon(Icons.home_outlined),
          tooltip: strings.backToHome,
          onPressed: () =>
              Navigator.of(context).popUntil((Route<void> route) => route.isFirst),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            _ScoreCard(result: result, strings: strings),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).popUntil(
                        (Route<void> route) => route.isFirst,
                      );
                    },
                    icon: const Icon(Icons.home_outlined),
                    label: Text(strings.backToHome),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _retry(context),
                    icon: const Icon(Icons.refresh),
                    label: Text(strings.tryAgain),
                  ),
                ),
              ],
            ),
            if (wrongQuestions.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              SizedBox(
                height: AppTheme.minButtonHeight,
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _reviewWrong = !_reviewWrong);
                  },
                  icon: Icon(
                    _reviewWrong ? Icons.expand_less : Icons.expand_more,
                  ),
                  label: Text('${strings.reviewWrong} (${wrongQuestions.length})'),
                ),
              ),
            ],
            if (_reviewWrong) ...<Widget>[
              const SizedBox(height: 12),
              for (final Question question in wrongQuestions)
                _WrongQuestionReview(
                  question: question,
                  selectedAnswer: result.answers[question.id],
                  isVietnamese: languageProvider.language == AppLanguage.vi,
                  strings: strings,
                ),
            ],
            if (wrongQuestions.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: EmptyView(
                  message: strings.noWrongQuestions,
                  icon: Icons.celebration_outlined,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _retry(BuildContext context) {
    Navigator.of(context).pop();
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.result, required this.strings});

  final QuizResult result;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int minutes = result.durationSeconds ~/ 60;
    final int seconds = result.durationSeconds % 60;

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            Text(
              '${strings.score}: ${result.score.toStringAsFixed(1)}/10',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                _StatItem(
                  label: strings.correctCount,
                  value: '${result.correctCount}',
                  color: AppTheme.correct,
                ),
                _StatItem(
                  label: strings.wrongCount,
                  value: '${result.wrongCount}',
                  color: AppTheme.wrong,
                ),
                _StatItem(
                  label: strings.accuracy,
                  value: '${(result.accuracy * 100).round()}%',
                  color: theme.colorScheme.primary,
                ),
                _StatItem(
                  label: strings.time,
                  value: '$minutes:${seconds.toString().padLeft(2, '0')}',
                  color: theme.colorScheme.tertiary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
      ],
    );
  }
}

class _WrongQuestionReview extends StatelessWidget {
  const _WrongQuestionReview({
    required this.question,
    required this.selectedAnswer,
    required this.isVietnamese,
    required this.strings,
  });

  final Question question;
  final String? selectedAnswer;
  final bool isVietnamese;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? explanation = question.explanation(isVietnamese);
    final QuestionOption? correct = question.optionByLabel(question.answer);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            QuestionCard(
              question: question,
              isVietnamese: isVietnamese,
              showEnglish: false,
            ),
            const SizedBox(height: 12),
            for (final QuestionOption option in question.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OptionTile(
                  label: option.label,
                  text: option.text(isVietnamese),
                  state: option.label == question.answer
                      ? OptionState.revealCorrect
                      : (option.label == selectedAnswer
                          ? OptionState.selectedWrong
                          : OptionState.idle),
                  enabled: false,
                ),
              ),
            Text(
              '${strings.correctAnswer}: ${question.answer}'
              '${correct == null ? '' : ' — ${correct.text(isVietnamese)}'}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.correct,
              ),
            ),
            if (explanation != null && explanation.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                explanation,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
