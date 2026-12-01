import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

class TutorMessageBubble extends StatelessWidget {
  const TutorMessageBubble({super.key, required this.role, required this.text});

  final String role;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isUser = role == 'user';
    final textColor = isUser ? Colors.white : const Color(0xFF0F172A);
    final codeBackground = isUser
        ? const Color(0x332563EB)
        : const Color(0xFFE2E8F0);
    final markdownStyle = MarkdownStyleSheet(
      a: const TextStyle(color: Color(0xFF2563EB)),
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
      tableBorder: TableBorder.all(color: const Color(0xFFE2E8F0)),
      tableCellsPadding: const EdgeInsets.all(8),
      blockquotePadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      blockquoteDecoration: BoxDecoration(
        color: codeBackground,
        borderRadius: BorderRadius.circular(6),
        border: const Border(
          left: BorderSide(color: Color(0xFF94A3B8), width: 3),
        ),
      ),
      codeblockPadding: const EdgeInsets.all(12),
      codeblockDecoration: BoxDecoration(
        color: codeBackground,
        borderRadius: BorderRadius.circular(8),
      ),
    );

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF2563EB) : Colors.white,
          border: isUser ? null : Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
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
