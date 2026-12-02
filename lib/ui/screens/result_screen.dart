/// Màn hình Kết quả: điểm số, danh sách câu sai, nút làm lại / về nhà (Giao diện hiện đại).
library;

import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/ui/screens/wrong_retry_screen.dart';
import 'package:bilingual_quiz_app/ui/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Màn hình hiển thị kết quả sau khi nộp bài thi / luyện tập.
class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    this.result,
    this.questions = const [],
    this.persistenceWarning,
  });

  /// Kết quả bài thi truyền vào.
  final QuizResult? result;

  /// Danh sách câu hỏi đã làm (để tra cứu câu sai).
  final List<Question> questions;
  final String? persistenceWarning;

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);

    if (result == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(s.score),
          leading: BackButton(
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: EmptyView(
          message: s.emptyBody,
          actionLabel: s.backToHome,
          onAction: () => Navigator.of(context).popUntil((r) => r.isFirst),
        ),
      );
    }

    final res = result!;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: BackButton(onPressed: () => Navigator.of(context).maybePop()),
        title: Text(s.score),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            children: [
              // ── Thẻ tổng kết điểm ─────────────────────────────────────
              _SummaryCard(result: res, strings: s),
              if (persistenceWarning != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFED7AA)),
                  ),
                  child: Text(
                    'Kết quả đã chấm nhưng chưa lưu được lên tài khoản: $persistenceWarning',
                    style: const TextStyle(color: Color(0xFF9A3412)),
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // ── Danh sách câu sai ─────────────────────────────────────
              if (res.wrongNumbers.isNotEmpty) ...[
                Text(
                  'Câu trả lời sai (${res.wrongNumbers.length} câu)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 10),
                ...res.wrongNumbers.map((qNum) {
                  final q = questions
                      .where((q) => q.number == qNum)
                      .firstOrNull;
                  return _WrongQuestionTile(
                    questionNumber: qNum,
                    question: q,
                    lang: context.watch<LanguageProvider>().language,
                  );
                }),
                const SizedBox(height: 20),
              ],

              // ── Nút Làm lại câu sai ───────────────────────────────────
              if (res.wrongNumbers.isNotEmpty)
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const WrongRetryScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.replay_rounded, size: 22),
                    label: Text(
                      s.wrongRetry,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),

              // ── Nút Về trang chủ ──────────────────────────────────────
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    side: const BorderSide(
                      color: Color(0xFFCBD5E1),
                      width: 1.2,
                    ),
                    foregroundColor: const Color(0xFF334155),
                  ),
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  icon: const Icon(Icons.home_rounded, size: 22),
                  label: Text(
                    s.backToHome,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  Thẻ tóm tắt điểm số
// ════════════════════════════════════════════════════════════════════════════

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.result, required this.strings});

  final QuizResult result;
  final AppStrings strings;

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final pct = result.total == 0 ? 0.0 : result.correct / result.total;
    final isPassed = result.score10 >= 5;
    final scoreColor = isPassed
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Biểu tượng thành tích
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isPassed
                  ? const Color(0xFFF0FDF4)
                  : const Color(0xFFFEF2F2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPassed
                  ? Icons.emoji_events_rounded
                  : Icons.sentiment_dissatisfied_rounded,
              size: 56,
              color: scoreColor,
            ),
          ),
          const SizedBox(height: 16),

          // Điểm
          Text(
            '${result.score10.toStringAsFixed(1)} / 10',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: scoreColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),

          // % đúng
          Text(
            '${(pct * 100).round()}% chính xác',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 16),

          // Thanh tiến trình tỷ lệ đúng
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 16),

          // Bảng thống kê
          _StatRow(
            label: strings.correct,
            value: '${result.correct}',
            color: const Color(0xFF16A34A),
            icon: Icons.check_circle_rounded,
          ),
          const SizedBox(height: 10),
          _StatRow(
            label: strings.incorrect,
            value: '${result.total - result.correct}',
            color: const Color(0xFFDC2626),
            icon: Icons.cancel_rounded,
          ),
          const SizedBox(height: 10),
          _StatRow(
            label: 'Tổng câu',
            value: '${result.total}',
            icon: Icons.quiz_rounded,
          ),
          if (result.durationSeconds > 0) ...[
            const SizedBox(height: 10),
            _StatRow(
              label: 'Thời gian làm bài',
              value: _formatDuration(result.durationSeconds),
              icon: Icons.timer_rounded,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    this.icon,
    this.color,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: color ?? const Color(0xFF64748B)),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF334155),
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color ?? const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  Tile hiển thị câu sai
// ════════════════════════════════════════════════════════════════════════════

class _WrongQuestionTile extends StatelessWidget {
  const _WrongQuestionTile({
    required this.questionNumber,
    required this.question,
    required this.lang,
  });

  final int questionNumber;
  final Question? question;
  final AppLang lang;

  @override
  Widget build(BuildContext context) {
    if (question == null) {
      return ListTile(
        leading: const Icon(Icons.close_rounded, color: Color(0xFFDC2626)),
        title: Text('Câu $questionNumber (không tìm thấy chi tiết)'),
      );
    }

    final q = question!;
    final isBilingual = lang == AppLang.both;
    final promptText = isBilingual
        ? '${q.viQuestion}\n${q.enQuestion}'
        : (lang == AppLang.en ? q.enQuestion : q.viQuestion);
    final correctText = q.options[q.answer] ?? q.answer;
    final explVi = q.explanationVi;
    final explEn = q.explanationEn;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFECACA), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mã câu + Khối
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  q.codeId,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Text(
                  'Khối ${q.block}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            promptText,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14.5,
              color: Color(0xFF1E293B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),

          // Đáp án đúng
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF16A34A),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Đáp án đúng (${q.answer}): $correctText',
                    style: const TextStyle(
                      color: Color(0xFF15803D),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Giải thích
          if (explVi.isNotEmpty || explEn.isNotEmpty) ...[
            const SizedBox(height: 10),
            if (explVi.isNotEmpty)
              Text(
                '📌 $explVi',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: Color(0xFF334155),
                ),
              ),
            if (isBilingual && explEn.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '📌 $explEn',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF64748B),
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ],
          ],

          // Link nguồn
          if (q.source.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '🔗 ${q.source}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF2563EB),
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
