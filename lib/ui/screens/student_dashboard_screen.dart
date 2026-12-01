import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/question_local_datasource.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';
import 'package:bilingual_quiz_app/data/repositories/account_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/question_repository_impl.dart';
import 'package:bilingual_quiz_app/ui/screens/exam_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/practice_setup_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/tutor_screen.dart';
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
  final _questions = const QuestionRepositoryImpl(QuestionLocalDatasource());
  List<AttemptSummary> _attempts = const [];
  List<SectionProgress> _sections = const [];
  bool _loading = true;
  bool _joining = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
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
      final bankResult = await _questions.getAll();
      if (!mounted) return;
      if (bankResult case Err<List<Question>>(:final error)) {
        _showError(error.message);
        return;
      }
      final bank = (bankResult as Ok<List<Question>>).value;
      final byId = {for (final question in bank) question.codeId: question};
      final examQuestions = room.questionIds.map((id) => byId[id]).toList();
      if (examQuestions.any((question) => question == null)) {
        _showError(
          'Ngân hàng câu hỏi cục bộ không khớp với bài thi trên máy chủ. Hãy cập nhật nội dung câu hỏi.',
        );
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
            questionOverride: examQuestions.cast<Question>(),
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
              onRefresh: _load,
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
                  const SizedBox(height: 18),
                  const Text(
                    'Tham gia phòng thi',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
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
                  const Text(
                    'Thống kê theo phần kiến thức',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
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
                          trailing: SizedBox(
                            width: 70,
                            child: Text('${(section.accuracy * 100).round()}%'),
                          ),
                        ),
                      ),
                  const SizedBox(height: 14),
                  const Text(
                    'Lịch sử thi thử',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  if (_attempts.isEmpty)
                    const _EmptyStudentData('Chưa có kết quả.')
                  else
                    for (final attempt in _attempts)
                      Card(
                        child: ListTile(
                          title: Text(attempt.title),
                          subtitle: Text(
                            '${attempt.mode} · ${attempt.correct}/${attempt.total} câu · '
                            '${attempt.durationSeconds}s\n${attempt.submittedAt}',
                          ),
                          isThreeLine: true,
                          trailing: Text(attempt.score.toStringAsFixed(1)),
                        ),
                      ),
                ],
              ),
            ),
    );
  }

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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Text(message, style: const TextStyle(color: Color(0xFF64748B))),
  );
}
