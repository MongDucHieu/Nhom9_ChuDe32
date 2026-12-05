/// Màn hình Thi thử: cấu hình → làm bài → kết quả (Giao diện hiện đại).
///
/// Luồng: [_ExamConfigView] → [_ExamQuizView] → ResultScreen.
/// Timer tự động tạm dừng khi app vào nền, tiếp tục khi quay lại.
library;

import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/datasources/question_local_datasource.dart';
import 'package:bilingual_quiz_app/data/repositories/history_repository_impl.dart';
import 'package:bilingual_quiz_app/data/repositories/question_repository_impl.dart';
import 'package:bilingual_quiz_app/data/datasources/supabase_config.dart';
import 'package:bilingual_quiz_app/core/app_route_observer.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/repositories/supabase_learning_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/live_exam_monitoring_repository.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/exam_provider.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/ui/screens/result_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/tutor_screen.dart';
import 'package:bilingual_quiz_app/ui/widgets/question_card.dart';
import 'package:bilingual_quiz_app/ui/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';

/// Màn hình Thi thử có đếm ngược thời gian.
class ExamScreen extends StatefulWidget {
  const ExamScreen({
    super.key,
    this.provider,
    this.roomId,
    this.studentId,
    this.studentName,
    this.examId,
    this.initialQuestionCount,
    this.initialDurationMinutes,
    this.questionOverride,
  });

