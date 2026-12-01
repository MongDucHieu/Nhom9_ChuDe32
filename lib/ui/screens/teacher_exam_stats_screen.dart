import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:material_ui/material_ui.dart';

class TeacherExamStatsScreen extends StatefulWidget {
  const TeacherExamStatsScreen({
    super.key,
    required this.room,
    required this.repository,
  });

  final RoomSummary room;
  final LearningRepository repository;

  @override
  State<TeacherExamStatsScreen> createState() => _TeacherExamStatsScreenState();
}

class _TeacherExamStatsScreenState extends State<TeacherExamStatsScreen> {
  bool _loading = true;
  String? _error;
  List<AttemptDetail> _attempts = const [];

  @override
  void initState() {
    super.initState();
    _load();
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Thống kê: ${widget.room.title}')),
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
                if (widget.room.participants.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Chưa có học sinh tham gia.'),
                  )
                else
                  for (final participant in widget.room.participants)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.person_outline),
                      title: Text(participant.displayName),
                    ),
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
                          'Nộp lúc: ${attempt.summary.submittedAt}',
                        ),
                        isThreeLine: true,
                        trailing: Text(
                          attempt.summary.score.toStringAsFixed(1),
                        ),
                        onTap: () => _showDetails(attempt),
                      ),
                    ),
              ],
            ),
          ),
  );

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
            Text(label, style: const TextStyle(color: Color(0xFF64748B))),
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
              Text('Thời điểm nộp: ${attempt.summary.submittedAt}'),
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
                  Text('${event.type} — ${event.occurredAtIso}'),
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
}
