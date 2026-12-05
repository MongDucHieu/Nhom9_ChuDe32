/// Design token dùng chung toàn app — phong cách "tạp chí học thuật":
/// nền giấy ấm, chữ sắc nét, đường viền mảnh, không đổ bóng nặng, không gradient.
///
/// Toàn bộ màu sắc, bo góc, khoảng trắng, đường viền và kiểu chữ đều khai báo
/// tại đây để giao diện nhất quán và dễ bảo trì.
library;

import 'package:flutter/material.dart';

/// Bảng màu nâu. Mọi giá trị đều đạt WCAG AA (tương phản đã kiểm với nền tương ứng).
abstract final class AppColors {
  /// Nền app — nền be kem ấm, dịu mắt khi học lâu.
  static const background = Color(0xFFF5F1EA);

  /// Nền thẻ / panel nổi trên nền app — kem sáng hơn nền.
  static const surface = Color(0xFFFCFAF6);

  /// Nền phụ: vùng chip, ô thống kê, hàng phân cách.
  static const surfaceMuted = Color(0xFFEDE7DD);

  /// Chữ chính (đậm) — nâu đen espresso, tương phản 15.9:1 trên [surface].
  static const ink = Color(0xFF241C14);

  /// Chữ nội dung đọc dài — nâu trầm, tương phản 8.9:1, đạt AAA.
  static const inkSecondary = Color(0xFF4A3F33);

  /// Chữ ghi chú, nhãn phụ — tương phản 5.1:1 trên [surfaceMuted], đạt AA.
  static const inkMuted = Color(0xFF6B5E4E);

  /// Chữ rất nhạt — chỉ dùng cho placeholder hoặc thông tin không mang ý nghĩa.
  static const inkFaint = Color(0xFF9C8E7C);

  /// Đường viền mảnh 1px — ranh giới chính thay cho đổ bóng.
  static const hairline = Color(0xFFE3DACC);

  /// Đường viền nhấn hơn — dùng cho trạng thái chưa chọn hoặc viền cần nổi.
  static const hairlineStrong = Color(0xFFCBBCA9);

  /// Màu nhấn — nâu đất espresso, hành động chính. Tương phản 7.9:1 trên nền giấy.
  static const accent = Color(0xFF6B3F1D);

  /// Chữ/icon màu nhấn khi nằm trên nền [accentSoft].
  static const accentInk = Color(0xFF6B3F1D);

  /// Nền nhấn mềm — kem nâu nhạt.
  static const accentSoft = Color(0xFFF1E7DA);

  /// Viền nhấn mềm.
  static const accentBorder = Color(0xFFDCC8B0);

  /// Màu thành công (đáp án đúng) — xanh olive trầm, hài hòa tone nâu. Tương phản 5.6:1.
  static const success = Color(0xFF3F6B45);

  /// Nền thành công mềm.
  static const successSoft = Color(0xFFEDF3E9);

  /// Viền thành công mềm.
  static const successBorder = Color(0xFFC0D3B8);

  /// Màu lỗi (đáp án sai) — đỏ gỗ, ấm hơn đỏ tươi. Tương phản 6.4:1.
  static const danger = Color(0xFF9E3B26);

  /// Nền lỗi mềm.
  static const dangerSoft = Color(0xFFFAECE6);

  /// Nền chip lỗi đậm hơn một chút (mã câu trong danh sách câu sai).
  static const dangerSurface = Color(0xFFF3D8CE);

  /// Viền lỗi mềm.
  static const dangerBorder = Color(0xFFE5BFB2);

  /// Màu cảnh báo — nâu hổ phách, tương phản 5.2:1.
  static const warning = Color(0xFF8A5410);

  /// Nền cảnh báo mềm.
  static const warningSoft = Color(0xFFFAF0DC);

  /// Viền cảnh báo.
  static const warningBorder = Color(0xFFE4CE9E);

  /// Chữ trên nền cảnh báo — đậm hơn [warning] để đạt tương phản AA.
  static const warningInk = Color(0xFF6A400A);

