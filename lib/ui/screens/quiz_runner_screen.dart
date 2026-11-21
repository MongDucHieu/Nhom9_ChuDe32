/// Màn hình làm bài dùng chung cho Luyện tập / Thi thử / Ôn lại câu sai.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../core/result.dart';
import '../../data/models/question.dart';
import '../../l10n/app_strings.dart';
import '../../logic/providers/language_provider.dart';
import '../../logic/services/quiz_service.dart';
import '../theme/app_theme.dart';
import '../widgets/option_tile.dart';
import '../widgets/question_card.dart';
import '../widgets/state_views.dart';
import 'result_screen.dart';

/// Màn hình chạy một bài trắc nghiệm.
class QuizRunnerScreen extends StatefulWidget {
  /// Tạo QuizRunnerScreen.
  const QuizRunnerScreen({
    super.key,
    required this.mode,
    this.questionCount,
    this.titleOverride,
    this.questionIds,
  });

  /// Chế độ làm bài.
  final QuizMode mode;

  /// Số câu (null = lấy toàn bộ bộ câu hỏi).
  final int? questionCount;

  /// Ghi đè tiêu đề màn hình.
  final String? titleOverride;

  /// Danh sách mã câu cụ thể cần làm (dùng cho ôn lại câu sai).
  ///
  /// Nếu không null, màn hình sẽ nạp đúng các câu này.
  final List<String>? questionIds;

  @override
  State<QuizRunnerScreen> createState() => _QuizRunnerScreenState();
}

class _QuizRunnerScreenState extends State<QuizRunnerScreen> {
  List<Question> _questions = const <Question>[];
  final Map<String, String> _answers = <String, String>{};
  int _index = 0;
  bool _loading = true;
  String? _errorMessage;
  DateTime? _startedAt;
  bool _revealed = false;

  /// Số giây còn lại của bài thi (chỉ dùng ở chế độ thi).
  int _remainingSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    final QuizService service = context.read<QuizService>();
    final List<String>? ids = widget.questionIds;
    final Result<List<Question>> result;
    if (ids != null) {
      // Ôn lại câu sai: nạp đúng các câu đã lưu.
      final List<Question> loaded = <Question>[];
      for (final String id in ids) {
        final Question? question =
            await service.getQuestionByCode(id);
        if (question != null) loaded.add(question);
      }
      result = Success<List<Question>>(loaded);
    } else {
      result = switch (widget.mode) {
        QuizMode.practice =>
          await service.buildPracticeSet(count: widget.questionCount),
        QuizMode.exam =>
          await service.buildExamSet(count: widget.questionCount ?? 20),
      };
    }

    if (!mounted) return;

    setState(() {
      _loading = false;
      final List<Question>? questions = result.valueOrNull;
      if (questions == null) {
        _errorMessage = result.errorOrNull?.message ?? 'Unknown error';
        _questions = const <Question>[];
      } else {
        _questions = questions;
        _startedAt = DateTime.now();
      }
    });