  /// Provider được inject (dùng cho test hoặc DI).
  final ExamProvider? provider;
  final String? roomId;
  final String? studentId;
  final String? studentName;
  final String? examId;
  final int? initialQuestionCount;
  final int? initialDurationMinutes;
  final List<Question>? questionOverride;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen>
    with WidgetsBindingObserver, RouteAware {
  late final ExamProvider _provider;
  bool _isInternalProvider = false;
  bool _isConfiguring = true;
  bool _manualSubmissionInProgress = false;
  PageRoute<dynamic>? _observedRoute;

  // ── Cấu hình ca thi ──────────────────────────────────────────────────────
  int _selectedCount = 20;
  int _selectedMinutes = 15;
  int? _selectedBlock; // null = tất cả khối

  static const _countOptions = [10, 20, 30, 50];
  static const _minuteOptions = [10, 15, 30, 45];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.provider != null) {
      _provider = widget.provider!;
    } else {
      _isInternalProvider = true;
      final liveMonitoring = SupabaseConfig.isConfigured
          ? SupabaseLiveExamMonitoringRepository(SupabaseConfig.client)
          : null;
      _provider = ExamProvider(
        questionRepository: QuestionRepositoryImpl(
          const QuestionLocalDatasource(),
        ),
        historyRepository: HistoryRepositoryImpl(const LocalStore()),
        attemptSaver: SupabaseConfig.isConfigured
            ? (result, questions, answers) =>
                  SupabaseLearningRepository(SupabaseConfig.client).saveAttempt(
                    result: result,
                    questions: questions,
                    answers: answers,
                  )
            : null,
        liveAttemptStarter: liveMonitoring?.start,
        exitEventReporter: liveMonitoring?.recordEvent,
      );
    }
    if (widget.questionOverride != null) {
      _selectedCount =
          widget.initialQuestionCount ?? widget.questionOverride!.length;
      _selectedMinutes = widget.initialDurationMinutes ?? 15;
      _isConfiguring = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _provider.startExam(
          count: _selectedCount,
          durationSeconds: _selectedMinutes * 60,
          roomId: widget.roomId,
          examId: widget.examId,
          studentId: widget.studentId,
          studentName: widget.studentName,
          questionOverride: widget.questionOverride,
        );
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _loadDefaultExamSettings(),
      );
    }
  }

  Future<void> _loadDefaultExamSettings() async {
    final response = await const LocalStore().loadSettings();
    if (!mounted || response is! Ok<Map<String, dynamic>>) return;
    final settings = response.value;
    final count = settings['examQuestionCount'];
    final minutes = settings['examMinutes'];
    setState(() {
      if (count is int && _countOptions.contains(count)) _selectedCount = count;
      if (minutes is int && _minuteOptions.contains(minutes)) {
        _selectedMinutes = minutes;
      }
    });
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    if (_isInternalProvider) {
      _provider.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _observedRoute) {
      if (_observedRoute != null) appRouteObserver.unsubscribe(this);
      _observedRoute = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPushNext() {
    if (!_isConfiguring && !_provider.isSubmitted) {
      _provider.pause();
      _provider.recordExitEvent('screen_covered');
    }
  }

  @override
  void didPopNext() => _provider.resume();

  /// Tạm dừng timer khi app bị ẩn xuống nền, tiếp tục khi quay lại.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isConfiguring && !_provider.isSubmitted) {
      if (state == AppLifecycleState.paused ||
          state == AppLifecycleState.inactive) {
        _provider.pause();
        _provider.recordExitEvent(
          state == AppLifecycleState.paused ? 'app_background' : 'lost_focus',
        );
      } else if (state == AppLifecycleState.resumed) {
        _provider.resume();
      }
    }
  }

  // ── Khởi động bài thi ────────────────────────────────────────────────────
  Future<void> _startExam() async {
    setState(() => _isConfiguring = false);
    await _provider.startExam(
      count: _selectedCount,
      durationSeconds: _selectedMinutes * 60,
      block: _selectedBlock,
      roomId: widget.roomId,
      examId: widget.examId,
      studentId: widget.studentId,
      studentName: widget.studentName,
      questionOverride: widget.questionOverride,
    );
  }

  // ── Nộp bài thủ công (có xác nhận) ──────────────────────────────────────
  Future<void> _confirmSubmit(BuildContext ctx) async {
    final s = AppStringsScope.of(ctx);
    final confirmed = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text(s.submit),
        content: const Text('Bạn chắc chắn muốn nộp bài? Vẫn còn thời gian!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tiếp tục làm'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.submit),
          ),
        ],
      ),
    );
    if (confirmed == true && ctx.mounted) {
      await _doSubmit(ctx);
    }
  }

  Future<void> _doSubmit(BuildContext ctx) async {
    _manualSubmissionInProgress = true;
    final result = await _provider.submitExam();
    if (!ctx.mounted) return;
    Navigator.of(ctx).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          result: result,
          questions: _provider.questions,
          persistenceWarning: _provider.persistenceError,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);

    return ListenableBuilder(
      listenable: _provider,
      builder: (ctx, _) {
        // Tự động chuyển sang ResultScreen khi hết giờ và đã nộp
        if (!_manualSubmissionInProgress &&
            !_isConfiguring &&
            _provider.isSubmitted &&
            !_provider.isFinalizing &&
            _provider.result != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ResultScreen(
                  result: _provider.result!,
                  questions: _provider.questions,
                  persistenceWarning: _provider.persistenceError,
                ),
              ),
            );
          });
        }

        if (_provider.isLocked) {
          return Scaffold(
            appBar: AppBar(title: const Text('Bài thi đã bị khóa')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 48,
                      color: AppColors.danger,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Bài thi đã dừng sau khi hệ thống ghi nhận nhiều lần ứng dụng mất focus hoặc vào nền. '
                      'Đây là tín hiệu kỹ thuật, không phải kết luận gian lận. Giáo viên có thể xem báo cáo sự kiện.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Rời bài thi'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (_isConfiguring) {
          return _ExamConfigView(
            selectedCount: _selectedCount,
            selectedMinutes: _selectedMinutes,
            selectedBlock: _selectedBlock,
            countOptions: _countOptions,
            minuteOptions: _minuteOptions,
            onCountChanged: (v) => setState(() => _selectedCount = v),
            onMinutesChanged: (v) => setState(() => _selectedMinutes = v),
            onBlockChanged: (v) => setState(() => _selectedBlock = v),
            onStart: _startExam,
          );
        }

        // Trạng thái Loading
        if (_provider.isLoading) {
          return Scaffold(
            appBar: AppBar(title: Text(s.exam)),
            body: const LoadingView(message: 'Đang chuẩn bị đề thi…'),
          );
        }

        // Trạng thái Error
        if (_provider.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(s.exam)),
            body: ErrorView(
              message: _provider.errorMessage ?? s.errorBody,
              retryLabel: s.retry,
              onRetry: _startExam,
            ),
          );
        }

        // Trạng thái Empty
        if (_provider.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(s.exam)),
            body: EmptyView(
              message: 'Không có câu hỏi cho lựa chọn này.',
              actionLabel: s.backToHome,
              onAction: () => Navigator.of(context).popUntil((r) => r.isFirst),
            ),
          );
        }

        // Màn hình làm bài
        return _ExamQuizView(
          provider: _provider,
          onSubmit: () => _confirmSubmit(context),
        );
      },
    );
  }
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
//  Màn hình CẤU HÌNH ca thi
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