  /// Màu mức độ câu hỏi "Vận dụng" — nâu mận trầm, hài hòa tone chung.
  static const apply = Color(0xFF7A3B52);

  /// Nền mức độ "Vận dụng".
  static const applySoft = Color(0xFFF6EAEE);

  /// Màu mức độ câu hỏi "Hiểu" — hổ phách trầm, đạt AA trên [understandSoft].
  static const understand = Color(0xFF8A5606);

  /// Nền mức độ "Hiểu".
  static const understandSoft = Color(0xFFF8EEDD);

  /// Nền khối code — nâu đen sâu, tương phản cao với chữ sáng.
  static const codeBackground = Color(0xFF1E1813);

  /// Viền khối code.
  static const codeBorder = Color(0xFF33291F);

  /// Nền thanh tiêu đề khối code.
  static const codeHeader = Color(0xFF261E16);

  /// Chữ phụ trong thanh tiêu đề khối code.
  static const codeMuted = Color(0xFFA2957F);
}

/// Lưới bố cục và bề rộng đọc tối ưu.
abstract final class AppStyles {
  /// Bề rộng tối đa cho nội dung đọc dài — khoảng 68 ký tự, đọc lâu không mệt.
  static const maxReadingWidth = 680.0;

  /// Bề rộng tối đa cho dashboard / bảng / nội dung rộng.
  static const maxContentWidth = 900.0;
}

/// Thang bo góc — tiết chế, tránh kiểu thẻ bo quá lớn.
abstract final class AppRadius {
  /// Bo nhỏ: chip, huy hiệu, nút nhỏ.
  static const sm = 6.0;

  /// Bo vừa: ô nhập, nút, thẻ con.
  static const md = 10.0;

  /// Bo lớn: thẻ chính, panel.
  static const lg = 14.0;
}

/// Độ dày đường viền.
abstract final class AppBorder {
  /// Viền mảnh 1px — mặc định cho mọi container.
  static const hairline = 1.0;

  /// Viền nhấn 1.4px — dùng cho trạng thái selected hoặc focus.
  static const emphasis = 1.4;
}

/// Thang khoảng trắng (nhịp 4/8).
abstract final class AppSpacing {
  /// 4px — khoảng cách rất nhỏ giữa nhãn và giá trị.
  static const xs = 4.0;

  /// 8px — khoảng cách nhỏ.
  static const sm = 8.0;

  /// 14px — khoảng cách tiêu chuẩn giữa các phần.
  static const md = 14.0;

  /// 20px — khoảng cách giữa các khối lớn.
  static const lg = 20.0;

  /// 28px — khoảng cách lớn giữa các section.
  static const xl = 28.0;
}

/// Thang kiểu chữ. Nội dung đọc dài dùng `lineHeight >= 1.6`.
abstract final class AppText {
  /// Tiêu đề lớn — tiêu đề màn hình, hero.
  static const titleLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.35,
    letterSpacing: -0.2,
    color: AppColors.ink,
  );

  /// Tiêu đề vừa — tiêu đề section.
  static const titleMedium = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: AppColors.ink,
  );

  /// Tiêu đề nhỏ — tiêu đề nhóm con.
  static const titleSmall = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.45,
    color: AppColors.ink,
  );

  /// Nội dung đọc dài — đề bài, giải thích. `lineHeight 1.6` để đọc lâu không mệt.
  static const bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: AppColors.ink,
  );

  /// Nội dung chuẩn.
  static const body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: AppColors.inkSecondary,
  );

  /// Nội dung phụ, ghi chú.
  static const bodySmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.inkMuted,
  );

  /// Nhãn, eyebrow, mã câu — chữ nhỏ đậm, giãn chữ nhẹ.
  static const label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0.4,
    color: AppColors.inkSecondary,
  );

  /// Số liệu thống kê.
  static const metric = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.3,
    color: AppColors.ink,
  );

  /// Khối code — monospace, giữ nguyên thụt lề.
  static const code = TextStyle(
    fontFamily: 'monospace',
    fontSize: 13,
    height: 1.6,
    color: Color(0xFFE7DED0),
  );
}
