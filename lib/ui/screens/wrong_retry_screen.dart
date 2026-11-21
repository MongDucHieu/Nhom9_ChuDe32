/// Màn hình ôn lại các câu sai.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../data/models/question.dart';
import '../../l10n/app_strings.dart';
import '../../logic/services/quiz_service.dart';
import '../widgets/state_views.dart';
import 'quiz_runner_screen.dart';

/// Màn hình ôn lại câu sai đã lưu.
class WrongRetryScreen extends StatefulWidget {
  /// Tạo WrongRetryScreen.
  const WrongRetryScreen({super.key});

  @override
  State<WrongRetryScreen> createState() => _WrongRetryScreenState();
}

class _WrongRetryScreenState extends State<WrongRetryScreen> {
  List<Question> _questions = const <Question>[];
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

    final QuizService service = context.read<QuizService>();
    final result = await service.buildWrongRetrySet();
    if (!mounted) return;

    setState(() {
      _loading = false;
      final List<Question>? questions = result.valueOrNull;
      if (questions == null) {
        _errorMessage = result.errorOrNull?.message ?? 'Unknown error';
        _questions = const <Question>[];
      } else {
        _questions = questions;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppState appState = context.watch<AppState>();
    final AppStrings strings = appState.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.wrongRetryTitle)),
      body: SafeArea(child: _buildBody(strings)),
    );
  }

  Widget _buildBody(AppStrings strings) {
    if (_loading) {
      return LoadingView(message: strings.loading);
    }
    if (_errorMessage != null) {
      return ErrorView(
        message: strings.errorStorage,
        retryLabel: strings.retry,
        onRetry: _load,
      );
    }
    if (_questions.isEmpty) {
      return EmptyView(
        message: strings.noWrongQuestions,
        actionLabel: strings.backHome,
        onAction: () => Navigator.of(context).pop(),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              '${strings.wrongRetryTitle}: ${_questions.length}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => QuizRunnerScreen(
                        mode: QuizMode.practice,
                        titleOverride: strings.wrongRetryTitle,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow),
                label: Text(strings.practice),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
