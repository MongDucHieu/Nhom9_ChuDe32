/// Màn hình Làm lại câu sai: đọc danh sách mã câu sai từ máy, nạp câu tương ứng,
/// hiển thị từng câu theo kiểu Luyện tập (QuestionCard + OptionTile) (Giao diện hiện đại).
///
/// Luồng:
///   Loading → đọc WrongRepository + QuestionRepository
///   Empty   → không có câu sai (chúc mừng)
///   Error   → hiện thông báo + nút Thử lại
///   Quiz    → làm từng câu, đúng → xóa khỏi danh sách, sai → giữ lại + giải thích
library;

import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/datasources/question_local_datasource.dart';
import 'package:bilingual_quiz_app/data/repositories/history_repository_impl.dart';
import 'package:bilingual_quiz_app/data/repositories/question_repository_impl.dart';
import 'package:bilingual_quiz_app/data/repositories/wrong_repository_impl.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/logic/providers/wrong_provider.dart';
import 'package:bilingual_quiz_app/ui/screens/practice_setup_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/tutor_screen.dart';
import 'package:bilingual_quiz_app/ui/widgets/question_card.dart';
import 'package:bilingual_quiz_app/ui/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Màn hình ôn tập các câu hỏi đã làm sai trong lịch sử.
class WrongRetryScreen extends StatefulWidget {
  const WrongRetryScreen({super.key, this.provider});

  /// Provider được inject (dùng khi test hoặc DI).
  final WrongProvider? provider;

  @override
  State<WrongRetryScreen> createState() => _WrongRetryScreenState();
}

class _WrongRetryScreenState extends State<WrongRetryScreen> {
  late final WrongProvider _provider;
  bool _isInternalProvider = false;

