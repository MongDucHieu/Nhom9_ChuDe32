import 'dart:convert';

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/datasources/supabase_config.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

class TutorService {
  const TutorService({this.client, this._store = const LocalStore()});

  final http.Client? client;
  final LocalStore _store;

  static const _proxyUrl = String.fromEnvironment('AI_PROXY_URL');

  static const _offlineFaq = {
    'flutter': 'Flutter là SDK để xây dựng ứng dụng đa nền tảng. Widget là khối cấu trúc giao diện, StatelessWidget không có trạng thái thay đổi còn StatefulWidget có State.',
    'dart': 'Dart hỗ trợ null safety, async/await và kiểu dữ liệu. Future đại diện kết quả bất đồng bộ; Stream phát nhiều giá trị theo thời gian.',
    'widget': 'Widget mô tả cấu trúc giao diện. StatelessWidget không thay đổi trạng thái nội bộ; StatefulWidget quản lý trạng thái bằng State.',
    'state': 'State lưu dữ liệu thay đổi của StatefulWidget. Gọi setState() sau khi thay đổi state để yêu cầu rebuild.',
    'provider': 'Provider cung cấp object xuống cây widget và notifyListeners() để rebuild phần UI đang lắng nghe.',
    'future': 'Future đại diện một giá trị hoặc lỗi hoàn thành sau này. await chỉ dùng trong hàm async.',
    'stream': 'Stream phát các sự kiện hoặc giá trị theo thời gian. Có thể lắng nghe bằng listen() hoặc StreamBuilder.',
  };

  Future<Result<String>> ask({
    required String question,
    String? imageBase64,
    bool allowDirectAnswer = true,
    String? studyContext,
    void Function(String chunk)? onChunk,
  }) async {
    if (!allowDirectAnswer) {
      return Result.ok(
        'Trong khi thi, gia sư chỉ nhắc cách làm chung: đọc kỹ yêu cầu, '
        'xác định khái niệm liên quan và tự kiểm tra từng bước. '
        'Nội dung câu hỏi hoặc hình ảnh không được gửi đến AI ở chế độ này.',
      );
    }
    if (_proxyUrl.isEmpty) return _offline(question);

    final accessToken = SupabaseConfig.isConfigured
        ? SupabaseConfig.client.auth.currentSession?.accessToken
        : null;
    if (accessToken == null) return _offline(question);

    final List<ConnectivityResult> connectivity;
    try {
      connectivity = await Connectivity().checkConnectivity();
    } on Exception {
      return _offline(question);
    }
    final online = !connectivity.contains(ConnectivityResult.none);

    if (online && _proxyUrl.isNotEmpty) {
      final requestClient = client ?? http.Client();
      try {
        final request = http.Request('POST', Uri.parse(_proxyUrl))
          ..headers.addAll({
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          })
          ..body = jsonEncode({
            'message': question,
            'imageBase64': ?imageBase64,
            'context': ?studyContext,
            'mode': allowDirectAnswer ? 'study' : 'general-guidance',
          });
        final streamedResponse = await requestClient
            .send(request)
            .timeout(const Duration(seconds: 30));
        if (streamedResponse.statusCode >= 200 &&
            streamedResponse.statusCode < 300) {
          final contentType =
              streamedResponse.headers['content-type']?.toLowerCase() ?? '';
          if (contentType.contains('text/event-stream')) {
            final answer = await _readEventStream(
              streamedResponse.stream,
              onChunk: onChunk,
            );
            if (answer.trim().isEmpty) {
              return Result.err(
                const AppError(
                  'Gia sư đã kết thúc phản hồi mà không gửi nội dung.',
                  code: AppErrorCode.network,
                ),
              );
            }
            await _cache(question, answer);
            return Result.ok(answer);
          }
          final response = await http.Response.fromStream(streamedResponse);
          final decoded = jsonDecode(response.body);
          if (decoded is Map) {
            final text =
                decoded['answer']?.toString() ??
                decoded['text']?.toString() ??
                decoded['content']?.toString();
            if (text != null && text.trim().isNotEmpty) {
              await _cache(question, text);
              return Result.ok(text);
            }
          }
          return Result.err(
            const AppError(
              'Máy chủ gia sư trả về dữ liệu không hợp lệ.',
              code: AppErrorCode.network,
            ),
          );
        }
        final response = await http.Response.fromStream(streamedResponse);
        String? serverMessage;
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map) {
            final error = decoded['error']?.toString().trim();
            if (error != null && error.isNotEmpty) {
              serverMessage = error.length > 500
                  ? '${error.substring(0, 500)}…'
                  : error;
            }
          }
        } on FormatException {
          // Use the HTTP status when the proxy returns a non-JSON error body.
        }
        return Result.err(
          AppError(
            serverMessage == null
                ? 'Gia sư đang không khả dụng (HTTP ${response.statusCode}).'
                : 'Gia sư đang không khả dụng (HTTP ${response.statusCode}): '
                      '$serverMessage',
            code: AppErrorCode.network,
          ),
        );
      } on FormatException catch (error) {
        return Result.err(
          AppError(
            'Gia sư trả về dữ liệu không hợp lệ: ${error.message}',
            code: AppErrorCode.dataParse,
          ),
        );
      } catch (_) {
        return _offline(question);
      } finally {
        if (client == null) requestClient.close();
      }
    }
    return _offline(question);
  }

  Future<String> _readEventStream(
    Stream<List<int>> stream, {
    void Function(String chunk)? onChunk,
  }) async {
    final answer = StringBuffer();
    await for (final line
        in stream.transform(utf8.decoder).transform(const LineSplitter())) {
      if (!line.startsWith('data:')) continue;
      final data = line.substring(5).trim();
      if (data.isEmpty || data == '[DONE]') continue;
      final decoded = jsonDecode(data);
      if (decoded is! Map) {
        throw const FormatException('Invalid AI stream event.');
      }
      final choices = decoded['choices'];
      if (choices is! List || choices.isEmpty || choices.first is! Map) {
        continue;
      }
      final delta = (choices.first as Map)['delta'];
      if (delta is! Map) continue;
      final content = delta['content'];
      if (content is! String || content.isEmpty) continue;
      answer.write(content);
      onChunk?.call(content);
    }
    return answer.toString();
  }

  Future<Result<String>> _offline(String question) async {
    final cachedResult = await _store.loadTutorCache();
    final cached = cachedResult.valueOrNull ?? const [];
    final lower = question.toLowerCase();
    for (final item in cached.reversed) {
      final prompt = item['prompt']?.toString().toLowerCase() ?? '';
      if (prompt.isNotEmpty && lower.contains(prompt)) {
        return Result.ok('[Trả lời offline] ${item['answer']}');
      }
    }
    for (final entry in _offlineFaq.entries) {
      if (lower.contains(entry.key)) {
        return Result.ok('[Trả lời offline] ${entry.value}');
      }
    }
    return Result.err(
      const AppError(
        'Không tìm thấy nội dung phù hợp trong kho offline. Vui lòng kết nối mạng để dùng gia sư.',
        code: AppErrorCode.network,
      ),
    );
  }

  Future<void> _cache(String question, String answer) async {
    final result = await _store.loadTutorCache();
    final items = result.valueOrNull?.toList() ?? [];
    items.add({'prompt': question, 'answer': answer});
    if (items.length > 50) items.removeRange(0, items.length - 50);
    await _store.saveTutorCache(items);
  }
}
