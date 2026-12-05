/// Các widget dùng chung giữa Trang học sinh và Trang giáo viên.
///
/// Mục tiêu: hai trang hiển thị giống nhau về typography, khoảng cách,
/// thẻ/điểm số và trạng thái rỗng — chỉ khác dữ liệu nội dung.
library;

import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Huy hiệu điểm dùng chung cho Trang học sinh và Trang giáo viên.
///
/// Vấn đề đang giải quyết: trước đây phần điểm là `Text` trần nằm ở
/// `trailing` của `ListTile`, nên khi điểm có độ dài khác nhau
/// (`8`, `9.5`, `10`, `8/10`, `10/10`) phần chữ bị lệch trái/lệch phải
/// và làm cả hàng bị "nhảy".
///
/// [ScoreBadge] cố định bề rộng, canh giữa theo cả trục dọc lẫn ngang,
/// nên điểm luôn thẳng hàng bất kể chuỗi dài ngắn.
class ScoreBadge extends StatelessWidget {
  const ScoreBadge({
    super.key,
    required this.score,
    this.maxScore = 10,
    this.showMax = false,
    this.width = 56,
  });

  /// Điểm đạt được (ví dụ `8`, `9.5`).
  final double score;

  /// Điểm tối đa, mặc định 10.
  final double maxScore;

  /// true nếu muốn hiển thị dạng `8/10` thay vì chỉ `8`.
  final bool showMax;

  /// Bề rộng cố định để các hàng luôn thẳng nhau.
  final double width;

  /// Chuỗi hiển thị, đã chuẩn hóa về 1 chữ số thập phân khi cần.
  String get _label {
    final value = score.toStringAsFixed(1);
    // Bỏ ".0" cho điểm nguyên để "10" thay vì "10.0" cho gọn.
    final trimmed = value.endsWith('.0')
        ? value.substring(0, value.length - 2)
        : value;
    return showMax ? '$trimmed/${maxScore.toStringAsFixed(0)}' : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    // Ngưỡng đạt/không đạt dùng chung với màu trạng thái trong theme.
    final passed = maxScore <= 0 ? false : score / maxScore >= 0.5;
    final color = passed ? AppColors.success : AppColors.danger;
    final softColor = passed ? AppColors.successSoft : AppColors.dangerSoft;

    return SizedBox(
      width: width,
      height: 32,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: softColor,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Center(
          child: Text(
            _label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
              height: 1.2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tiêu đề section dùng chung cho hai trang.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.trailing, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppText.titleMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppText.bodySmall),
                ],
              ],
            ),
          ),
          trailing ?? const SizedBox.shrink()
        ],
      ),
    );
  }
}

/// Thông báo trạng thái rỗng dùng chung cho hai trang.
class EmptyHint extends StatelessWidget {
  const EmptyHint(this.message, {super.key, this.icon});

  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon ?? Icons.inbox_rounded,
            size: 18,
            color: AppColors.inkFaint,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppText.bodySmall.copyWith(color: AppColors.inkMuted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ bao nội dung dùng chung — viền mảnh, bo góc tiết chế, không đổ bóng.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: child,
    );
  }
}
