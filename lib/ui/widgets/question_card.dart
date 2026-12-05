/// Thẻ hiển thị câu hỏi trắc nghiệm song ngữ, code monospace giữ nguyên thụt lề, và giải thích chi tiết.
///
/// Phong cách "tạp chí học thuật": bo góc tiết chế, viền mảnh, không đổ bóng,
/// mọi màu sắc lấy từ design token.
library;

import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:bilingual_quiz_app/ui/widgets/option_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Card câu hỏi: tiêu đề song ngữ, mã câu, mức độ, khối code monospace thụt lề chuẩn,
/// 4 đáp án OptionTile (>= 48dp), giải thích tức thì (vi/en/source) và nút chuyển câu.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.lang,
    this.selected,
    this.onSelect,
    this.revealAnswer = false,
    this.onNext,
    this.nextLabel,
  });

  /// Dữ liệu câu hỏi.
  final Question question;

  /// Ngôn ngữ hiển thị (vi / en / both).
  final AppLang lang;

  /// Đáp án người dùng đang chọn ('A'..'D').
  final String? selected;

  /// Callback khi người dùng chọn một đáp án.
  final ValueChanged<String>? onSelect;

  /// true nếu đã trả lời xong và cần mở khóa đáp án đúng/sai + giải thích.
  final bool revealAnswer;

  /// Callback khi bấm nút Câu tiếp theo / Nộp bài.
  final VoidCallback? onNext;

  /// Nhãn tùy biến cho nút hành động kế tiếp.
  final String? nextLabel;

  @override
  Widget build(BuildContext context) {
    final keys = const ['A', 'B', 'C', 'D'];
    final isBilingual = lang == AppLang.both;

    // Màu huy hiệu mức độ câu hỏi
    Color levelColor;
    Color levelBg;
    String levelDisplay;
    switch (question.level) {
      case 'apply':
        levelColor = AppColors.apply;
        levelBg = AppColors.applySoft;
        levelDisplay = isBilingual
            ? 'Vận dụng / Apply'
            : (lang == AppLang.en ? 'Apply' : 'Vận dụng');
        break;
      case 'understand':
        levelColor = AppColors.understand;
        levelBg = AppColors.understandSoft;
        levelDisplay = isBilingual
            ? 'Hiểu / Understand'
            : (lang == AppLang.en ? 'Understand' : 'Hiểu');
        break;
      case 'remember':
      default:
        levelColor = AppColors.accent;
        levelBg = AppColors.accentSoft;
        levelDisplay = isBilingual
            ? 'Nhớ / Remember'
            : (lang == AppLang.en ? 'Remember' : 'Nhớ');
        break;
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.hairline, width: AppBorder.hairline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Thanh tiêu đề: Mã câu (K01-001), số câu, và Mức độ
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: AppColors.accentBorder),
                  ),
                  child: Text(
                    question.codeId,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: AppColors.accent,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Câu ${question.number}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: levelBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: levelColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    levelDisplay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: levelColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 2. Nội dung đề bài theo ngôn ngữ (vi / en / song ngữ)
            if (lang == AppLang.vi) ...[
              Text(
                question.viQuestion,
                style: AppText.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else if (lang == AppLang.en) ...[
              Text(
                question.enQuestion,
                style: AppText.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else ...[
              Text(
                question.viQuestion,
                style: AppText.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                question.enQuestion,
                style: AppText.body.copyWith(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: AppColors.inkSecondary,
                ),
              ),
            ],

            // 3. Khối code minh họa: widget Monospace giữ nguyên thụt lề chuẩn phong cách IDE
            if (question.code != null && question.code!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.codeBackground,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.codeBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Thanh tiêu đề code editor
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.codeHeader,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppRadius.sm),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFFB5553C),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFFC08A2E),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFF6E8F5B),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'Dart',
                            style: TextStyle(
                              color: AppColors.codeMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Text(
                          question.code!,
                          softWrap: true,
                          style: AppText.code,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),

            // 4. Bốn ô lựa chọn đáp án A/B/C/D (chiều cao >= 48dp)
            for (final k in keys)
              OptionTile(
                label: k,
                text: question.optionText(k, lang == AppLang.en ? 'en' : 'vi'),
                textEn: question.optionsEn[k],
                isBilingual: isBilingual,
                selected: selected == k,
                isCorrect: question.isCorrect(k),
                isAnswered: revealAnswer,
                onTap: (revealAnswer || onSelect == null)
                    ? null
                    : () => onSelect!(k),
              ),

            // 5. Khối giải thích chi tiết (xuất hiện ngay sau khi chọn đáp án)
            if (revealAnswer) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.warningSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.warningBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFFE8CE8A),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lightbulb_rounded,
                            color: AppColors.warning,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            isBilingual
                                ? 'Giải thích / Explanation'
                                : (lang == AppLang.en
                                      ? 'Explanation'
                                      : 'Giải thích'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Giải thích tiếng Việt
                    if (question.explanationVi.isNotEmpty &&
                        lang != AppLang.en) ...[
                      Text(
                        question.explanationVi,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: AppColors.warningInk,
                        ),
                      ),
                    ],
                    // Giải thích tiếng Anh
                    if (question.explanationEn.isNotEmpty &&
                        (lang == AppLang.en || isBilingual)) ...[
                      if (question.explanationVi.isNotEmpty && isBilingual)
                        const SizedBox(height: 6),
                      Text(
                        question.explanationEn,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontStyle: isBilingual
                              ? FontStyle.italic
                              : FontStyle.normal,
                          color: AppColors.warningInk.withValues(alpha: 0.85),
                          height: 1.5,
                        ),
                      ),
                    ],
                    // Nguồn tài liệu tham khảo
                    if (question.source.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: AppColors.warningBorder),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.menu_book_rounded,
                              size: 15,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SelectableText(
                                question.source,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w500,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // 6. Nút "Câu tiếp theo" / "Nộp bài" (chiều cao >= 48dp)
              if (onNext != null) ...[
                const SizedBox(height: 18),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                    label: Text(
                      nextLabel ??
                          (isBilingual
                              ? 'Câu tiếp theo / Next'
                              : 'Câu tiếp theo'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
