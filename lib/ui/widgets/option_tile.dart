/// Một dòng đáp án A/B/C/D đạt chuẩn tiếp cận accessibility và phản hồi đúng/sai phong cách hiện đại.
library;

import 'package:material_ui/material_ui.dart';

/// Tile đáp án trắc nghiệm: chiều cao tối thiểu 48dp, có semantics, tô màu đúng/sai, hỗ trợ song ngữ.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.label,
    required this.text,
    this.textEn,
    this.isBilingual = false,
    this.selected = false,
    this.isCorrect = false,
    this.isAnswered = false,
    this.onTap,
  });

  /// Ký tự nhãn đáp án: 'A', 'B', 'C', hoặc 'D'.
  final String label;

  /// Nội dung đáp án (tiếng Việt hoặc ngôn ngữ đang chọn).
  final String text;

  /// Bản dịch tiếng Anh của đáp án (dùng khi ở chế độ song ngữ).
  final String? textEn;

  /// Cờ bật hiển thị bản dịch tiếng Anh bên dưới.
  final bool isBilingual;

  /// true nếu người dùng đang chọn đáp án này.
  final bool selected;

  /// true nếu đây là đáp án chính xác của câu hỏi.
  final bool isCorrect;

  /// true nếu câu hỏi đã được trả lời (để hiển thị kết quả đúng/sai).
  final bool isAnswered;

  /// Callback khi người dùng chạm vào ô đáp án.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // 1. Xác định màu sắc viền và nền theo trạng thái
    Color borderColor;
    Color backgroundColor;
    Color avatarBgColor;
    Color avatarTextColor;
    Color textColor;
    Widget? trailingIcon;

    if (isAnswered) {
      if (isCorrect) {
        // Đáp án đúng -> Tô xanh lá cây
        borderColor = const Color(0xFF16A34A);
        backgroundColor = const Color(0xFFF0FDF4);
        avatarBgColor = const Color(0xFF16A34A);
        avatarTextColor = Colors.white;
        textColor = const Color(0xFF14532D);
        trailingIcon = const Icon(
          Icons.check_circle,
          color: Color(0xFF16A34A),
          size: 24,
        );
      } else if (selected) {
        // Đã chọn nhưng sai -> Tô màu đỏ
        borderColor = const Color(0xFFDC2626);
        backgroundColor = const Color(0xFFFEF2F2);
        avatarBgColor = const Color(0xFFDC2626);
        avatarTextColor = Colors.white;
        textColor = const Color(0xFF7F1D1D);
        trailingIcon = const Icon(
          Icons.cancel,
          color: Color(0xFFDC2626),
          size: 24,
        );
      } else {
        // Các lựa chọn còn lại mờ đi
        borderColor = const Color(0xFFE2E8F0);
        backgroundColor = Colors.white.withValues(alpha: 0.6);
        avatarBgColor = const Color(0xFFF1F5F9);
        avatarTextColor = const Color(0xFF94A3B8);
        textColor = const Color(0xFF94A3B8);
      }
    } else {
      if (selected) {
        borderColor = const Color(0xFF2563EB);
        backgroundColor = const Color(0xFFEFF6FF);
        avatarBgColor = const Color(0xFF2563EB);
        avatarTextColor = Colors.white;
        textColor = const Color(0xFF1E3A8A);
        trailingIcon = const Icon(
          Icons.radio_button_checked_rounded,
          color: Color(0xFF2563EB),
          size: 22,
        );
      } else {
        borderColor = const Color(0xFFE2E8F0);
        backgroundColor = Colors.white;
        avatarBgColor = const Color(0xFFF8FAFC);
        avatarTextColor = const Color(0xFF475569);
        textColor = const Color(0xFF1E293B);
        trailingIcon = const Icon(
          Icons.radio_button_unchecked_rounded,
          color: Color(0xFFCBD5E1),
          size: 22,
        );
      }
    }

    // 2. Chuẩn bị Semantics Label cho trình đọc màn hình (Screen Reader / a11y)
    final semanticBuffer = StringBuffer('Lựa chọn $label: $text');
    final hasEnglish =
        isBilingual &&
        textEn != null &&
        textEn!.trim().isNotEmpty &&
        textEn != text;
    if (hasEnglish) {
      semanticBuffer.write(', Tiếng Anh: $textEn');
    }
    if (selected) semanticBuffer.write(', đang được chọn');
    if (isAnswered) {
      semanticBuffer.write(isCorrect ? ', đây là đáp án đúng' : ', đáp án sai');
    }

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: semanticBuffer.toString(),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Material(
          color: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: borderColor,
              width: selected || (isAnswered && (isCorrect || selected))
                  ? 2
                  : 1.2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Huy hiệu A/B/C/D
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: avatarBgColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isAnswered || selected
                            ? Colors.transparent
                            : const Color(0xFFCBD5E1),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: avatarTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Nội dung đáp án (hỗ trợ hiển thị song ngữ)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          text,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: textColor,
                            height: 1.35,
                          ),
                        ),
                        if (isBilingual &&
                            textEn != null &&
                            textEn!.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            textEn!,
                            style: TextStyle(
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              color: textColor.withValues(alpha: 0.8),
                              height: 1.25,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    trailingIcon,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
