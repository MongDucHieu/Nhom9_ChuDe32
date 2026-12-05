import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/core/vietnam_datetime.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/logic/providers/exam_room_provider.dart';
import 'package:bilingual_quiz_app/ui/screens/exam_room_stats_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/exam_screen.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:bilingual_quiz_app/ui/theme/vietnam_date_format.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ExamRoomScreen extends StatefulWidget {
  const ExamRoomScreen({super.key});

  @override
  State<ExamRoomScreen> createState() => _ExamRoomScreenState();
}

class _ExamRoomScreenState extends State<ExamRoomScreen> {
  final _provider = ExamRoomProvider();
  final _titleController = TextEditingController();
  final _pinController = TextEditingController();
  String _role = 'student';
  DateTime _startAt = DateTime.now();
  DateTime _endAt = DateTime.now().add(const Duration(hours: 1));
  int _questionCount = 20;
  int _durationMinutes = 15;
  bool _allowImageTutor = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final role = await const LocalStore().loadRole();
    if (!mounted) return;
    setState(() => _role = role.valueOrNull ?? 'student');
    await _provider.load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _pinController.dispose();
    _provider.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      // Định dạng ngày/tháng/năm kiểu Việt Nam (dd/MM/yyyy).
      locale: const Locale('vi', 'VN'),
      calendarDelegate: const VietnamCalendarDelegate(),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _create() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Nhập tên phòng thi')));
      return;
    }
    final result = await _provider.createRoom(
      title: _titleController.text.trim(),
      teacherId: 'teacher-local',
      startAt: _startAt,
      endAt: _endAt,
      questionCount: _questionCount,
      durationMinutes: _durationMinutes,
      allowImageTutor: _allowImageTutor,
    );
    if (!mounted) return;
    result.when(
      ok: (room) => showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Phòng thi đã tạo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mã PIN: ${room.pin}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 180,
                height: 180,
                child: QrImageView(
                  data: 'bilingual-quiz://room/${room.pin}',
                  size: 180,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        ),
      ),
      err: (error) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message))),
    );
  }

  Future<void> _join() async {
    final result = await _provider.joinByPin(
      pin: _pinController.text,
      studentId: 'student-local',
    );
    if (!mounted) return;
    result.when(
      ok: (room) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExamScreen(
            roomId: room.id,
            studentId: 'student-local',
            studentName: 'Sinh viên',
          ),
        ),
      ),
      err: (error) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message))),
    );
  }

  Future<void> _scan() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SizedBox(
        height: MediaQuery.sizeOf(context).height * .75,
        child: MobileScanner(
          onDetect: (capture) {
            final code = capture.barcodes.firstOrNull?.rawValue;
            final pin = code?.split('/').lastOrNull;
            if (pin != null) {
              Navigator.pop(context);
              _pinController.text = pin;
              _join();
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Phòng thi')),
          body: _provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : _provider.error != null
              ? Center(child: Text(_provider.error!))
              : ListView(
                  padding: const EdgeInsets.all(18),
                  children: _role == 'teacher'
                      ? _teacherContent()
                      : _studentContent(),
                ),
        );
      },
    );
  }

  List<Widget> _studentContent() => [
    const Text(
      'Tham gia phòng thi',
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _pinController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Mã PIN',
        prefixIcon: Icon(Icons.pin_outlined),
      ),
    ),
    const SizedBox(height: 10),
    FilledButton.icon(
      onPressed: _join,
      icon: const Icon(Icons.login_rounded),
      label: const Text('Tham gia'),
    ),
    OutlinedButton.icon(
      onPressed: _scan,
      icon: const Icon(Icons.qr_code_scanner_rounded),
      label: const Text('Quét mã QR'),
    ),
  ];

  List<Widget> _teacherContent() => [
    const Text(
      'Tạo phòng thi',
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _titleController,
      decoration: const InputDecoration(labelText: 'Tên phòng/bài thi'),
    ),
    const SizedBox(height: 10),
    DropdownButtonFormField<int>(
      initialValue: _questionCount,
      items: const [10, 20, 30, 50]
          .map(
            (value) =>
                DropdownMenuItem(value: value, child: Text('$value câu')),
          )
          .toList(),
      onChanged: (value) => setState(() => _questionCount = value ?? 20),
      decoration: const InputDecoration(labelText: 'Số câu'),
    ),
    const SizedBox(height: 10),
    DropdownButtonFormField<int>(
      initialValue: _durationMinutes,
      items: const [10, 15, 30, 45, 60]
          .map(
            (value) =>
                DropdownMenuItem(value: value, child: Text('$value phút')),
          )
          .toList(),
      onChanged: (value) => setState(() => _durationMinutes = value ?? 15),
      decoration: const InputDecoration(labelText: 'Thời gian làm bài'),
    ),
    SwitchListTile(
      value: _allowImageTutor,
      onChanged: (value) => setState(() => _allowImageTutor = value),
      title: const Text('Cho phép hỏi gia sư bằng ảnh'),
    ),
    ListTile(
      title: const Text('Bắt đầu'),
      subtitle: Text(VietnamDateTime.formatDateTime(_startAt)),
      trailing: const Icon(Icons.calendar_month),
      onTap: () async {
        final value = await _pickDateTime(_startAt);
        if (value != null) setState(() => _startAt = value);
      },
    ),
    ListTile(
      title: const Text('Kết thúc'),
      subtitle: Text(VietnamDateTime.formatDateTime(_endAt)),
      trailing: const Icon(Icons.calendar_month),
      onTap: () async {
        final value = await _pickDateTime(_endAt);
        if (value != null) setState(() => _endAt = value);
      },
    ),
    // Nhãn định dạng để người dùng biết ngày hiển thị theo DD/MM/YYYY.
    Padding(
      padding: const EdgeInsets.only(top: 4),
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
            style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
          ),
        ],
      ),
    ),
    FilledButton.icon(
      onPressed: _create,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Tạo phòng'),
    ),
    const SizedBox(height: 20),
    const Text(
      'Danh sách phòng',
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 8),
    if (_provider.rooms.isEmpty)
      const Text('Chưa có phòng thi.')
    else
      for (final room in _provider.rooms.where(
        (e) => e.teacherId == 'teacher-local',
      ))
        Card(
          child: ListTile(
            title: Text(room.title),
            subtitle: Text(
              'PIN ${room.pin} · ${room.statusAt(DateTime.now()).name} · ${room.participantIds.length} người',
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'close') await _provider.closeRoom(room.id);
                if (value == 'stats' && mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ExamRoomStatsScreen(room: room),
                    ),
                  );
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'stats', child: Text('Thống kê')),
                PopupMenuItem(value: 'close', child: Text('Đóng phòng')),
              ],
            ),
          ),
        ),
  ];
}
