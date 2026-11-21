/// Lớp lỗi chuẩn hoá cho toàn bộ ứng dụng.
///
/// Mỗi lỗi mang theo một `code` ổn định để UI dịch sang nhiều ngôn ngữ,
/// thay vì nhúng sẵn thông điệp tiếng Anh/Việt vào trong lớp lỗi.
library;

/// Các loại lỗi có thể xảy ra trong ứng dụng.
enum AppErrorType {
  /// Không đọc được dữ liệu (asset hỏng, parse JSON lỗi...).
  data,

  /// Không tìm thấy dữ liệu/dữ liệu rỗng.
  notFound,

  /// Lỗi lưu trữ cục bộ (SharedPreferences...).
  storage,

  /// Không có mạng.
  network,

  /// Lỗi không xác định.
  unknown,
}

/// Lỗi ứng dụng đã chuẩn hoá.
class AppError implements Exception {
  /// Tạo lỗi với [type], [message] và mã định danh [code].
  const AppError({
    required this.type,
    required this.message,
    this.code,
    this.cause,
  });

  /// Tạo lỗi không xác định từ một [message] tùy ý.
  const AppError.unknown(this.message, {this.cause})
      : type = AppErrorType.unknown,
        code = null;

  /// Loại lỗi.
  final AppErrorType type;

  /// Thông điệp gốc (tiếng Anh) để ghi log.
  final String message;

  /// Mã lỗi ổn định, dùng để ánh xạ sang chuỗi hiển thị đa ngôn ngữ.
  final String? code;

  /// Ngoại lệ gốc nếu có.
  final Object? cause;

  /// Lỗi dữ liệu.
  const AppError.data({required String message, String? code, Object? cause})
      : this(type: AppErrorType.data, message: message, code: code, cause: cause);

  /// Lỗi không tìm thấy.
  const AppError.notFound({required String message, String? code, Object? cause})
      : this(
          type: AppErrorType.notFound,
          message: message,
          code: code,
          cause: cause,
        );

  /// Lỗi lưu trữ.
  const AppError.storage({required String message, String? code, Object? cause})
      : this(
          type: AppErrorType.storage,
          message: message,
          code: code,
          cause: cause,
        );

  /// Lỗi mạng.
  const AppError.network({required String message, String? code, Object? cause})
      : this(
          type: AppErrorType.network,
          message: message,
          code: code,
          cause: cause,
        );

  @override
  String toString() => 'AppError(${type.name}, $message${code == null ? '' : ', code: $code'})';
}
