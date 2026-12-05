import 'dart:convert';

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/repositories/teacher_question_bank_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class TeacherQuestionBankScreen extends StatefulWidget {
  const TeacherQuestionBankScreen({super.key, required this.repository});

  final TeacherQuestionBankRepository repository;

  @override
  State<TeacherQuestionBankScreen> createState() =>
      _TeacherQuestionBankScreenState();
}

class _TeacherQuestionBankScreenState extends State<TeacherQuestionBankScreen> {
  bool _loading = true;
  String? _error;
  List<Question> _questions = const [];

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
    final result = await widget.repository.getOwnedQuestions();
    if (!mounted) return;
    result.when(
      ok: (questions) => setState(() {
        _questions = questions;
        _loading = false;
      }),
      err: (error) => setState(() {
        _error = error.message;
        _loading = false;
      }),
    );
  }

  Future<void> _importCsv({Question? question}) async {
    final initialText = question == null
        ? ''
        : widget.repository.questionsToCsv([question]);
    final formKey = GlobalKey<FormState>();
    final csv = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(question == null ? 'Nhập câu hỏi từ CSV' : 'Sửa câu hỏi'),
        content: SizedBox(
          width: 720,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Dán CSV có tiêu đề id,block,level,level_vi,topic_vi,topic_en,'
                'vi_question,en_question,option_a,option_b,option_c,option_d,answer. '
                'Dùng remember/understand/apply; tối đa 100 dòng mỗi lần. '
                'Đặt đáp án đúng là A/B/C/D. Câu hỏi đã dùng trong bài thi không thể xóa.',
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Form(
                  key: formKey,
                  child: TextFormField(
                    initialValue: initialText,
                    autofocus: true,
                    minLines: 8,
                    maxLines: 14,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Dán nội dung CSV vào đây',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, widget.repository.csvTemplate),
            child: const Text('Chèn mẫu'),
          ),
          FilledButton(
            onPressed: () {
              final text = formKey.currentState?.fields.first.value as String?;
              Navigator.pop(dialogContext, text ?? '');
            },
            child: const Text('Nhập'),
          ),
        ],
      ),
    );
    if (csv == null || csv.trim().isEmpty || !mounted) return;

    final result = await widget.repository.importCsv(csv);
    if (!mounted) return;
    result.when(
      ok: (count) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Đã lưu $count câu hỏi.')));
        _load();
      },
      err: (error) => _showError(error.message),
    );
  }

  Future<void> _delete(Question question) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa câu hỏi?'),
        content: Text('Xóa "${question.viQuestion}" khỏi ngân hàng của bạn?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = await widget.repository.deleteQuestion(question.codeId);
    if (!mounted) return;
    result.when(ok: (_) => _load(), err: (error) => _showError(error.message));
  }

  Future<void> _exportCsv() async {
    final csv = widget.repository.questionsToCsv(_questions);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              Uint8List.fromList(utf8.encode(csv)),
              name: 'teacher-question-bank.csv',
              mimeType: 'text/csv',
            ),
          ],
          fileNameOverrides: const ['teacher-question-bank.csv'],
        ),
      );
    } on Exception catch (error) {
      if (mounted) _showError('Không thể xuất CSV: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Ngân hàng câu hỏi'),
      actions: [
        IconButton(
          tooltip: 'Xuất CSV',
          onPressed: _questions.isEmpty ? null : _exportCsv,
          icon: const Icon(Icons.download_outlined),
        ),
        IconButton(
          tooltip: 'Tải lại',
          onPressed: _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _loading ? null : _importCsv,
      icon: const Icon(Icons.upload_file_outlined),
      label: const Text('Nhập CSV'),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(_error!, textAlign: TextAlign.center),
                ),
                FilledButton(onPressed: _load, child: const Text('Thử lại')),
              ],
            ),
          )
        : _questions.isEmpty
        ? const Center(
            child: Text(
              'Bạn chưa có câu hỏi riêng. Dùng “Nhập CSV” để bắt đầu.',
            ),
          )
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final question = _questions[index];
                return Card(
                  child: ListTile(
                    title: Text(question.viQuestion),
                    subtitle: Text(
                      '${question.codeId} · ${question.topicVi} · '
                      'Khối ${question.block} · Đáp án ${question.answer}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit') _importCsv(question: question);
                        if (action == 'delete') _delete(question);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Sửa bằng CSV'),
                        ),
                        PopupMenuItem(value: 'delete', child: Text('Xóa')),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
  );
}
