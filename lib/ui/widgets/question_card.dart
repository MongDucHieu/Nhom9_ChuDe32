/// Thẻ hiển thị câu hỏi trắc nghiệm song ngữ, code monospace giữ nguyên thụt lề, và giải thích chi tiết (Giao diện hiện đại).
library;

import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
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
        levelColor = const Color(0xFF7C3AED);
        levelBg = const Color(0xFFF5F3FF);
        levelDisplay = isBilingual
            ? 'Vận dụng / Apply'
            : (lang == AppLang.en ? 'Apply' : 'Vận dụng');
        break;
      case 'understand':
        levelColor = const Color(0xFFD97706);
        levelBg = const Color(0xFFFFFBEB);
        levelDisplay = isBilingual
            ? 'Hiểu / Understand'
            : (lang == AppLang.en ? 'Understand' : 'Hiểu');
        break;
      case 'remember':
      default:
        levelColor = const Color(0xFF2563EB);
        levelBg = const Color(0xFFEFF6FF);
        levelDisplay = isBilingual
            ? 'Nhớ / Remember'
            : (lang == AppLang.en ? 'Remember' : 'Nhớ');
        break;
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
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
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFBFDBFE),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    question.codeId,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: Color(0xFF1D4ED8),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Câu ${question.number}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: levelBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: levelColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    levelDisplay,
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
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                  color: Color(0xFF0F172A),
                ),
              ),
            ] else if (lang == AppLang.en) ...[
              Text(
                question.enQuestion,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                  color: Color(0xFF0F172A),
                ),
              ),
            ] else ...[
              Text(
                question.viQuestion,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                question.enQuestion,
                style: const TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF475569),
                  height: 1.4,
                ),
              ),
            ],

            // 3. Khối code minh họa: widget Monospace giữ nguyên thụt lề chuẩn phong cách IDE
            if (question.code != null && question.code!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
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
                        color: Color(0xFF1E293B),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(11),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF59E0B),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'Dart',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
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
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            color: Color(0xFFE2E8F0),
                            height: 1.5,
                          ),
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
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFCD34D),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFDE68A),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lightbulb_rounded,
                            color: Color(0xFFB45309),
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          isBilingual
                              ? 'Giải thích / Explanation'
                              : (lang == AppLang.en
                                    ? 'Explanation'
                                    : 'Giải thích'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(0xFF92400E),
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
                          height: 1.45,
                          color: Color(0xFF78350F),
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
                          color: const Color(0xFF92400E)
                              .withValues(alpha: 0.85),
                          height: 1.4,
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
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.menu_book_rounded,
                              size: 15,
                              color: Color(0xFFB45309),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SelectableText(
                                question.source,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFB45309),
                                  fontWeight: FontWeight.w500,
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
