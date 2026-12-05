import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/core/vietnam_datetime.dart';
import 'package:bilingual_quiz_app/data/datasources/supabase_config.dart';
import 'package:bilingual_quiz_app/data/datasources/question_local_datasource.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';
import 'package:bilingual_quiz_app/data/repositories/account_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/question_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/question_repository_impl.dart';
import 'package:bilingual_quiz_app/data/repositories/teacher_question_bank_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/live_exam_monitoring_repository.dart';
import 'package:bilingual_quiz_app/ui/screens/tutor_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/teacher_exam_stats_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/teacher_question_bank_screen.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:bilingual_quiz_app/ui/theme/vietnam_date_format.dart';
import 'package:bilingual_quiz_app/ui/widgets/shared_dashboard_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({
    super.key,
    required this.profile,
    required this.repository,
    required this.learningRepository,
  });

  final UserProfile profile;
  final AccountRepository repository;
  final LearningRepository learningRepository;

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  late final LearningRepository _learning;
  final QuestionRepository _questionRepository = const QuestionRepositoryImpl(
    QuestionLocalDatasource(),
  );
  List<LearningClass> _classes = const [];
  List<RoomSummary> _rooms = const [];
  List<AttemptSummary> _attempts = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _learning = widget.learningRepository;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final responses = await Future.wait([
      _learning.getTeacherClasses(),
      _learning.getTeacherRooms(),
      _learning.getTeacherAttempts(),
    ]);
    if (!mounted) return;
    final classes = responses[0] as Result<List<LearningClass>>;
    final rooms = responses[1] as Result<List<RoomSummary>>;
    final attempts = responses[2] as Result<List<AttemptSummary>>;
    final firstError = [
      classes.valueOrNull == null
          ? (classes as Err<List<LearningClass>>).error.message
          : null,
      rooms.valueOrNull == null
          ? (rooms as Err<List<RoomSummary>>).error.message
          : null,
      attempts.valueOrNull == null
          ? (attempts as Err<List<AttemptSummary>>).error.message
          : null,
    ].whereType<String>().firstOrNull;
    setState(() {
      _classes = classes.valueOrNull ?? const [];
      _rooms = rooms.valueOrNull ?? const [];
      _attempts = attempts.valueOrNull ?? const [];
      _error = firstError;
      _loading = false;
    });
  }

  Future<void> _createClass() async {
    final name = await _textDialog(title: 'Tạo lớp', label: 'Tên lớp');
    if (name == null || name.trim().isEmpty) return;
    final result = await _learning.createClass(name);
    if (!mounted) return;
    result.when(ok: (_) => _load(), err: (error) => _showError(error.message));
  }

  Future<void> _addStudent(LearningClass classroom) async {
    final email = await _textDialog(
      title: 'Thêm học sinh vào ${classroom.name}',
      label: 'Email tài khoản học sinh',
    );
    if (email == null || email.trim().isEmpty) return;
    final result = await _learning.addStudent(classroom.id, email);
    if (!mounted) return;
    result.when(
      ok: (_) {
        _showMessage('Đã thêm học sinh.');
        _load();
      },
      err: (error) => _showError(error.message),
    );
  }

  Future<void> _showStudents(LearningClass classroom) async {
    final result = await _learning.getClassStudents(classroom.id);
    if (!mounted) return;
    result.when(
      ok: (students) => showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Học sinh · ${classroom.name}'),
          content: SizedBox(
            width: 420,
            child: students.isEmpty
                ? const Text('Lớp chưa có học sinh.')
                : ListView(
                    shrinkWrap: true,
                    children: [
                      for (final student in students)
                        ListTile(
                          title: Text(student.displayName),
                          subtitle: Text(student.id),
                          trailing: IconButton(
                            tooltip: 'Xóa khỏi lớp',
                            icon: const Icon(Icons.person_remove_outlined),
                            onPressed: () async {
                              final removed = await _learning.removeStudent(
                                classroom.id,
                                student.id,
                              );
                              if (!mounted || !dialogContext.mounted) return;
                              removed.when(
                                ok: (_) {
                                  Navigator.pop(dialogContext);
                                  _load();
                                },
                                err: (error) => _showError(error.message),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Đóng'),
            ),
          ],
        ),
      ),
      err: (error) => _showError(error.message),
    );
  }

  Future<void> _createRoom(LearningClass classroom) async {
    final config = await showDialog<_RoomDraft>(
      context: context,
      builder: (_) => const _RoomDraftDialog(),
    );
    if (config == null) return;
    final questionsResult = await _questionRepository.getAll();
    if (!mounted) return;
    if (questionsResult case Err<List<Question>>(:final error)) {
      _showError(error.message);
      return;
    }
    var questions = (questionsResult as Ok<List<Question>>).value;
    if (SupabaseConfig.isConfigured) {
      final owned = await SupabaseTeacherQuestionBankRepository(
        SupabaseConfig.client,
      ).getOwnedQuestions();
      if (!mounted) return;
      if (owned case Err<List<Question>>(:final error)) {
        _showError(error.message);
        return;
      }
      questions = {
        for (final question in questions) question.codeId: question,
        for (final question in (owned as Ok<List<Question>>).value)
          question.codeId: question,
      }.values.toList();
    }
    final created = await _learning.createExamRoom(
      classId: classroom.id,
      title: config.title,
      startsAt: config.startsAt,
      endsAt: config.endsAt,
      durationMinutes: config.durationMinutes,
      questionCount: config.questionCount,
      questionBank: questions,
    );
    if (!mounted) return;
    created.when(
      ok: (room) async {
        await _load();
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Đã tạo phòng thi'),
            content: SelectableText(
              '${room.title}\nMã tham gia: ${room.pin}\n'
              'Thời gian: ${VietnamDateTime.formatIsoOr(room.startsAt)} – '
              '${VietnamDateTime.formatIsoOr(room.endsAt)}',
            ),
            contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            icon: SizedBox(
              width: 180,
              height: 180,
              child: QrImageView(
                data: 'bilingual-quiz://room/${room.pin}',
                size: 180,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đóng'),
              ),
            ],
          ),
        );
      },
      err: (error) => _showError(error.message),
    );
  }

  Future<String?> _textDialog({
    required String title,
    required String label,
  }) async {
    final formKey = GlobalKey<FormState>();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: TextFormField(
            autofocus: true,
            decoration: InputDecoration(labelText: label),
            validator: (text) {
              if (text == null || text.trim().isEmpty) return 'Nhập $label.';
              return null;
            },
            onFieldSubmitted: (_) {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(
                  dialogContext,
                  formKey.currentState!.fields.first.value as String,
                );
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(
                  dialogContext,
                  formKey.currentState!.fields.first.value as String,
                );
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    return value?.trim();
  }

  Future<void> _closeRoom(RoomSummary room) async {
    final result = await _learning.closeRoom(room.id);
    if (!mounted) return;
    result.when(ok: (_) => _load(), err: (error) => _showError(error.message));
  }

  void _showError(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang giáo viên'),
        actions: [
          if (SupabaseConfig.isConfigured)
            IconButton(
              tooltip: 'Ngân hàng câu hỏi',
              icon: const Icon(Icons.library_books_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TeacherQuestionBankScreen(
                    repository: SupabaseTeacherQuestionBankRepository(
                      SupabaseConfig.client,
                    ),
                  ),
                ),
              ),
            ),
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
                  const SizedBox(height: 18),
                  _sectionHeader('Lớp học', onAdd: _createClass),
                  if (_classes.isEmpty)
                    const EmptyHint(
                      'Bạn chưa tạo lớp học.',
                      icon: Icons.school_outlined,
                    )
                  else
                    for (final classroom in _classes)
                      Card(
                        child: ListTile(
                          title: Text(classroom.name),
                          subtitle: Text('${classroom.memberCount} học sinh'),
                          onTap: () => _showStudents(classroom),
                          trailing: PopupMenuButton<String>(
                            onSelected: (action) {
                              if (action == 'add') _addStudent(classroom);
                              if (action == 'room') _createRoom(classroom);
                              if (action == 'students') {
                                _showStudents(classroom);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'students',
                                child: Text('Danh sách học sinh'),
                              ),
                              PopupMenuItem(
                                value: 'add',
                                child: Text('Thêm học sinh bằng email'),
                              ),
                              PopupMenuItem(
                                value: 'room',
                                child: Text('Tạo bài thi/phòng'),
                              ),
                            ],
                          ),
                        ),
                      ),
                  const SizedBox(height: 18),
                  _sectionHeader('Phòng thi'),
                  if (_rooms.isEmpty)
                    const EmptyHint(
                      'Chưa có phòng thi được lưu trên hệ thống.',
                      icon: Icons.meeting_room_outlined,
                    )
                  else
                    for (final room in _rooms)
                      Card(
                        child: ListTile(
                          title: Text(room.title),
                          subtitle: Text(
                            'PIN ${room.pin} · ${room.closed ? 'Đã đóng' : 'Đang mở'}\n'
                            '${VietnamDateTime.formatIsoOr(room.startsAt)} – '
                            '${VietnamDateTime.formatIsoOr(room.endsAt)}',
                          ),
                          isThreeLine: true,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TeacherExamStatsScreen(
                                room: room,
                                repository: _learning,
                                liveMonitoring: SupabaseConfig.isConfigured
                                    ? SupabaseLiveExamMonitoringRepository(
                                        SupabaseConfig.client,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Hiển thị mã QR',
                                icon: const Icon(Icons.qr_code_2_rounded),
                                onPressed: () => showDialog<void>(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: Text(room.title),
                                    content: SizedBox(
                                      width: 220,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          QrImageView(
                                            data:
                                                'bilingual-quiz://room/${room.pin}',
                                            size: 190,
                                          ),
                                          const SizedBox(height: 8),
                                          SelectableText('PIN ${room.pin}'),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (room.closed)
                                const Icon(Icons.lock_outline)
                              else
                                IconButton(
                                  tooltip: 'Đóng phòng',
                                  icon: const Icon(Icons.lock_open_outlined),
                                  onPressed: () => _closeRoom(room),
                                ),
                            ],
                          ),
                        ),
                      ),
                  const SizedBox(height: 18),
                  SectionHeading(
                    'Kết quả học sinh',
                    subtitle: 'Danh sách lượt làm bài của học sinh trong các lớp.',
                  ),
                  if (_attempts.isEmpty)
                    const EmptyHint(
                      'Chưa có bài làm trong các lớp bạn quản lý.',
                      icon: Icons.inbox_rounded,
                    )
                  else
                    for (final attempt in _attempts)
                      Card(
                        child: ListTile(
                          title: Text(
                            attempt.studentName?.isNotEmpty == true
                                ? attempt.studentName!
                                : 'Học sinh',
                          ),
                          subtitle: Text(
                            '${attempt.title} · ${attempt.correct}/${attempt.total} câu · '
                            '${attempt.durationSeconds}s\n'
                            '${VietnamDateTime.formatIsoOr(attempt.submittedAt)}',
                          ),
                          isThreeLine: true,
                          // Dùng chung ScoreBadge với Trang học sinh để phần
                          // điểm luôn thẳng hàng giống nhau ở hai trang.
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

  Widget _sectionHeader(String title, {VoidCallback? onAdd}) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      if (onAdd != null)
        IconButton(
          tooltip: 'Tạo lớp',
          onPressed: onAdd,
          icon: const Icon(Icons.add_circle_outline),
        ),
    ],
  );
}

class _RoomDraft {
  const _RoomDraft({
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.durationMinutes,
    required this.questionCount,
  });

  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final int durationMinutes;
  final int questionCount;
}

class _RoomDraftDialog extends StatefulWidget {
  const _RoomDraftDialog();

  @override
  State<_RoomDraftDialog> createState() => _RoomDraftDialogState();
}

class _RoomDraftDialogState extends State<_RoomDraftDialog> {
  final _title = TextEditingController();
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now().add(const Duration(hours: 1));
  int _duration = 15;
  int _count = 20;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime value) async {
    final date = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      // Định dạng ngày/tháng/năm kiểu Việt Nam (dd/MM/yyyy).
      locale: const Locale('vi', 'VN'),
      calendarDelegate: const VietnamCalendarDelegate(),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Tạo bài thi và phòng'),
    content: SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Tên bài thi'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Bắt đầu'),
              subtitle: Text(VietnamDateTime.formatDateTime(_start)),
              onTap: () async {
                final value = await _pick(_start);
                if (value != null) setState(() => _start = value);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Kết thúc'),
              subtitle: Text(VietnamDateTime.formatDateTime(_end)),
              onTap: () async {
                final value = await _pick(_end);
                if (value != null) setState(() => _end = value);
              },
            ),
            // Nhãn định dạng để người dùng biết ngày hiển thị theo DD/MM/YYYY.
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 14,
                    color: AppColors.inkMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    VietnamDateFormat.formatLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            DropdownButtonFormField<int>(
              initialValue: _count,
              decoration: const InputDecoration(labelText: 'Số câu'),
              items: const [10, 20, 30, 50]
                  .map(
                    (count) => DropdownMenuItem(
                      value: count,
                      child: Text('$count câu'),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _count = value ?? 20),
            ),
            DropdownButtonFormField<int>(
              initialValue: _duration,
              decoration: const InputDecoration(labelText: 'Thời lượng'),
              items: const [10, 15, 30, 45, 60]
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text('$value phút'),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _duration = value ?? 15),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(
        onPressed: () {
          if (_title.text.trim().isEmpty || !_end.isAfter(_start)) return;
          Navigator.pop(
            context,
            _RoomDraft(
              title: _title.text.trim(),
              startsAt: _start,
              endsAt: _end,
              durationMinutes: _duration,
              questionCount: _count,
            ),
          );
        },
        child: const Text('Tạo phòng'),
      ),
    ],
  );
}
