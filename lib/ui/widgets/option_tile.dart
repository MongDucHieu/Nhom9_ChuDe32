/// Một dòng đáp án A/B/C/D đạt chuẩn tiếp cận accessibility và phản hồi đúng/sai phong cách hiện đại.
library;

import 'package:material_ui/material_ui.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';

/// Tile đáp án trắc nghiệm: chiều cao tối thiểu 48dp, có semantics, tô màu đúng/sai, hỗ trợ song ngữ.
class OptionTile extends StatefulWidget {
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
  State<OptionTile> createState() => _OptionTileState();
}

class _OptionTileState extends State<OptionTile> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusNodeChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusNodeChange)
      ..dispose();
    super.dispose();
  }

  void _handleFocusNodeChange() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  void _handleFocusChange(bool value) {
    if (_focused != value) {
      setState(() => _focused = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.label;
    final text = widget.text;
    final textEn = widget.textEn;
    final isBilingual = widget.isBilingual;
    final selected = widget.selected;
    final isCorrect = widget.isCorrect;
    final isAnswered = widget.isAnswered;
    final onTap = widget.onTap;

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
        borderColor = AppColors.success;
        backgroundColor = AppColors.successSoft;
        avatarBgColor = AppColors.success;
        avatarTextColor = Colors.white;
        textColor = AppColors.success;
        trailingIcon = const Icon(
          Icons.check_circle,
          color: AppColors.success,
          size: 24,
        );
      } else if (selected) {
        // Đã chọn nhưng sai -> Tô màu đỏ
        borderColor = AppColors.danger;
        backgroundColor = AppColors.dangerSoft;
        avatarBgColor = AppColors.danger;
        avatarTextColor = Colors.white;
        textColor = AppColors.danger;
        trailingIcon = const Icon(
          Icons.cancel,
          color: AppColors.danger,
          size: 24,
        );
      } else {
        // Các lựa chọn còn lại mờ đi
        borderColor = AppColors.hairline;
        backgroundColor = AppColors.surface.withValues(alpha: 0.6);
        avatarBgColor = AppColors.surfaceMuted;
        avatarTextColor = AppColors.inkFaint;
        textColor = AppColors.inkFaint;
      }
    } else {
      if (selected) {
        borderColor = AppColors.accent;
        backgroundColor = AppColors.accentSoft;
        avatarBgColor = AppColors.accent;
        avatarTextColor = Colors.white;
        textColor = AppColors.accentInk;
        trailingIcon = const Icon(
          Icons.radio_button_checked_rounded,
          color: AppColors.accent,
          size: 22,
        );
      } else {
        borderColor = AppColors.hairline;
        backgroundColor = AppColors.surface;
        avatarBgColor = AppColors.surfaceMuted;
        avatarTextColor = AppColors.inkSecondary;
        textColor = AppColors.ink;
        trailingIcon = const Icon(
          Icons.radio_button_unchecked_rounded,
          color: AppColors.hairlineStrong,
          size: 22,
        );
      }
    }

    // 2. Chuẩn bị Semantics Label cho trình đọc màn hình (Screen Reader / a11y)
    final semanticBuffer = StringBuffer('Lựa chọn $label: $text');
    final hasEnglish =
        isBilingual &&
        textEn != null &&
        textEn.trim().isNotEmpty &&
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
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(
              color: borderColor,
              // Độ dày viền cố định để tránh nhảy layout khi đổi trạng thái.
              width: AppBorder.emphasis,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            // Trạng thái hover + focus rõ ràng (WCAG 2.4.7).
            hoverColor: isAnswered
                ? Colors.transparent
                : AppColors.accent.withValues(alpha: 0.05),
            focusColor: AppColors.accent.withValues(alpha: 0.08),
            highlightColor: AppColors.accent.withValues(alpha: 0.10),
            overlayColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return Colors.transparent;
              }
              if (states.contains(WidgetState.pressed)) {
                return AppColors.accent.withValues(alpha: 0.10);
              }
              if (states.contains(WidgetState.hovered)) {
                return AppColors.accent.withValues(alpha: 0.05);
              }
              if (states.contains(WidgetState.focused)) {
                return AppColors.accent.withValues(alpha: 0.08);
              }
              return Colors.transparent;
            }),
            // Vòng focus nhìn thấy được khi điều hướng bằng bàn phím.
            focusNode: _focusNode,
            autofocus: false,
            child: Focus(
              onFocusChange: _handleFocusChange,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                // Đổi viền khi có focus: độ dày tăng nhưng viền luôn ở bên
                // trong nên không làm nhảy layout.
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: _focused
                        ? AppColors.accent.withValues(alpha: 0.55)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                padding: const EdgeInsets.all(1),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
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
                                : AppColors.hairlineStrong,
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
                                height: 1.45,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: textColor,
                              ),
                            ),
                            if (isBilingual &&
                                textEn != null &&
                                textEn.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                textEn,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  color: textColor.withValues(alpha: 0.8),
                                  height: 1.4,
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
        ),
      ),
    );
  }
}
