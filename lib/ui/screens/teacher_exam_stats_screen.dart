import 'dart:convert';
import 'dart:typed_data';

import 'package:bilingual_quiz_app/core/csv_document.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/core/vietnam_datetime.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/live_exam_monitoring_repository.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:bilingual_quiz_app/ui/widgets/shared_dashboard_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TeacherExamStatsScreen extends StatefulWidget {
  const TeacherExamStatsScreen({
    super.key,
    required this.room,
    required this.repository,
    this.liveMonitoring,
  });

  final RoomSummary room;
  final LearningRepository repository;
  final SupabaseLiveExamMonitoringRepository? liveMonitoring;

  @override
  State<TeacherExamStatsScreen> createState() => _TeacherExamStatsScreenState();
}

class _TeacherExamStatsScreenState extends State<TeacherExamStatsScreen> {
  bool _loading = true;
  String? _error;
  List<AttemptDetail> _attempts = const [];
  List<LiveExamEvent> _liveEvents = const [];
  List<LiveExamParticipant> _liveParticipants = const [];
  String? _liveError;
  RealtimeChannel? _liveChannel;

  @override
  void initState() {
    super.initState();
    _load();
    final monitor = widget.liveMonitoring;
    if (monitor != null) {
      _loadLiveEvents();
      _loadLiveParticipants();
      _liveChannel = monitor.watchRoom(widget.room.id, _refreshLiveData);
    }
  }

  @override
  void dispose() {
    final channel = _liveChannel;
    final monitor = widget.liveMonitoring;
    if (channel != null && monitor != null) {
      monitor.stopWatching(channel);
    }
    super.dispose();
  }

  void _refreshLiveData() {
    _loadLiveEvents();
    _loadLiveParticipants();
  }

  Future<void> _loadLiveEvents() async {
    final monitor = widget.liveMonitoring;
    if (monitor == null) return;
    final result = await monitor.getEvents(widget.room.id);
    if (!mounted) return;
    result.when(
      ok: (events) => setState(() {
        _liveEvents = events;
        _liveError = null;
      }),
      err: (error) => setState(() => _liveError = error.message),
    );
  }

  Future<void> _loadLiveParticipants() async {
    final monitor = widget.liveMonitoring;
    if (monitor == null) return;
    final result = await monitor.getParticipants(widget.room.id);
    if (!mounted) return;
    result.when(
      ok: (participants) => setState(() {
        _liveParticipants = participants;
        _liveError = null;
      }),
      err: (error) => setState(() => _liveError = error.message),
    );
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await widget.repository.getTeacherExamAttempts(
      widget.room.examId,
    );
    if (!mounted) return;
    result.when(
      ok: (attempts) => setState(() {
        _attempts = attempts;
        _loading = false;
      }),
      err: (error) => setState(() {
        _error = error.message;
        _loading = false;
      }),
    );
  }

