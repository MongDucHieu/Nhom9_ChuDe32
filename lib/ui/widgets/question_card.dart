/// Widget hiển thị nội dung một câu hỏi.
library;

import 'package:flutter/material.dart';

import '../../data/models/question.dart';
import '../theme/app_theme.dart';

/// Thẻ hiển thị nội dung câu hỏi kèm các thông tin bối cảnh.
class QuestionCard extends StatelessWidget {
  /// Tạo QuestionCard.
  const QuestionCard({
    super.key,
    required this.question,
    required this.isVietnamese,
    this.progress,
    this.showEnglish = false,
    this.code,
  });

  /// Câu hỏi cần hiển thị.
  final Question question;

  /// Hiển thị tiếng Việt hay tiếng Anh.
  final bool isVietnamese;

  /// Nhãn tiến độ, ví dụ `Câu 3/20`.
  final String? progress;

  /// Có hiển thị thêm bản dịch tiếng Anh không.
  final bool showEnglish;

  /// Đoạn mã kèm theo (nếu có).
  final String? code;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String primaryText = question.questionText(isVietnamese);
    final String secondaryText =
        isVietnamese ? question.enQuestion : question.viQuestion;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                if (progress != null)
                  Expanded(
                    child: Text(
                      progress!,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                if (question.level != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _levelLabel(context, question.level!),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              primaryText,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
            if (showEnglish && secondaryText.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                secondaryText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.outline,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ],
            if (code != null && code!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  code!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    height: 1.5,
                  ),
                ),
              ),
            ],
            if (question.topic(isVietnamese) != null) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Icon(Icons.topic_outlined,
                      size: 16, color: theme.colorScheme.outline),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      question.topic(isVietnamese)!,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (question.source != null && question.source!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Icon(Icons.link,
                      size: 16, color: theme.colorScheme.outline),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      question.source!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Divider(color: theme.colorScheme.outlineVariant, height: 1),
            const SizedBox(height: 4),
            Row(
              children: <Widget>[
                Icon(Icons.sell_outlined,
                    size: 14, color: theme.colorScheme.outline),
                const SizedBox(width: 4),
                Text(
                  question.id,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                const Spacer(),
                if (question.importance != null)
                  Text(
                    question.importance!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _levelLabel(BuildContext context, String level) {
    switch (level) {
      case 'remember':
        return 'Nhớ';
      case 'understand':
        return 'Hiểu';
      case 'apply':
        return 'Vận dụng';
      default:
        return level;
    }
  }
}

/// Nhãn mức độ dùng chung cho các màn hình khác.
extension QuestionLevelLabel on String {
  /// Nhãn tiếng Việt của cấp độ.
  String get viLabel {
    switch (this) {
      case 'remember':
        return 'Nhớ';
      case 'understand':
        return 'Hiểu';
      case 'apply':
        return 'Vận dụng';
      default:
        return this;
    }
  }

  /// Màu nhấn của cấp độ.
  Color get levelColor {
    switch (this) {
      case 'remember':
        return AppTheme.primary;
      case 'understand':
        return AppTheme.secondary;
      case 'apply':
        return const Color(0xFFF57C00);
      default:
        return AppTheme.primary;
    }
  }
}
