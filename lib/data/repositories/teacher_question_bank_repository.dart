import 'dart:convert';

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/csv_document.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class TeacherQuestionBankRepository {
  Future<Result<List<Question>>> getOwnedQuestions();
  Future<Result<int>> importCsv(String csv);
  Future<Result<void>> deleteQuestion(String id);
  String questionsToCsv(List<Question> questions);
  String get csvTemplate;
}

class SupabaseTeacherQuestionBankRepository
    implements TeacherQuestionBankRepository {
  const SupabaseTeacherQuestionBankRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Result<List<Question>>> getOwnedQuestions() async {
    try {
      final response = await _client.rpc('get_teacher_questions');
      if (response is! List) {
        throw const FormatException('Danh sách câu hỏi không hợp lệ.');
      }
      final questions = response.map((row) {
        if (row is! Map ||
            row['id'] == null ||
            row['content'] is! Map ||
            row['correct_choice'] == null) {
          throw const FormatException('Một câu hỏi thiếu dữ liệu bắt buộc.');
        }
        return Question.fromJson({
          ...Map<String, dynamic>.from(row['content'] as Map),
          'code_id': row['id'].toString(),
          'answer': row['correct_choice'].toString(),
        });
      }).toList();
      return Result.ok(questions);
    } on FormatException catch (error) {
      return Result.err(AppError(error.message, code: AppErrorCode.dataParse));
    } on PostgrestException catch (error) {
      return Result.err(
        AppError(
          'Không thể tải ngân hàng câu hỏi: ${error.message}',
          code: AppErrorCode.network,
        ),
      );
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể kết nối Supabase: $error',
          code: AppErrorCode.network,
        ),
      );
    }
  }

  @override
  Future<Result<int>> importCsv(String csv) async {
    final parsed = parseCsv(csv);
    if (parsed case Err<List<Map<String, dynamic>>>(:final error)) {
      return Result.err(error);
    }
    final rows = (parsed as Ok<List<Map<String, dynamic>>>).value;
    try {
      final saved = await _client.rpc(
        'upsert_teacher_questions',
        params: {'question_rows': rows},
      );
      if (saved is! List) {
        throw const FormatException(
          'Máy chủ trả về số câu đã lưu không hợp lệ.',
        );
      }
      return Result.ok(saved.length);
    } on PostgrestException catch (error) {
      return Result.err(
        AppError(
          'Không thể nhập câu hỏi: ${error.message}',
          code: AppErrorCode.network,
        ),
      );
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể nhập câu hỏi: $error',
          code: AppErrorCode.dataParse,
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteQuestion(String id) async {
    try {
      await _client.rpc('delete_teacher_question', params: {'question_id': id});
      return Result.ok(null);
    } on PostgrestException catch (error) {
      return Result.err(
        AppError(
          'Không thể xóa câu hỏi: ${error.message}',
          code: AppErrorCode.network,
        ),
      );
    } on Exception catch (error) {
      return Result.err(
        AppError('Không thể xóa câu hỏi: $error', code: AppErrorCode.network),
      );
    }
  }

  static Result<List<Map<String, dynamic>>> parseCsv(String source) {
    final records = <List<String>>[];
    final row = <String>[];
    final field = StringBuffer();
    var quoted = false;
    var endedQuote = false;
    final input = source.replaceFirst('\uFEFF', '');

    for (var index = 0; index < input.length; index++) {
      final char = input[index];
      if (quoted) {
        if (char == '"') {
          if (index + 1 < input.length && input[index + 1] == '"') {
            field.write('"');
            index++;
          } else {
            quoted = false;
            endedQuote = true;
          }
        } else {
          field.write(char);
        }
        continue;
      }
      if (endedQuote && char != ',' && char != '\r' && char != '\n') {
        return _csvError(
          'Ký tự không hợp lệ sau dấu ngoặc kép ở dòng ${records.length + 1}.',
        );
      }
      if (char == '"' && field.isEmpty && !endedQuote) {
        quoted = true;
      } else if (char == ',') {
        row.add(field.toString().trim());
        field.clear();
        endedQuote = false;
      } else if (char == '\r' || char == '\n') {
        if (char == '\r' &&
            index + 1 < input.length &&
            input[index + 1] == '\n') {
          index++;
        }
        row.add(field.toString().trim());
        field.clear();
        endedQuote = false;
        if (row.any((value) => value.isNotEmpty)) records.add(List.of(row));
        row.clear();
      } else {
        field.write(char);
      }
    }
    if (quoted) return _csvError('CSV kết thúc khi dấu ngoặc kép chưa đóng.');
    row.add(field.toString().trim());
    if (row.any((value) => value.isNotEmpty)) records.add(List.of(row));
    if (records.length < 2) {
      return _csvError('CSV cần có dòng tiêu đề và ít nhất một câu hỏi.');
    }

    const requiredHeaders = [
      'id',
      'block',
      'level',
      'level_vi',
      'topic_vi',
      'topic_en',
      'vi_question',
      'en_question',
      'option_a',
      'option_b',
      'option_c',
      'option_d',
      'answer',
    ];
    final headers = records.first.map((value) => value.toLowerCase()).toList();
    if (headers.toSet().length != headers.length ||
        !requiredHeaders.every(headers.contains)) {
      return _csvError(
        'Thiếu cột hoặc tiêu đề trùng. Cần: ${requiredHeaders.join(', ')}',
      );
    }
    final positions = {for (var i = 0; i < headers.length; i++) headers[i]: i};
    if (records.length - 1 > 100) {
      return _csvError('Mỗi lần chỉ nhập tối đa 100 câu hỏi.');
    }

    final parsed = <Map<String, dynamic>>[];
    for (var rowIndex = 1; rowIndex < records.length; rowIndex++) {
      final values = records[rowIndex];
      if (values.length != headers.length) {
        return _csvError('Số cột không đúng tại dòng ${rowIndex + 1}.');
      }
      String value(String header) => values[positions[header]!];
      final block = int.tryParse(value('block'));
      final answer = value('answer').toUpperCase();
      if (block == null || block < 1 || block > 20) {
        return _csvError('Khối phải từ 1 đến 20 tại dòng ${rowIndex + 1}.');
      }
      if (!const [
        'remember',
        'understand',
        'apply',
      ].contains(value('level').toLowerCase())) {
        return _csvError('Level không hợp lệ tại dòng ${rowIndex + 1}.');
      }
      if (!const ['A', 'B', 'C', 'D'].contains(answer)) {
        return _csvError('Đáp án phải là A/B/C/D tại dòng ${rowIndex + 1}.');
      }
      if (value('topic_vi').isEmpty || value('vi_question').isEmpty) {
        return _csvError('Thiếu chủ đề hoặc câu hỏi tại dòng ${rowIndex + 1}.');
      }
      final options = {
        for (final choice in ['A', 'B', 'C', 'D'])
          choice: value('option_${choice.toLowerCase()}'),
      };
      if (options.values.any((option) => option.isEmpty)) {
        return _csvError('Thiếu đáp án lựa chọn tại dòng ${rowIndex + 1}.');
      }
      parsed.add({
        'id': value('id'),
        'correct_choice': answer,
        'content': {
          'number': 0,
          'block': block,
          'level': value('level').toLowerCase(),
          'level_vi': value('level_vi'),
          'topic_vi': value('topic_vi'),
          'topic_en': value('topic_en'),
          'vi_question': value('vi_question'),
          'en_question': value('en_question'),
          'options': options,
        },
      });
    }
    return Result.ok(parsed);
  }

  static Result<List<Map<String, dynamic>>> _csvError(String message) =>
      Result.err(AppError(message, code: AppErrorCode.invalidArg));

  @override
  String questionsToCsv(List<Question> questions) {
    const headers = [
      'id',
      'block',
      'level',
      'level_vi',
      'topic_vi',
      'topic_en',
      'vi_question',
      'en_question',
      'option_a',
      'option_b',
      'option_c',
      'option_d',
      'answer',
    ];
    final rows = <List<String>>[
      headers,
      for (final question in questions)
        [
          question.codeId,
          question.block.toString(),
          question.level,
          question.levelVi,
          question.topicVi,
          question.topicEn,
          question.viQuestion,
          question.enQuestion,
          for (final choice in ['A', 'B', 'C', 'D'])
            question.options[choice] ?? '',
          question.answer,
        ],
    ];
    return encodeCsvDocument(rows);
  }

  @override
  String get csvTemplate => const LineSplitter()
      .convert(
        'id,block,level,level_vi,topic_vi,topic_en,vi_question,en_question,option_a,option_b,option_c,option_d,answer\n'
        ',1,remember,Nhớ,Flutter,Basics,"Flutter là gì?","What is Flutter?",SDK,Database,OS,Editor,A',
      )
      .join('\n');
}