    _startTimer();
  }

  /// Bắt đầu đếm ngược cho chế độ thi (nếu bật trong cài đặt).
  void _startTimer() {
    _timer?.cancel();
    _timer = null;
    if (widget.mode != QuizMode.exam) return;

    final AppState appState = context.read<AppState>();
    if (!appState.examTimerEnabled) return;

    _remainingSeconds = appState.examDurationSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        _remainingSeconds = 0;
        _finish();
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  /// Định dạng thời gian còn lại thành `mm:ss`.
  String get _remainingLabel {
    final int minutes = _remainingSeconds ~/ 60;
    final int seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Question? get _current =>
      _index >= 0 && _index < _questions.length ? _questions[_index] : null;

  bool get _isVietnamese =>
      context.watch<LanguageProvider>().language == AppLanguage.vi;

  void _select(String label) {
    if (_revealed && widget.mode == QuizMode.exam) return;
    final Question? question = _current;
    if (question == null) return;
    setState(() {
      _answers[question.id] = label;
      _revealed = true;
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    _timer = null;

    // Câu chưa trả lời KHÔNG được coi là đúng: chỉ chấm những câu đã chọn.
    final QuizService service = context.read<QuizService>();
    final Result<QuizResult> result = await service.finalize(
      questions: _questions,
      answers: _answers,
      mode: widget.mode,
      startedAt: _startedAt ?? DateTime.now(),
    );

    if (!mounted) return;

    final QuizResult? quizResult = result.valueOrNull;
    if (quizResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<AppStrings>().errorBody)),
      );
      return;
    }

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(result: quizResult, questions: _questions),
      ),
    );
  }

  void _next() {
    if (_index < _questions.length - 1) {
      setState(() {
        _index++;
        _revealed = false;
      });
    } else {
      _finish();
    }
  }

  void _previous() {
    if (_index > 0) {
      setState(() {
        _index--;
        _revealed = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppState appState = context.watch<AppState>();
    final AppStrings strings = context.watch<AppStrings>();
    final String title = widget.titleOverride ??
        (widget.mode == QuizMode.exam ? strings.exam : strings.practice);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: <Widget>[
          if (widget.mode == QuizMode.exam && _remainingSeconds > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.timer_outlined, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      _remainingLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: strings.close,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(child: _buildBody(context, theme, strings, appState)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ThemeData theme,
    AppStrings strings,
    AppState appState,
  ) {
    if (_loading) {
      return LoadingView(message: strings.loading);
    }
    if (_errorMessage != null) {
      return ErrorView(
        message: strings.errorBody,
        retryLabel: strings.retry,
        onRetry: _load,
      );
    }
    if (_questions.isEmpty) {
      return EmptyView(message: strings.emptyBody);
    }

    final Question question = _current!;
    final String? selected = _answers[question.id];
    final bool showResult = _revealed && widget.mode == QuizMode.practice;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: LinearProgressIndicator(
            value: (_index + 1) / _questions.length,
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              QuestionCard(
                question: question,
                isVietnamese: _isVietnamese,
                progress: strings.questionProgress(_index + 1, _questions.length),
                showEnglish: appState.showEnglish,
                code: question.code,
              ),
              const SizedBox(height: 16),
              for (final QuestionOption option in question.options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OptionTile(
                    label: option.label,
                    text: option.text(_isVietnamese),
                    state: _stateFor(option.label, selected, showResult),
                    enabled: !(widget.mode == QuizMode.exam && _revealed),
                    onTap: () => _select(option.label),
                  ),
                ),
              if (showResult && appState.showExplanations) ...<Widget>[
                const SizedBox(height: 8),
                _ExplanationPanel(
                  question: question,
                  isVietnamese: _isVietnamese,
                  strings: strings,
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: <Widget>[
                if (_index > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previous,
                      child: Text(strings.previous),
                    ),
                  ),
                if (_index > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _next,
                    child: Text(
                      _index == _questions.length - 1 ? strings.finish : strings.next,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  OptionState _stateFor(String label, String? selected, bool showResult) {
    if (!showResult) {
      // Trong chế độ thi, chỉ đánh dấu đã chọn (chưa chấm điểm).
      if (selected == label) return OptionState.selected;
      return OptionState.idle;
    }
    if (label == _current!.answer) {
      return selected == label ? OptionState.selectedCorrect : OptionState.revealCorrect;
    }
    if (selected == label) return OptionState.selectedWrong;
    return OptionState.idle;
  }
}

class _ExplanationPanel extends StatelessWidget {
  const _ExplanationPanel({
    required this.question,
    required this.isVietnamese,
    required this.strings,
  });

  final Question question;
  final bool isVietnamese;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? explanation = question.explanation(isVietnamese);
    final QuestionOption? correct = question.optionByLabel(question.answer);

    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.lightbulb_outline,
                    size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  strings.explanation,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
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
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
