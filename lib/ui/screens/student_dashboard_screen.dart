import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/core/vietnam_datetime.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/datasources/supabase_config.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/models/student_gamification.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';
import 'package:bilingual_quiz_app/data/repositories/account_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/history_repository_impl.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/student_gamification_repository.dart';
import 'package:bilingual_quiz_app/ui/screens/exam_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/practice_setup_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/tutor_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/wrong_retry_screen.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:bilingual_quiz_app/ui/widgets/shared_dashboard_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({
    super.key,
    required this.profile,
    required this.repository,
    required this.learningRepository,
  });

  final UserProfile profile;
  final AccountRepository repository;
  final LearningRepository learningRepository;

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final _pin = TextEditingController();
  List<AttemptSummary> _attempts = const [];
  List<SectionProgress> _sections = const [];
  bool _loading = true;
  bool _joining = false;
  bool _gamificationLoading = true;
  String? _error;
  String? _gamificationError;
  StudentGamification? _gamification;

  /// Số lượng câu sai đã ghi nhận từ lịch sử làm bài trên máy.
  ///
  /// Dùng để bật/tắt nút "Làm lại câu sai" — chỉ hiện khi có ít nhất 1 câu sai.
  int _wrongQuestionCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _loadGamification();
    _loadWrongQuestionCount();
  }

  /// Đếm số câu sai từ lịch sử làm bài lưu trên máy.
  ///
  /// Lưu ý về nguồn dữ liệu: `ExamScreen`/`PracticeScreen` ghi kết quả vào
  /// **cả** lịch sử cục bộ (`LocalStore`) lẫn Supabase, nên lịch sử cục bộ
  /// có đủ `wrongNumbers` để dựng danh sách câu sai. Việc đọc lịch sử cục bộ
  /// giúp tính năng "Làm lại câu sai" hoạt động kể cả khi mất mạng.
  ///
  /// Lượt làm lại được lưu thành một `QuizResult` **mới** với `mode: 'retry'`
  /// nên không ghi đè hay làm hỏng lịch sử bài làm gốc.
  Future<void> _loadWrongQuestionCount() async {
    const repo = HistoryRepositoryImpl(LocalStore());
    final result = await repo.getHistory();
    if (!mounted) return;
    final history = result.valueOrNull ?? const <QuizResult>[];
    final count = history
        .expand((item) => item.wrongNumbers)
        .toSet()
        .length;
    setState(() {
      _wrongQuestionCount = count;
    });
  }

  /// Mở luồng làm lại câu sai — tái sử dụng nguyên màn hình
  /// [WrongRetryScreen] và logic `WrongProvider` sẵn có.
  Future<void> _openWrongRetry() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WrongRetryScreen()),
    );
    // Sau khi làm lại, danh sách câu sai có thể thay đổi → cập nhật lại số lượng.
    if (mounted) _loadWrongQuestionCount();
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final responses = await Future.wait([
      widget.learningRepository.getStudentAttempts(),
      widget.learningRepository.getStudentSectionProgress(),
    ]);
    if (!mounted) return;
    final attempts = responses[0] as Result<List<AttemptSummary>>;
    final sections = responses[1] as Result<List<SectionProgress>>;
    final error = attempts.valueOrNull == null
        ? (attempts as Err<List<AttemptSummary>>).error.message
        : sections.valueOrNull == null
        ? (sections as Err<List<SectionProgress>>).error.message
        : null;
    setState(() {
      _attempts = attempts.valueOrNull ?? const [];
      _sections = sections.valueOrNull ?? const [];
      _error = error;
      _loading = false;
    });
  }

  Future<void> _refreshAll() async {
    await Future.wait([_load(), _loadGamification()]);
  }

  Future<void> _loadGamification() async {
    if (!SupabaseConfig.isConfigured) {
      if (mounted) setState(() => _gamificationLoading = false);
      return;
    }
    setState(() {
      _gamificationLoading = true;
      _gamificationError = null;
    });
    final result = await SupabaseStudentGamificationRepository(
      SupabaseConfig.client,
    ).load();
    if (!mounted) return;
    result.when(
      ok: (data) => setState(() {
        _gamification = data;
        _gamificationLoading = false;
      }),
      err: (error) => setState(() {
        _gamificationError = error.message;
        _gamificationLoading = false;
      }),
    );
  }

  Future<void> _joinRoom() => _joinPin(_pin.text);

  Future<void> _joinPin(String pin) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin.trim())) {
      _showError('Mã phòng gồm 6 chữ số.');
      return;
    }
    setState(() {
      _joining = true;
      _error = null;
    });
    try {
      final result = await widget.learningRepository.joinRoom(pin.trim());
      if (!mounted) return;
      if (result case Err<JoinedRoom>(:final error)) {
        _showError(error.message);
        return;
      }
      final room = (result as Ok<JoinedRoom>).value;
      final examQuestions = room.questions;
      if (examQuestions.isEmpty) {
        _showError('Máy chủ chưa trả về nội dung câu hỏi của bài thi.');
        return;
      }
      setState(() => _joining = false);
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExamScreen(
            roomId: room.roomId,
            examId: room.examId,
            studentId: widget.profile.id,
            studentName: widget.profile.displayName,
            initialQuestionCount: examQuestions.length,
            initialDurationMinutes: room.durationMinutes,
            questionOverride: examQuestions,
          ),
        ),
      );
      if (mounted) _load();
    } finally {
      if (mounted && _joining) setState(() => _joining = false);
    }
  }

  Future<void> _scanRoomQr() async {
    var handled = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(context).height * .75,
        child: MobileScanner(
          onDetect: (capture) {
            if (handled) return;
            final value = capture.barcodes.firstOrNull?.rawValue;
            final uri = value == null ? null : Uri.tryParse(value);
            final pin =
                uri != null &&
                    uri.scheme == 'bilingual-quiz' &&
                    uri.host == 'room' &&
                    uri.pathSegments.length == 1
                ? uri.pathSegments.first
                : null;
            if (pin == null || !RegExp(r'^\d{6}$').hasMatch(pin)) return;
            handled = true;
            Navigator.pop(sheetContext);
            _pin.text = pin;
            _joinPin(pin);
          },
        ),
      ),
    );
  }

  void _showError(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang học sinh'),
        actions: [
          IconButton(
            tooltip: 'Gia sư AI',
            icon: const Icon(Icons.smart_toy_outlined),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const TutorScreen())),
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: widget.repository.signOut,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _errorView()
          : RefreshIndicator(
              onRefresh: _refreshAll,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Text(
                    'Xin chào, ${widget.profile.displayName}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _gamificationSection(),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PracticeSetupScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.menu_book_rounded),
                    label: const Text('Luyện tập'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ExamScreen()),
                    ),
                    icon: const Icon(Icons.timer_rounded),
                    label: const Text('Thi thử'),
                  ),
                  // Nút "Làm lại câu sai" — chỉ hiện khi có ít nhất 1 câu sai.
                  //
                  // Cố ý KHÔNG hiển thị spinner ở vị trí này: một
                  // CircularProgressIndicator không xác định sẽ chạy vô hạn
                  // và làm `pumpAndSettle` trong test bị timeout. Trong lúc
                  // đang tải, nút chỉ đơn giản chưa xuất hiện.
                  if (_wrongQuestionCount > 0) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _openWrongRetry,
                      icon: const Icon(Icons.replay_rounded),
                      label: Text('Làm lại câu sai ($_wrongQuestionCount)'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(
                          color: AppColors.accentBorder,
                          width: 1.2,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const SectionHeading('Tham gia phòng thi'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _pin,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            labelText: 'Mã PIN 6 số',
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _joining ? null : _joinRoom,
                        child: _joining
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Vào phòng'),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: _joining ? null : _scanRoomQr,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    label: const Text('Quét mã QR phòng thi'),
                  ),
                  const SizedBox(height: 18),
                  const SectionHeading('Thống kê theo phần kiến thức'),
                  if (_sections.isEmpty)
                    const _EmptyStudentData(
                      'Chưa có lượt làm bài được lưu trên tài khoản này.',
                    )
                  else
                    for (final section in _sections)
                      Card(
                        child: ListTile(
                          title: Text(section.title),
                          subtitle: Text(
                            '${section.correct}/${section.total} câu đúng',
                          ),
                          // Cố định bề rộng + canh giữa để phần trăm
                          // không bị lệch khi độ dài chuỗi khác nhau.
                          trailing: SizedBox(
                            width: 70,
                            child: Text(
                              '${(section.accuracy * 100).round()}%',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      ),
                  const SizedBox(height: 14),
                  const SectionHeading('Lịch sử thi thử'),
                  if (_attempts.isEmpty)
                    const _EmptyStudentData('Chưa có kết quả.')
                  else
                    for (final attempt in _attempts)
                      Card(
                        child: ListTile(
                          title: Text(attempt.title),
                          subtitle: Text(
                            '${attempt.mode} · ${attempt.correct}/${attempt.total} câu · '
                            '${attempt.durationSeconds}s\n'
                            '${VietnamDateTime.formatIso(attempt.submittedAt)}',
                          ),
                          isThreeLine: true,
                          // ScoreBadge cố định bề rộng + canh giữa nên điểm
                          // luôn thẳng hàng dù chuỗi dài ngắn khác nhau
                          // (8, 9.5, 10, 8/10, 10/10).
                          trailing: ScoreBadge(
                            score: attempt.score,
                            maxScore: 10,
                            showMax: true,
                          ),
                        ),
                      ),
                ],
              ),
            ),
    );
  }

  Widget _gamificationSection() {
    if (!SupabaseConfig.isConfigured) return const SizedBox.shrink();
    if (_gamificationLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_gamificationError != null) {
      return Card(
        child: ListTile(
          title: const Text('Chưa tải được thành tích'),
          subtitle: Text(_gamificationError!),
          trailing: IconButton(
            tooltip: 'Thử lại',
            onPressed: _loadGamification,
            icon: const Icon(Icons.refresh),
          ),
        ),
      );
    }
    final data = _gamification;
    if (data == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 16,
              runSpacing: 12,
              children: [
                _gamificationMetric(
                  'Chuỗi hiện tại',
                  '${data.currentStreak} ngày',
                ),
                _gamificationMetric('Kỷ lục', '${data.bestStreak} ngày'),
                _gamificationMetric('Điểm', '${data.points}'),
              ],
            ),
          ),
        ),
        if (data.badges.isNotEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium_outlined),
              title: const Text('Huy hiệu chủ đề'),
              subtitle: Text(data.badges.join(' · ')),
            ),
          ),
        for (final leaderboard in data.leaderboards)
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.leaderboard_outlined),
              title: Text('Bảng xếp hạng · ${leaderboard.className}'),
              children: [
                if (leaderboard.students.isEmpty)
                  const ListTile(title: Text('Chưa có dữ liệu xếp hạng.'))
                else
                  for (
                    var index = 0;
                    index < leaderboard.students.length;
                    index++
                  )
                    ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 15,
                        child: Text('${index + 1}'),
                      ),
                      title: Text(leaderboard.students[index].displayName),
                      subtitle: Text(
                        '${leaderboard.students[index].currentStreak} ngày liên tiếp',
                      ),
                      trailing: Text(
                        '${leaderboard.students[index].points} điểm',
                      ),
                    ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _gamificationMetric(String label, String value) => SizedBox(
    width: 110,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.inkMuted)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ],
    ),
  );

  Widget _errorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: _load, child: const Text('Thử lại')),
        ],
      ),
    ),
  );
}

class _EmptyStudentData extends StatelessWidget {
  const _EmptyStudentData(this.message);
  final String message;

  @override
  Widget build(BuildContext context) =>
      EmptyHint(message, icon: Icons.inbox_rounded);
}
