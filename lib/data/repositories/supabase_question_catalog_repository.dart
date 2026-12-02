import 'dart:convert';

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/datasources/question_local_datasource.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/question_page.dart';
import 'package:bilingual_quiz_app/logic/repositories/question_catalog_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseQuestionCatalogRepository implements QuestionCatalogRepository {
  const SupabaseQuestionCatalogRepository({
    required this._localDatasource,
    required this._localStore,
    this.client,
  });

  final SupabaseClient? client;
  final QuestionLocalDatasource _localDatasource;
  final LocalStore _localStore;

  @override
  Future<Result<QuestionPage>> getPage({
    int? block,
    String? level,
    String? topic,
    int offset = 0,
    int limit = 20,
  }) async {
    if (offset < 0 || limit < 1 || limit > 100) {
      return Result.err(
        const AppError(
          'Trang câu hỏi không hợp lệ.',
          code: AppErrorCode.invalidArg,
        ),
      );
    }

    final normalizedLevel = level?.trim().toLowerCase();
    final normalizedTopic = topic?.trim().toLowerCase();
    final cacheKey = jsonEncode({
      'block': block,
      'level': normalizedLevel,
      'topic': normalizedTopic,
      'offset': offset,
      'limit': limit,
    });

    if (client == null) {
      return _loadLocalPage(
        block: block,
        level: normalizedLevel,
        topic: normalizedTopic,
        offset: offset,
        limit: limit,
      );
    }

    try {
      var query = client!.from('questions').select('id,content');
      if (block != null) {
        query = query.eq('block_code', block.toString());
      }
      if (normalizedLevel != null && normalizedLevel.isNotEmpty) {
        query = query.eq('level_code', normalizedLevel);
      }
      if (normalizedTopic != null && normalizedTopic.isNotEmpty) {
        if (RegExp(r'[(),]').hasMatch(normalizedTopic)) {
          return Result.err(
            const AppError(
              'Chủ đề chứa ký tự không được hỗ trợ.',
              code: AppErrorCode.invalidArg,
            ),
          );
        }
        query = query.or(
          'topic_vi_search.eq.$normalizedTopic,'
          'topic_en_search.eq.$normalizedTopic',
        );
      }
      final rows = await query.order('id').range(offset, offset + limit);
      final hasMore = rows.length > limit;
      final pageRows = rows.take(limit).map((row) {
        final content = row['content'];
        if (content is! Map) {
          throw const FormatException(
            'Câu hỏi trên máy chủ có content không hợp lệ.',
          );
        }
        return <String, dynamic>{
          ...Map<String, dynamic>.from(content),
          'code_id': row['id'].toString(),
          'answer': '',
        };
      }).toList();
      final page = QuestionPage(
        items: pageRows.map(Question.fromJson).toList(),
        offset: offset,
        hasMore: hasMore,
      );
      final saved = await _savePage(cacheKey, page);
      if (saved case Err<void>(:final error)) return Result.err(error);
      return Result.ok(page);
    } on PostgrestException {
      return _offlinePage(
        cacheKey,
        block: block,
        level: normalizedLevel,
        topic: normalizedTopic,
        offset: offset,
        limit: limit,
      );
    } on FormatException catch (error) {
      return Result.err(AppError(error.message, code: AppErrorCode.dataParse));
    } on Exception {
      return _offlinePage(
        cacheKey,
        block: block,
        level: normalizedLevel,
        topic: normalizedTopic,
        offset: offset,
        limit: limit,
      );
    }
  }

  Future<Result<QuestionPage>> _offlinePage(
    String cacheKey, {
    required int? block,
    required String? level,
    required String? topic,
    required int offset,
    required int limit,
  }) async {
    final cached = await _localStore.loadQuestionPage(cacheKey);
    if (cached case Err<Map<String, dynamic>?>(:final error)) {
      return Result.err(error);
    }
    final cachedPage = cached.valueOrNull;
    if (cachedPage != null) {
      final rows = cachedPage['items'];
      if (rows is! List) {
        return Result.err(
          const AppError(
            'Trang câu hỏi lưu trong bộ nhớ đệm bị lỗi định dạng.',
            code: AppErrorCode.dataParse,
          ),
        );
      }
      try {
        return Result.ok(
          QuestionPage(
            items: rows
                .whereType<Map>()
                .map((row) => Question.fromJson(Map<String, dynamic>.from(row)))
                .toList(),
            offset: offset,
            hasMore: cachedPage['hasMore'] == true,
            isOffline: true,
          ),
        );
      } on Exception {
        return Result.err(
          const AppError(
            'Không thể giải mã trang câu hỏi đã lưu.',
            code: AppErrorCode.dataParse,
          ),
        );
      }
    }
    return _loadLocalPage(
      block: block,
      level: level,
      topic: topic,
      offset: offset,
      limit: limit,
    );
  }

  Future<Result<QuestionPage>> _loadLocalPage({
    required int? block,
    required String? level,
    required String? topic,
    required int offset,
    required int limit,
  }) async {
    final result = await _localDatasource.loadAll();
    return result.when(
      ok: (all) {
        final filtered = all.where((question) {
          if (block != null && question.block != block) return false;
          if (level != null && question.level.toLowerCase() != level) {
            return false;
          }
          if (topic != null &&
              question.topicVi.toLowerCase() != topic &&
              question.topicEn.toLowerCase() != topic) {
            return false;
          }
          return true;
        }).toList()..sort((a, b) => a.codeId.compareTo(b.codeId));
        if (offset >= filtered.length) {
          return Result.ok(
            QuestionPage(
              items: const [],
              offset: offset,
              hasMore: false,
              isOffline: true,
            ),
          );
        }
        final end = (offset + limit).clamp(0, filtered.length);
        return Result.ok(
          QuestionPage(
            items: filtered.sublist(offset, end),
            offset: offset,
            hasMore: end < filtered.length,
            isOffline: true,
          ),
        );
      },
      err: (error) => Result.err(error),
    );
  }

  Future<Result<void>> _savePage(String key, QuestionPage page) async {
    final result = await _localStore.saveQuestionPage(key, {
      'items': page.items.map((question) {
        final json = question.toJson()..['answer'] = '';
        return json;
      }).toList(),
      'hasMore': page.hasMore,
    });
    return result;
  }
}
