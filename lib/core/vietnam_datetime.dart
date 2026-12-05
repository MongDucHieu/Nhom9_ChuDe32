/// Lớp hiển thị ngày giờ theo chuẩn Việt Nam (UTC+7).
///
/// **Chỉ là lớp hiển thị**: đọc chuỗi ISO / [DateTime] rồi format ra,
/// tuyệt đối không ghi lại hay làm thay đổi dữ liệu gốc lưu trong DB.
abstract final class VietnamDateTime {
  /// Độ lệch múi giờ Việt Nam so với UTC.
  static const _offset = Duration(hours: 7);

  /// Định dạng chuẩn dùng chung: `DD/MM/YYYY HH:mm`.
  static const dateTimePattern = 'dd/MM/yyyy HH:mm';

  /// Định dạng chỉ ngày: `DD/MM/YYYY`.
  static const datePattern = 'dd/MM/yyyy';

  /// Định dạng ngày giờ kèm giây: `DD/MM/YYYY HH:mm:ss`.
  static const dateTimeSecondsPattern = 'dd/MM/yyyy HH:mm:ss';

  /// Format [value] thành `DD/MM/YYYY HH:mm` theo giờ Việt Nam.
  static String formatDateTime(DateTime value) =>
      formatIso(value.toIso8601String());

  /// Format chuỗi ISO thành `DD/MM/YYYY HH:mm` theo giờ Việt Nam.
  ///
  /// Nếu chuỗi không phải timestamp hợp lệ thì trả về nguyên bản để
  /// giữ nguyên thông tin phục vụ chẩn đoán.
  static String formatIso(String value) => _format(value, dateTimePattern);

  /// Format chuỗi ISO thành `DD/MM/YYYY` (không kèm giờ).
  static String formatIsoDate(String value) => _format(value, datePattern);

  /// Format [value] thành `DD/MM/YYYY` (không kèm giờ).
  static String formatDate(DateTime value) =>
      _format(value.toIso8601String(), datePattern);

  /// Format [value] thành `DD/MM/YYYY HH:mm:ss` theo giờ Việt Nam.
  static String formatDateTimeSeconds(DateTime value) =>
      _format(value.toIso8601String(), dateTimeSecondsPattern);

  /// Format chuỗi ISO thành `DD/MM/YYYY HH:mm`, trả về [fallback] nếu
  /// chuỗi rỗng hoặc không phải timestamp hợp lệ.
  ///
  /// Dùng cho các trường dữ liệu có thể rỗng (ví dụ `startsAt`/`endsAt` của
  /// phòng thi) để không bao giờ hiển thị chuỗi rỗng lạ lẫm trên UI.
  static String formatIsoOr(String? value, {String fallback = '—'}) {
    if (value == null) return fallback;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return fallback;
    final formatted = formatIso(trimmed);
    // Nếu không parse được thì formatIso trả về nguyên bản — coi như không có.
    return formatted == trimmed ? fallback : formatted;
  }

  /// Format chuỗi ISO thành `DD/MM/YYYY`, trả về [fallback] nếu không hợp lệ.
  static String formatIsoDateOr(String? value, {String fallback = '—'}) {
    if (value == null) return fallback;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return fallback;
    final formatted = formatIsoDate(trimmed);
    return formatted == trimmed ? fallback : formatted;
  }

  /// Chuyển timestamp sang giờ Việt Nam (UTC+7) rồi áp [pattern].
  static String _format(String value, String pattern) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;

    final vietnamTime = parsed.toUtc().add(_offset);
    return _applyPattern(vietnamTime, pattern);
  }

  /// Áp dụng pattern `dd/MM/yyyy`, `HH:mm`, `HH:mm:ss` theo giờ Việt Nam.
  static String _applyPattern(DateTime time, String pattern) {
    String two(int n) => n.toString().padLeft(2, '0');

    final date = '${two(time.day)}/${two(time.month)}/${time.year}';
    if (pattern == datePattern) return date;

    final clock = '${two(time.hour)}:${two(time.minute)}';
    if (pattern == dateTimeSecondsPattern) {
      return '$date $clock:${two(time.second)}';
    }
    return '$date $clock';
  }
}
