/// Lỗi ứng dụng được chuẩn hoá về một lớp duy nhất để UI có thể hiển thị
/// thông điệp thân thiện bằng nhiều ngôn ngữ.
library;

import 'app_error.dart';

/// Kết quả trả về có thể thành công hoặc thất bại.
///
/// Dùng cho các thao tác không nên ném exception (ném exception làm luồng UI
/// khó kiểm soát), ví dụ: đọc dữ liệu từ bộ nhớ, lưu lịch sử, ghi cài đặt.
sealed class Result<T> {
  const Result();

  /// Trả về `true` nếu kết quả là thành công.
  bool get isSuccess => this is Success<T>;

  /// Trả về `true` nếu kết quả là thất bại.
  bool get isFailure => this is Failure<T>;

  /// Giá trị khi thành công, `null` nếu thất bại.
  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        Failure<T>() => null,
      };

  /// Lỗi khi thất bại, `null` nếu thành công.
  AppError? get errorOrNull => switch (this) {
        Success<T>() => null,
        Failure<T>(:final error) => error,
      };

  /// Chuyển đổi giá trị thành công sang kiểu khác.
  Result<R> map<R>(R Function(T value) transform) {
    return switch (this) {
      Success<T>(:final value) => Success<R>(transform(value)),
      Failure<T>(:final error) => Failure<R>(error),
    };
  }

  /// Tạo một kết quả thành công với [value].
  factory Result.success(T value) => Success<T>(value);
}

/// Trạng thái thành công.
final class Success<T> extends Result<T> {
  /// Tạo kết quả thành công với [value].
  const Success(this.value);

  /// Giá trị thành công.
  final T value;

  @override
  String toString() => 'Success($value)';
}

/// Trạng thái thất bại kèm [AppError].
final class Failure<T> extends Result<T> {
  /// Tạo kết quả thất bại với [error].
  const Failure(this.error);

  /// Lỗi đã chuẩn hoá.
  final AppError error;

  @override
  String toString() => 'Failure($error)';
}
