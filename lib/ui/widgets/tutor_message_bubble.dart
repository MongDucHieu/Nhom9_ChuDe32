import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';

class TutorMessageBubble extends StatelessWidget {
  const TutorMessageBubble({super.key, required this.role, required this.text});

  final String role;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isUser = role == 'user';
    final textColor = isUser ? Colors.white : AppColors.ink;
    final codeBackground = isUser
        ? AppColors.accent.withValues(alpha: 0.2)
        : AppColors.hairline;
    final markdownStyle = MarkdownStyleSheet(
      a: const TextStyle(color: AppColors.accent),
      p: TextStyle(color: textColor, fontSize: 15, height: 1.55),
      code: TextStyle(
        color: textColor,
        fontFamily: 'monospace',
        fontSize: 13,
        backgroundColor: codeBackground,
      ),
      h1: TextStyle(
        color: textColor,
        fontSize: 21,
        height: 1.3,
        fontWeight: FontWeight.w700,
      ),
      h2: TextStyle(
        color: textColor,
        fontSize: 18,
        height: 1.35,
        fontWeight: FontWeight.w700,
      ),
      h3: TextStyle(
        color: textColor,
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w700,
      ),
      h4: TextStyle(
        color: textColor,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      em: const TextStyle(fontStyle: FontStyle.italic),
      strong: TextStyle(color: textColor, fontWeight: FontWeight.w700),
      blockquote: TextStyle(color: textColor, fontSize: 15, height: 1.5),
      blockSpacing: 10,
      listIndent: 22,
      listBullet: TextStyle(color: textColor, fontSize: 15),
      tableHead: TextStyle(color: textColor, fontWeight: FontWeight.w700),
      tableBody: TextStyle(color: textColor, fontSize: 14),
      tableBorder: TableBorder.all(color: AppColors.hairline),
      tableCellsPadding: const EdgeInsets.all(8),
      blockquotePadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      blockquoteDecoration: BoxDecoration(
        color: codeBackground,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: const Border(
          left: BorderSide(color: AppColors.inkFaint, width: 3),
        ),
      ),
      codeblockPadding: const EdgeInsets.all(12),
      codeblockDecoration: BoxDecoration(
        color: codeBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser ? AppColors.accent : AppColors.surface,
          border: isUser ? null : Border.all(color: AppColors.hairline),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppRadius.lg),
            topRight: const Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),
        child: isUser
            ? Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.45,
                ),
              )
            : MarkdownBody(
                data: text,
                selectable: true,
                styleSheet: markdownStyle,
              ),
      ),
    );
  }
}
