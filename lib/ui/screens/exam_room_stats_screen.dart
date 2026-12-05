import 'package:bilingual_quiz_app/core/vietnam_datetime.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/exam_room.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/repositories/history_repository_impl.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

class ExamRoomStatsScreen extends StatefulWidget {
  const ExamRoomStatsScreen({super.key, required this.room});
  final ExamRoom room;

  @override
  State<ExamRoomStatsScreen> createState() => _ExamRoomStatsScreenState();
}

class _ExamRoomStatsScreenState extends State<ExamRoomStatsScreen> {
  bool _loading = true;
  String? _error;
  List<QuizResult> _results = [];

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
    final repo = const HistoryRepositoryImpl(LocalStore());
    final result = await repo.getHistory();
    if (!mounted) return;
    result.when(
      ok: (items) => setState(() {
        _results = items.where((e) => e.roomId == widget.room.id).toList();
        _loading = false;
      }),
      err: (error) => setState(() {
        _error = error.message;
        _loading = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Thống kê: ${widget.room.title}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _results.isEmpty
          ? const Center(child: Text('Chưa có sinh viên nộp bài'))
          : ListView(
              padding: const EdgeInsets.all(18),
              children: _buildStats(),
            ),
    );
  }

  List<Widget> _buildStats() {
    final scores = _results.map((e) => e.score10).toList();
    final average = scores.reduce((a, b) => a + b) / scores.length;
    final high = scores.reduce((a, b) => a > b ? a : b);
    final low = scores.reduce((a, b) => a < b ? a : b);
    final distribution = List<int>.generate(11, (_) => 0);
    for (final score in scores) {
      distribution[(score.clamp(0, 10)).floor()]++;
    }

    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _metric('Tham gia', '${widget.room.participantIds.length}'),
          _metric('Đã nộp', '${_results.length}'),
          _metric('Điểm TB', average.toStringAsFixed(1)),
          _metric('Cao nhất', high.toStringAsFixed(1)),
          _metric('Thấp nhất', low.toStringAsFixed(1)),
        ],
      ),
      const SizedBox(height: 16),
      const Text(
        'Phân bố điểm',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      for (var i = 0; i < distribution.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              SizedBox(width: 30, child: Text('$i')),
              Expanded(
                child: LinearProgressIndicator(
                  value: _results.isEmpty
                      ? 0
                      : distribution[i] / _results.length,
                  minHeight: 10,
                ),
              ),
              const SizedBox(width: 8),
              Text('${distribution[i]}'),
            ],
          ),
        ),
      const SizedBox(height: 16),
      const Text(
        'Kết quả từng sinh viên',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      for (final result in _results)
        Card(
          child: ListTile(
            title: Text(
              result.studentName?.isNotEmpty == true
                  ? result.studentName!
                  : 'Sinh viên ${result.studentId ?? ''}',
            ),
            subtitle: Text(
              '${result.correct}/${result.total} đúng · ${result.exitEvents.length} sự kiện rời màn hình',
            ),
            trailing: Text(result.score10.toStringAsFixed(1)),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Chi tiết lượt làm bài'),
                content: SizedBox(
                  width: double.maxFinite,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Thời gian nộp: '
                          '${VietnamDateTime.formatIso(result.dateIso)}',
                        ),
                        Text('Thời lượng: ${result.durationSeconds}s'),
                        const SizedBox(height: 12),
                        const Text(
                          'Sự kiện rời màn hình:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (result.exitEvents.isEmpty)
                          const Text('Không ghi nhận sự kiện.')
                        else
                          for (final event in result.exitEvents)
                            Text(
                              '• ${event.type} — '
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
            ),
          ),
        ),
    ];
  }

  Widget _metric(String label, String value) => Container(
    // Dùng chiều rộng co giãn thay vì cố định 145px để không tràn khi màn
    // hình hẹp (mobile) — Wrap sẽ tự xuống dòng.
    constraints: const BoxConstraints(minWidth: 118),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.hairline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    ),
  );
}
