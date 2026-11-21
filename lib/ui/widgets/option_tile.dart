/// Widget hiển thị một tuỳ chọn đáp án.
library;

import 'package:flutter/material.dart';

/// Trạng thái hiển thị của một tuỳ chọn đáp án.
enum OptionState {
  /// Chưa chọn.
  idle,

  /// Đã chọn nhưng chưa chấm điểm.
  selected,

  /// Đã chọn và đúng.
  selectedCorrect,

  /// Đã chọn và sai.
  selectedWrong,

  /// Là đáp án đúng nhưng người dùng không chọn.
  revealCorrect,
}

/// Một ô tuỳ chọn đáp án.
class OptionTile extends StatelessWidget {
  /// Tạo OptionTile.
  const OptionTile({
    super.key,
    required this.label,
    required this.text,
    required this.state,
    this.onTap,
    this.enabled = true,
  });

  /// Nhãn đáp án (A, B, C, D...).
  final String label;

  /// Nội dung tuỳ chọn.
  final String text;

  /// Trạng thái hiển thị.
  final OptionState state;

  /// Callback khi người dùng chạm vào ô.
  final VoidCallback? onTap;

  /// Ô có cho phép chạm hay không.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color borderColor = switch (state) {
      OptionState.idle => theme.colorScheme.outlineVariant,
      OptionState.selected => theme.colorScheme.primary,
      OptionState.selectedCorrect => const Color(0xFF2E7D32),
      OptionState.selectedWrong => const Color(0xFFC62828),
      OptionState.revealCorrect => const Color(0xFF2E7D32),
    };
    final Color backgroundColor = switch (state) {
      OptionState.idle => theme.colorScheme.surface,
      OptionState.selected => theme.colorScheme.primaryContainer,
      OptionState.selectedCorrect => const Color(0xFFE8F5E9),
      OptionState.selectedWrong => const Color(0xFFFDECEA),
      OptionState.revealCorrect => const Color(0xFFE8F5E9),
    };
    final Color letterColor = switch (state) {
      OptionState.idle => theme.colorScheme.primary,
      OptionState.selected => theme.colorScheme.primary,
      OptionState.selectedCorrect => const Color(0xFF2E7D32),
      OptionState.selectedWrong => const Color(0xFFC62828),
      OptionState.revealCorrect => const Color(0xFF2E7D32),
    };

    final Widget content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: letterColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: letterColor, width: 1.4),
          ),
          child: Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: letterColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
          ),
        ),
        if (state == OptionState.selectedCorrect ||
            state == OptionState.selectedWrong ||
            state == OptionState.revealCorrect) ...<Widget>[
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Icon(
              state == OptionState.selectedWrong
                  ? Icons.cancel
                  : Icons.check_circle,
              size: 22,
              color: state == OptionState.selectedWrong
                  ? const Color(0xFFC62828)
                  : const Color(0xFF2E7D32),
            ),
          ),
        ],
      ],
    );

    return Semantics(
      button: true,
      selected: state != OptionState.idle,
      label: '$label. $text',
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1.4),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