  @override
  void initState() {
    super.initState();
    if (widget.provider != null) {
      _provider = widget.provider!;
    } else {
      _isInternalProvider = true;
      _provider = WrongProvider(
        questionRepository: QuestionRepositoryImpl(
          const QuestionLocalDatasource(),
        ),
        historyRepository: HistoryRepositoryImpl(const LocalStore()),
      );
    }
    // Nạp câu sai ngay sau khi build hoàn tất — KHÔNG gọi trong build()
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.loadWrongQuestions();
    });
  }

  @override
  void dispose() {
    if (_isInternalProvider) _provider.dispose();
    super.dispose();
  }

  // ── Xác nhận xóa toàn bộ câu sai ─────────────────────────────────────────
  Future<void> _confirmClearAll(BuildContext ctx) async {
    final s = AppStringsScope.of(ctx);
    final confirmed = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Xóa toàn bộ câu sai?'),
        content: Text(s.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final wrongRepo = WrongRepositoryImpl(const LocalStore());
      await wrongRepo.clear();
      if (ctx.mounted) _provider.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);

    return ListenableBuilder(
      listenable: _provider,
      builder: (ctx, _) {
        // Trạng thái Loading
        if (_provider.isLoading) {
          return Scaffold(
            appBar: AppBar(title: Text(s.wrongRetry)),
            body: const LoadingView(message: 'Đang tải danh sách câu sai…'),
          );
        }

        // Trạng thái Error
        if (_provider.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(s.wrongRetry)),
            body: ErrorView(
              message: _provider.errorMessage ?? s.errorBody,
              retryLabel: s.retry,
              onRetry: _provider.loadWrongQuestions,
            ),
          );
        }

        // Trạng thái Empty: Chúc mừng không có câu sai
        if (_provider.isEmpty) {
          return const _WrongEmptyView();
        }

        // Màn hình làm bài câu sai
        return _WrongQuizView(
          provider: _provider,
          onClearAll: () => _confirmClearAll(context),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  Màn hình Empty: Chúc mừng không có câu sai
// ════════════════════════════════════════════════════════════════════════════

class _WrongEmptyView extends StatelessWidget {
  const _WrongEmptyView();

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.wrongRetry),
        leading: BackButton(onPressed: () => Navigator.of(context).maybePop()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('🎉', style: TextStyle(fontSize: 56)),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Tuyệt vời!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Bạn đã làm đúng tất cả các câu sai.\nHãy tiếp tục luyện tập để củng cố thêm!',
                  style: TextStyle(
                    fontSize: 14.5,
                    color: Color(0xFF64748B),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                // Nút Luyện tập thêm
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const PracticeSetupScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.school_rounded, size: 22),
                    label: const Text(
                      'Luyện tập thêm',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Nút Về trang chủ
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      side: const BorderSide(
                        color: Color(0xFFCBD5E1),
                        width: 1.2,
                      ),
                      foregroundColor: const Color(0xFF334155),
                    ),
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    icon: const Icon(Icons.home_rounded, size: 22),
                    label: Text(
                      s.backToHome,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  Màn hình làm bài câu sai
// ════════════════════════════════════════════════════════════════════════════

class _WrongQuizView extends StatelessWidget {
  const _WrongQuizView({required this.provider, required this.onClearAll});

  final WrongProvider provider;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    final lang = context.watch<LanguageProvider>().language;
    final q = provider.currentQuestion;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.wrongRetry),
        leading: BackButton(onPressed: () => Navigator.of(context).maybePop()),
        actions: [
          IconButton(
            tooltip: 'Hỏi gia sư về câu này',
            icon: const Icon(Icons.smart_toy_outlined),
            onPressed: q == null
                ? null
                : () {
                    final previousAnswer = provider.previousWrongAnswerFor(
                      q.number,
                    );
                    final contextText = [
                      'Câu hỏi: ${q.prompt(lang.code)}',
                      if (previousAnswer != null)
                        'Đáp án đã chọn sai trước đây: $previousAnswer — '
                            '${q.optionText(previousAnswer, lang.code)}',
                      'Giải thích tham khảo: ${q.explanation(lang.code)}',
                    ].join('\n');
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TutorScreen(studyContext: contextText),
                      ),
                    );
                  },
          ),
          // Nút xóa toàn bộ câu sai (có xác nhận)
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Xóa toàn bộ câu sai',
            onPressed: onClearAll,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Thanh tiến trình ────────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.zero,
            child: LinearProgressIndicator(
              value: provider.totalQuestions == 0
                  ? 0
                  : (provider.currentIndex + 1) / provider.totalQuestions,
              minHeight: 6,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFDC2626),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${s.question} ${provider.currentIndex + 1} ${s.of} ${provider.totalQuestions}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Còn lại: ${provider.totalQuestions - provider.currentIndex} câu',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (q != null && provider.nextReviewAtFor(q.codeId) != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Lịch ôn SM-2 tiếp theo: '
                  '${provider.nextReviewAtFor(q.codeId)!.toLocal()}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            ),
          if (provider.scheduleError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  provider.scheduleError!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),

          // ── Câu hỏi ─────────────────────────────────────────────────────
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: q == null
                    ? const SizedBox.shrink()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: _WrongQuestionWrapper(
                          key: ValueKey(q.number),
                          question: q,
                          lang: lang,
                          provider: provider,
                          strings: s,
                        ),
                      ),
              ),
            ),
          ),

          // ── Điều hướng Trước / Sau ─────────────────────────────────────
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: provider.currentIndex > 0
                          ? provider.previousQuestion
                          : null,
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Trước'),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed:
                          provider.currentIndex < provider.totalQuestions - 1
                          ? provider.nextQuestion
                          : null,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(s.next),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  Wrapper xử lý logic cho từng câu hỏi sai
// ════════════════════════════════════════════════════════════════════════════

class _WrongQuestionWrapper extends StatefulWidget {
  const _WrongQuestionWrapper({
    super.key,
    required this.question,
    required this.lang,
    required this.provider,
    required this.strings,
  });

  final Question question;
  final AppLang lang;
  final WrongProvider provider;
  final AppStrings strings;

  @override
  State<_WrongQuestionWrapper> createState() => _WrongQuestionWrapperState();
}

class _WrongQuestionWrapperState extends State<_WrongQuestionWrapper> {
  String? _selected;
  bool _answered = false;

  void _onSelect(String choice) {
    if (_answered) return;
    setState(() {
      _selected = choice;
      _answered = true;
    });
    // Gọi provider để cập nhật kết quả
    widget.provider.selectAnswer(widget.question.number, choice);
  }

  void _onNext() {
    if (widget.provider.currentIndex < widget.provider.totalQuestions - 1) {
      widget.provider.nextQuestion();
    } else {
      // Đã là câu cuối cùng
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast =
        widget.provider.currentIndex >= widget.provider.totalQuestions - 1;

    return QuestionCard(
      question: widget.question,
      lang: widget.lang,
      selected: _selected,
      revealAnswer: _answered,
      onSelect: _onSelect,
      onNext: _answered ? _onNext : null,
      nextLabel: isLast ? 'Hoàn thành' : widget.strings.next,
    );
  }
}