  Future<void> _exportCsv() async {
    final rows = <List<String>>[
      [
        'student',
        'score',
        'correct',
        'total',
        'duration_seconds',
        'submitted_at',
        'exit_event_count',
        'exit_events',
      ],
      for (final attempt in _attempts)
        [
          attempt.summary.studentName ?? '',
          attempt.summary.score.toStringAsFixed(2),
          '${attempt.summary.correct}',
          '${attempt.summary.total}',
          '${attempt.summary.durationSeconds}',
          // Ngày giờ hiển thị theo chuẩn dd/MM/yyyy HH:mm giống giao diện.
          VietnamDateTime.formatIso(attempt.summary.submittedAt),
          '${attempt.exitEvents.length}',
          attempt.exitEvents
              .map(
                (event) =>
                    '${event.type} @ ${VietnamDateTime.formatIso(event.occurredAtIso)}',
              )
              .join('; '),
        ],
    ];
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              Uint8List.fromList(utf8.encode(encodeCsvDocument(rows))),
              name: 'exam-${widget.room.examId}-results.csv',
              mimeType: 'text/csv',
            ),
          ],
        ),
      );
    } on Exception catch (error) {
      if (mounted) _showShareError(error.toString());
    }
  }

  void _showShareError(String error) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Không thể xuất CSV: $error')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Thống kê: ${widget.room.title}'),
      actions: [
        IconButton(
          tooltip: 'Xuất kết quả CSV',
          onPressed: _loading || _attempts.isEmpty ? null : _exportCsv,
          icon: const Icon(Icons.download_outlined),
        ),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(_error!, textAlign: TextAlign.center),
                ),
                FilledButton(onPressed: _load, child: const Text('Thử lại')),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _metrics(),
                if (widget.liveMonitoring != null) ...[
                  const SizedBox(height: 18),
                  _liveMonitoringSection(),
                ],
                const SizedBox(height: 18),
                const Text(
                  'Phân bố điểm',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ..._scoreDistribution(),
                const SizedBox(height: 20),
                const Text(
                  'Người tham gia',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                ..._participantRows(),
                const SizedBox(height: 16),
                const Text(
                  'Kết quả từng học sinh',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                if (_attempts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('Chưa có học sinh nộp bài.'),
                  )
                else
                  for (final attempt in _attempts)
                    Card(
                      child: ListTile(
                        title: Text(
                          attempt.summary.studentName?.trim().isNotEmpty == true
                              ? attempt.summary.studentName!
                              : 'Học sinh',
                        ),
                        subtitle: Text(
                          '${attempt.summary.correct}/${attempt.summary.total} đúng · '
                          '${attempt.summary.durationSeconds}s · '
                          '${attempt.exitEvents.length} sự kiện rời màn hình\n'
                          'Nộp lúc: ${VietnamDateTime.formatIso(attempt.summary.submittedAt)}',
                        ),
                        isThreeLine: true,
                        trailing: ScoreBadge(
                          score: attempt.summary.score,
                          maxScore: 10,
                          showMax: true,
                        ),
                        onTap: () => _showDetails(attempt),
                      ),
                    ),
              ],
            ),
          ),
  );

  List<Widget> _participantRows() {
    if (widget.liveMonitoring != null) {
      if (_liveParticipants.isEmpty) {
        return [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Chưa có học sinh tham gia.'),
          ),
        ];
      }
      return [
        for (final participant in _liveParticipants)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              participant.status == 'Đã khóa'
                  ? Icons.lock_outline
                  : Icons.person_outline,
              color: participant.status == 'Đã khóa' ? Colors.red : null,
            ),
            title: Text(participant.displayName),
            subtitle: Text(
              '${participant.status} · ${participant.violationCount} sự kiện',
            ),
          ),
      ];
    }

    if (widget.room.participants.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Text('Chưa có học sinh tham gia.'),
        ),
      ];
    }
    return [
      for (final participant in widget.room.participants)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.person_outline),
          title: Text(participant.displayName),
        ),
    ];
  }

  Widget _metrics() {
    final scores = _attempts.map((attempt) => attempt.summary.score).toList();
    final average = scores.isEmpty
        ? 0.0
        : scores.reduce((a, b) => a + b) / scores.length;
    final highest = scores.isEmpty
        ? 0.0
        : scores.reduce((a, b) => a > b ? a : b);
    final lowest = scores.isEmpty
        ? 0.0
        : scores.reduce((a, b) => a < b ? a : b);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _metric('Tham gia', '${widget.room.participantCount}'),
        _metric('Đã nộp', '${_attempts.length}'),
        _metric('Điểm TB', average.toStringAsFixed(1)),
        _metric('Cao nhất', highest.toStringAsFixed(1)),
        _metric('Thấp nhất', lowest.toStringAsFixed(1)),
      ],
    );
  }

  Widget _metric(String label, String value) => SizedBox(
    width: 140,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppColors.inkMuted)),
            Text(
              value,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );

  List<Widget> _scoreDistribution() {
    final distribution = List<int>.filled(11, 0);
    for (final attempt in _attempts) {
      distribution[attempt.summary.score.clamp(0, 10).floor()]++;
    }
    return [
      for (var score = 0; score < distribution.length; score++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              SizedBox(width: 28, child: Text('$score')),
              Expanded(
                child: LinearProgressIndicator(
                  value: _attempts.isEmpty
                      ? 0
                      : distribution[score] / _attempts.length,
                  minHeight: 9,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(width: 24, child: Text('${distribution[score]}')),
            ],
          ),
        ),
    ];
  }

  Future<void> _showDetails(AttemptDetail attempt) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Chi tiết lượt làm bài'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Thời điểm nộp: '
                '${VietnamDateTime.formatIso(attempt.summary.submittedAt)}',
              ),
              Text('Thời lượng: ${attempt.summary.durationSeconds}s'),
              Text(
                'Điểm: ${attempt.summary.correct}/${attempt.summary.total} · '
                '${attempt.summary.score.toStringAsFixed(1)}',
              ),
              const SizedBox(height: 12),
              const Text(
                'Sự kiện ứng dụng được ghi nhận:',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              if (attempt.exitEvents.isEmpty)
                const Text('Không ghi nhận sự kiện.')
              else
                for (final event in attempt.exitEvents)
                  Text(
                    '${event.type} — '
                    '${VietnamDateTime.formatIso(event.occurredAtIso)}',
                  ),
            ],
          ),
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

  Widget _liveMonitoringSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Giám sát trực tiếp',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 6),
      const Text(
        'Chỉ gồm sự kiện ứng dụng mất focus/được hệ điều hành báo. '
        'Đây không phải bằng chứng chắc chắn về gian lận.',
      ),
      if (_liveError != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(_liveError!, style: const TextStyle(color: Colors.red)),
        )
      else if (_liveEvents.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text('Chưa ghi nhận sự kiện trực tiếp.'),
        )
      else
        for (final event in _liveEvents.take(20))
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              event.violationNumber >= 3
                  ? Icons.lock_outline
                  : Icons.visibility_outlined,
              color: event.violationNumber >= 3 ? Colors.red : null,
            ),
            title: Text(
              'Học sinh ${event.studentId.substring(0, 8)} · '
              '${event.type} · lần ${event.violationNumber}',
            ),
            subtitle: Text(VietnamDateTime.formatIso(event.occurredAt)),
          ),
    ],
  );
}
