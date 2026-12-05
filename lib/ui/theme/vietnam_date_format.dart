/// Lớp hỗ trợ hiển thị ngày theo chuẩn Việt Nam cho các thành phần ngày tháng.
///
/// Cung cấp [VietnamCalendarDelegate] để tiêu đề trong date picker hiển thị
/// đúng định dạng `DD/MM/YYYY` (thay vì định dạng "2 thg 12, 2026" mặc định
/// của locale vi), và [VietnamDateFormat.formatLabel] để gắn nhãn định dạng
/// rõ ràng cho người dùng ngay cạnh ô chọn ngày.
library;

import 'package:bilingual_quiz_app/core/vietnam_datetime.dart';
import 'package:material_ui/material_ui.dart';

/// Lớp hỗ trợ hiển thị ngày theo chuẩn Việt Nam.
abstract final class VietnamDateFormat {
  /// Nhãn mô tả định dạng ngày hiển thị trên giao diện.
  static const formatLabel = 'Định dạng: DD/MM/YYYY';

  /// Định dạng ngày theo chuẩn Việt Nam, dựa trên [VietnamDateTime].
  static String format(DateTime date) => VietnamDateTime.formatDateTime(date);
}

/// Calendar delegate hiển thị ngày theo định dạng `DD/MM/YYYY`.
///
/// Kế thừa toàn bộ hành vi lịch Gregory của Material và chỉ ghi đè các
/// hàm định dạng ngày để thống nhất với phần còn lại của ứng dụng.
///
/// [parseCompactDate] cũng được ghi đè tương ứng để việc nhập ngày bằng
/// tay trong date picker dùng đúng định dạng `DD/MM/YYYY`.
class VietnamCalendarDelegate extends GregorianCalendarDelegate {
  const VietnamCalendarDelegate();

  @override
  String formatMediumDate(DateTime date, MaterialLocalizations localizations) =>
      VietnamDateTime.formatDate(date);

  @override
  String formatCompactDate(DateTime date, MaterialLocalizations localizations) =>
      VietnamDateTime.formatDate(date);

  @override
  String formatShortDate(DateTime date, MaterialLocalizations localizations) =>
      VietnamDateTime.formatDate(date);

  @override
  String formatFullDate(DateTime date, MaterialLocalizations localizations) =>
      VietnamDateTime.formatDate(date);

  @override
  DateTime? parseCompactDate(
    String? inputString,
    MaterialLocalizations localizations,
  ) {
    if (inputString == null) return null;
    final trimmed = inputString.trim();
    if (trimmed.isEmpty) return null;

    final parts = trimmed.split(RegExp(r'[/.\-\s]'));
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;

    // DateTime tự động cuộn ngày không hợp lệ (31/02 -> 03/03), nên phải
    // kiểm tra lại ngày thực sự tồn tại trong tháng đó.
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }
}
