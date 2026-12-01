import 'package:bilingual_quiz_app/ui/widgets/tutor_message_bubble.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders assistant Markdown as formatted content', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TutorMessageBubble(
            role: 'assistant',
            text: '## 1. Ý tưởng chính\n\n**Widget** xây dựng giao diện.',
          ),
        ),
      ),
    );

    expect(find.byType(MarkdownBody), findsOneWidget);
    expect(find.text('## 1. Ý tưởng chính'), findsNothing);
    expect(find.textContaining('Ý tưởng chính'), findsOneWidget);
  });

  testWidgets('keeps the user message as plain text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TutorMessageBubble(role: 'user', text: '## Câu hỏi'),
        ),
      ),
    );

    expect(find.byType(MarkdownBody), findsNothing);
    expect(find.text('## Câu hỏi'), findsOneWidget);
  });
}
