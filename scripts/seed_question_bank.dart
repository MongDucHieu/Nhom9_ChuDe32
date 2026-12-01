import 'dart:convert';
import 'dart:io';

import 'package:bilingual_quiz_app/data/models/question.dart';

Future<void> main() async {
  final url = Platform.environment['SUPABASE_URL'];
  final serviceRoleKey = Platform.environment['SUPABASE_SERVICE_ROLE_KEY'];
  if (url == null ||
      url.isEmpty ||
      serviceRoleKey == null ||
      serviceRoleKey.isEmpty) {
    stderr.writeln(
      'Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in the process environment.',
    );
    exitCode = 64;
    return;
  }

  final source = File('assets/data/flutter_300_questions.json');
  if (!await source.exists()) {
    stderr.writeln('Question bank asset was not found.');
    exitCode = 66;
    return;
  }
  final decoded = jsonDecode(await source.readAsString());
  final rawQuestions = decoded is Map<String, dynamic>
      ? decoded['questions']
      : decoded;
  if (rawQuestions is! List) {
    stderr.writeln('Question bank JSON does not contain a questions list.');
    exitCode = 65;
    return;
  }

  final questions = rawQuestions
      .whereType<Map<String, dynamic>>()
      .map(Question.fromJson)
      .toList();
  if (questions.isEmpty ||
      questions.any(
        (question) =>
            question.codeId.isEmpty ||
            question.answer.isEmpty ||
            question.block <= 0,
      )) {
    stderr.writeln('Question bank is empty or contains an invalid question.');
    exitCode = 65;
    return;
  }
  final contentById = <String, Map<String, dynamic>>{};
  for (final rawQuestion in rawQuestions.whereType<Map<String, dynamic>>()) {
    final content = Map<String, dynamic>.from(rawQuestion)
      ..remove('answer')
      ..remove('answer_text_vi')
      ..remove('explanation_vi')
      ..remove('explanation_en');
    contentById[rawQuestion['code_id'].toString()] = content;
  }

  final client = HttpClient();
  try {
    final sections = <String, Map<String, dynamic>>{};
    for (final question in questions) {
      final code = 'block-${question.block}';
      sections[code] = {
        'code': code,
        'title_vi': 'Khối ${question.block}',
        'title_en': 'Block ${question.block}',
      };
    }
    final savedSections = await _upsert(
      client,
      url,
      serviceRoleKey,
      'knowledge_sections',
      'code',
      sections.values.toList(),
    );
    final sectionIds = {
      for (final section in savedSections)
        section['code'].toString(): section['id'].toString(),
    };

    for (var start = 0; start < questions.length; start += 100) {
      final batch = questions.skip(start).take(100).toList();
      await _upsert(
        client,
        url,
        serviceRoleKey,
        'questions',
        'id',
        batch.map((question) {
          return {
            'id': question.codeId,
            'content': contentById[question.codeId],
            'section_id': sectionIds['block-${question.block}'],
          };
        }).toList(),
      );
      await _upsert(
        client,
        url,
        serviceRoleKey,
        'question_answers',
        'question_id',
        batch
            .map(
              (question) => {
                'question_id': question.codeId,
                'correct_choice': question.answer.toUpperCase(),
              },
            )
            .toList(),
      );
    }

    stdout.writeln('Seeded ${questions.length} questions in batches.');
  } on Exception catch (error) {
    stderr.writeln('Question bank import failed: $error');
    exitCode = 1;
  } finally {
    client.close(force: true);
  }
}

Future<List<Map<String, dynamic>>> _upsert(
  HttpClient client,
  String baseUrl,
  String serviceRoleKey,
  String table,
  String conflictColumn,
  List<Map<String, dynamic>> rows,
) async {
  final endpoint = Uri.parse(baseUrl)
      .resolve('/rest/v1/$table')
      .replace(queryParameters: {'on_conflict': conflictColumn});
  final request = await client.postUrl(endpoint);
  request.headers
    ..set('apikey', serviceRoleKey)
    ..set(HttpHeaders.authorizationHeader, 'Bearer $serviceRoleKey')
    ..contentType = ContentType.json
    ..set(HttpHeaders.acceptHeader, 'application/json')
    ..set('Prefer', 'resolution=merge-duplicates,return=representation');
  request.write(jsonEncode(rows));
  final response = await request.close();
  final body = await utf8.decoder.bind(response).join();
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw HttpException('PostgREST ${response.statusCode}: $body');
  }
  if (body.isEmpty) return const [];
  final decoded = jsonDecode(body);
  if (decoded is! List) {
    throw const FormatException('PostgREST returned an unexpected response.');
  }
  return decoded.cast<Map<String, dynamic>>();
}
