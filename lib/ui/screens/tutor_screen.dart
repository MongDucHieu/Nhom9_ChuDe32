import 'dart:typed_data';

import 'package:bilingual_quiz_app/logic/providers/tutor_provider.dart';
import 'package:bilingual_quiz_app/ui/widgets/tutor_message_bubble.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';

class TutorScreen extends StatelessWidget {
  const TutorScreen({
    super.key,
    this.activeExam = false,
    this.studyContext,
    this.initialQuestion,
    this.autoSendInitialQuestion = false,
  });

  final bool activeExam;
  final String? studyContext;
  final String? initialQuestion;
  final bool autoSendInitialQuestion;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TutorProvider(),
      child: _TutorView(
        activeExam: activeExam,
        studyContext: studyContext,
        initialQuestion: initialQuestion,
        autoSendInitialQuestion: autoSendInitialQuestion,
      ),
    );
  }
}

class _TutorView extends StatefulWidget {
  const _TutorView({
    required this.activeExam,
    this.studyContext,
    this.initialQuestion,
    required this.autoSendInitialQuestion,
  });

  final bool activeExam;
  final String? studyContext;
  final String? initialQuestion;
  final bool autoSendInitialQuestion;

  @override
  State<_TutorView> createState() => _TutorViewState();
}

class _TutorViewState extends State<_TutorView> {
  final _controller = TextEditingController();
  Uint8List? _previewBytes;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialQuestion ?? '';
    if (widget.autoSendInitialQuestion &&
        !widget.activeExam &&
        _controller.text.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _send();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (widget.activeExam) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Không thể gửi ảnh câu hỏi trong khi đang làm bài thi.',
          ),
        ),
      );
      return;
    }
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _previewBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Không truy cập được camera/thư viện ảnh. Hãy kiểm tra quyền và thử lại.',
          ),
        ),
      );
    }
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty && _previewBytes == null) return;
    final provider = context.read<TutorProvider>();
    if (_previewBytes != null) {
      provider.sendImage(
        bytes: _previewBytes!,
        question: text,
        allowDirectAnswer: !widget.activeExam,
        studyContext: widget.studyContext,
      );
    } else {
      provider.sendText(
        question: text,
        allowDirectAnswer: !widget.activeExam,
        studyContext: widget.studyContext,
      );
    }
    _controller.clear();
    setState(() => _previewBytes = null);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TutorProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Gia sư AI')),
      body: Column(
        children: [
          if (widget.activeExam)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: AppColors.warningSoft,
              child: const Text(
                'Đang thi: không gửi ảnh đề thi hoặc nhận đáp án trực tiếp. Chỉ hướng dẫn chung.',
                style: TextStyle(color: AppColors.warning),
              ),
            ),
          if (_previewBytes != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Image.memory(
                      _previewBytes!,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _previewBytes = null),
                    icon: const Icon(Icons.close),
                    label: const Text('Hủy ảnh'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (provider.messages.isEmpty)
                  const Text(
                    'Hỏi về Flutter/Dart. Khi offline, app chỉ trả lời theo nội dung FAQ/cache đã lưu.',
                    style: TextStyle(color: AppColors.inkMuted),
                  ),
                for (final message in provider.messages)
                  TutorMessageBubble(role: message.role, text: message.text),
                if (provider.isAnswering)
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Gia sư đang trả lời…'),
                      ],
                    ),
                  ),
                if (provider.error != null)
                  Text(
                    provider.error!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!widget.activeExam)
                    PopupMenuButton<ImageSource>(
                      tooltip: 'Chọn ảnh',
                      icon: const Icon(Icons.image_outlined),
                      onSelected: _pickImage,
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: ImageSource.camera,
                          child: Text('Chụp ảnh'),
                        ),
                        PopupMenuItem(
                          value: ImageSource.gallery,
                          child: Text('Chọn từ thư viện'),
                        ),
                      ],
                    ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Nhập câu hỏi',
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: provider.isAnswering ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                    tooltip: 'Gửi',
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