class _ExamConfigView extends StatelessWidget {
  const _ExamConfigView({
    required this.selectedCount,
    required this.selectedMinutes,
    required this.selectedBlock,
    required this.countOptions,
    required this.minuteOptions,
    required this.onCountChanged,
    required this.onMinutesChanged,
    required this.onBlockChanged,
    required this.onStart,
  });

  final int selectedCount;
  final int selectedMinutes;
  final int? selectedBlock;
  final List<int> countOptions;
  final List<int> minuteOptions;
  final ValueChanged<int> onCountChanged;
  final ValueChanged<int> onMinutesChanged;
  final ValueChanged<int?> onBlockChanged;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.exam),
        leading: BackButton(onPressed: () => Navigator.of(context).maybePop()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppStyles.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            children: [
              // Header banner thông tin thi thử
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.timer_outlined,
                        color: AppColors.warning,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thi thử tính giờ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Làm bài trong thời gian quy định, tự động nộp khi hết giờ',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Số câu ──────────────────────────────────────────────────
              const Text(
                'Số câu hỏi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: countOptions.map((n) {
                  final isSelected = selectedCount == n;
                  return ChoiceChip(
                    label: Text(
                      '$n câu',
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.warning
                            : AppColors.inkSecondary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.warningSoft,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.understand
                          : AppColors.hairlineStrong,
                      width: isSelected ? 1.5 : 1,
                    ),
                    onSelected: (_) => onCountChanged(n),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // ── Thời gian ───────────────────────────────────────────────
              const Text(
                'Thời gian (phút)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: minuteOptions.map((m) {
                  final isSelected = selectedMinutes == m;
                  return ChoiceChip(
                    label: Text(
                      '$m phút',
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.warning
                            : AppColors.inkSecondary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.warningSoft,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.understand
                          : AppColors.hairlineStrong,
                      width: isSelected ? 1.5 : 1,
                    ),
                    onSelected: (_) => onMinutesChanged(m),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // ── Khối kiến thức ──────────────────────────────────────────
              const Text(
                'Khối kiến thức',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(
                      'Tất cả (300 câu)',
                      style: TextStyle(
                        fontWeight: selectedBlock == null
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selectedBlock == null
                            ? AppColors.accent
                            : AppColors.inkSecondary,
                      ),
                    ),
                    selected: selectedBlock == null,
                    selectedColor: AppColors.accentSoft,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: selectedBlock == null
                          ? AppColors.accent
                          : AppColors.hairlineStrong,
                      width: selectedBlock == null ? 1.5 : 1,
                    ),
                    onSelected: (_) => onBlockChanged(null),
                  ),
                  ...List.generate(20, (i) => i + 1).map((b) {
                    final isSelected = selectedBlock == b;
                    return ChoiceChip(
                      label: Text(
                        'Khối $b',
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.inkSecondary,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.accentSoft,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.accent
                            : AppColors.hairlineStrong,
                        width: isSelected ? 1.5 : 1,
                      ),
                      onSelected: (_) => onBlockChanged(b),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 32),

              // ── Nút Bắt đầu ─────────────────────────────────────────────
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                  onPressed: onStart,
                  icon: const Icon(Icons.play_arrow_rounded, size: 24),
                  label: Text(
                    s.start,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
//  Màn hình LÀM BÀI
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

class _ExamQuizView extends StatefulWidget {
  const _ExamQuizView({required this.provider, required this.onSubmit});

  final ExamProvider provider;
  final VoidCallback onSubmit;

  @override
  State<_ExamQuizView> createState() => _ExamQuizViewState();
}

class _ExamQuizViewState extends State<_ExamQuizView> {
  bool _showReviewGrid = false;

  ExamProvider get _p => widget.provider;

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    final lang = context.watch<LanguageProvider>().language;
    final q = _p.currentQuestion;
    final isWarning = _p.isWarning;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Text(s.exam),
            const Spacer(),
            // Đồng hồ đếm ngược thiết kế dạng Pill nổi bật
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isWarning
                    ? AppColors.dangerSoft
                    : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: isWarning
                      ? AppColors.danger
                      : AppColors.hairlineStrong,
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isWarning
                        ? Icons.warning_amber_rounded
                        : Icons.timer_outlined,
                    color: isWarning
                        ? AppColors.danger
                        : AppColors.inkSecondary,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isWarning
                          ? AppColors.danger
                          : AppColors.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    child: Text(_p.formattedRemainingTime),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Gia sư AI',
            icon: const Icon(Icons.smart_toy_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const TutorScreen(activeExam: true),
              ),
            ),
          ),
          // Nút xem lưới câu hỏi
          IconButton(
            icon: Icon(
              _showReviewGrid
                  ? Icons.grid_off_rounded
                  : Icons.grid_view_rounded,
            ),
            tooltip: 'Xem tổng quan',
            onPressed: () => setState(() => _showReviewGrid = !_showReviewGrid),
          ),
          // Nút nộp bài (Giữ nguyên TextButton để tương thích widget test)
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
            ),
            onPressed: widget.onSubmit,
            child: Text(
              s.submit,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Thanh tiến trình ──────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.zero,
            child: LinearProgressIndicator(
              value: _p.totalQuestions == 0
                  ? 0
                  : (_p.currentIndex + 1) / _p.totalQuestions,
              minHeight: 6,
              backgroundColor: AppColors.hairline,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.accent,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            color: AppColors.surfaceMuted,
            child: const Text(
              'Ứng dụng ghi nhận sự kiện mất focus hoặc rời màn hình khi nền tảng thông báo; không phát hiện mọi hình thức gian lận.',
              style: TextStyle(fontSize: 11, color: AppColors.inkMuted),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${s.question} ${_p.currentIndex + 1} ${s.of} ${_p.totalQuestions}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSecondary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    'Đã làm: ${_p.userAnswers.length}/${_p.totalQuestions}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Lưới xem lại hoặc câu hỏi ────────────────────────────────
          Expanded(
            child: _showReviewGrid
                ? _ReviewGrid(
                    provider: _p,
                    onTap: (i) {
                      _p.goToQuestion(i);
                      setState(() => _showReviewGrid = false);
                    },
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppStyles.maxReadingWidth),
                      child: q == null
                          ? const SizedBox.shrink()
                          : SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: QuestionCard(
                                question: q,
                                lang: lang,
                                selected: _p.selectedAnswerFor(q.number),
                                revealAnswer: false, // Không lộ đáp án khi thi
                                onSelect: (choice) {
                                  _p.selectAnswer(q.number, choice);
                                },
                                onNext: _p.currentIndex < _p.totalQuestions - 1
                                    ? _p.nextQuestion
                                    : null,
                                nextLabel:
                                    _p.currentIndex < _p.totalQuestions - 1
                                    ? s.next
                                    : null,
                              ),
                            ),
                    ),
                  ),
          ),

          // ── Điều hướng Trước / Sau ────────────────────────────────────
          if (!_showReviewGrid)
            SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.hairline)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        onPressed: _p.currentIndex > 0
                            ? _p.previousQuestion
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
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        onPressed: _p.currentIndex < _p.totalQuestions - 1
                            ? _p.nextQuestion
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

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
//  Lưới xem tổng quan câu hỏi
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

class _ReviewGrid extends StatelessWidget {
  const _ReviewGrid({required this.provider, required this.onTap});

  final ExamProvider provider;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(18),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 64,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemCount: provider.totalQuestions,
      itemBuilder: (ctx, i) {
        final q = provider.questions[i];
        final answered = provider.userAnswers.containsKey(q.number);
        final isCurrent = i == provider.currentIndex;

        Color bg;
        Color fg;
        Border? border;

        if (isCurrent) {
          bg = AppColors.accent;
          fg = Colors.white;
          border = Border.all(color: AppColors.accent, width: 2);
        } else if (answered) {
          bg = AppColors.accentSoft;
          fg = AppColors.accent;
          border = Border.all(color: AppColors.accentBorder, width: 1.2);
        } else {
          bg = AppColors.surfaceMuted;
          fg = AppColors.inkMuted;
          border = Border.all(color: AppColors.hairline, width: 1);
        }

        return Semantics(
          label: 'Câu ${i + 1}${answered ? ", đã trả lời" : ", chưa trả lời"}',
          button: true,
          child: Material(
            color: bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: border.top,
            ),
            child: InkWell(
              onTap: () => onTap(i),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Center(
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    color: fg,
                    fontSize: 15,
                    fontWeight: isCurrent || answered
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
