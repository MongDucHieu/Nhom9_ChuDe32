/// Unit test cho [Result] và [AppError].
library;

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('Success giữ nguyên giá trị và không có lỗi', () {
      const Result<int> result = Success<int>(42);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.errorOrNull, isNull);
    });

    test('Failure giữ nguyên lỗi và không có giá trị', () {
      const AppError error = AppError.data(message: 'Lỗi dữ liệu', code: 'e1');
      const Result<int> result = Failure<int>(error);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.errorOrNull, same(error));
    });

    test('map biến đổi giá trị khi thành công', () {
      const Result<int> result = Success<int>(21);

      final Result<String> mapped = result.map((int value) => '$value');

      expect(mapped.valueOrNull, '21');
    });

    test('map giữ nguyên lỗi khi thất bại', () {
      const AppError error = AppError.storage(message: 'Lỗi lưu trữ');
      const Result<int> result = Failure<int>(error);

      final Result<String> mapped = result.map((int value) => '$value');

      expect(mapped.isFailure, isTrue);
      expect(mapped.errorOrNull, same(error));
    });
  });

  group('AppError', () {
    test('mã lỗi được giữ nguyên', () {
      const AppError error = AppError.notFound(message: 'Không thấy', code: 'x');

      expect(error.type, AppErrorType.notFound);
      expect(error.code, 'x');
      expect(error.toString(), contains('Không thấy'));
    });

    test('AppError.unknown dùng loại unknown', () {
      const AppError error = AppError.unknown('Lỗi gì đó');

      expect(error.type, AppErrorType.unknown);
      expect(error.code, isNull);
    });
  });
}
