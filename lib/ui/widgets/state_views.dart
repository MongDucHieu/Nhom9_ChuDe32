/// Các widget hiển thị trạng thái dùng chung cho toàn ứng dụng.
library;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Hiển thị trạng thái đang tải dữ liệu.
class LoadingView extends StatelessWidget {
  /// Tạo LoadingView với thông điệp tuỳ chọn [message].
  const LoadingView({super.key, this.message});

  /// Thông điệp hiển thị bên dưới vòng xoay.
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: 16),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Hiển thị trạng thái lỗi kèm nút thử lại.
class ErrorView extends StatelessWidget {
  /// Tạo ErrorView.
  const ErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel,
    this.icon = Icons.error_outline,
  });

  /// Thông điệp lỗi hiển thị.
  final String message;

  /// Callback khi người dùng bấm nút thử lại.
  final VoidCallback? onRetry;

  /// Nhãn của nút thử lại.
  final String? retryLabel;

  /// Biểu tượng minh hoạ.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (onRetry != null) ...<Widget>[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: AppTheme.minButtonHeight,
                child: FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(retryLabel ?? 'Thử lại'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Hiển thị trạng thái không có dữ liệu, kèm hành động tuỳ chọn.
class EmptyView extends StatelessWidget {
  /// Tạo EmptyView.
  const EmptyView({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.inbox_outlined,
  });

  /// Thông điệp hiển thị.
  final String message;

  /// Nhãn của nút hành động.
  final String? actionLabel;

  /// Callback khi người dùng bấm nút hành động.
  final VoidCallback? onAction;

  /// Biểu tượng minh hoạ.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: AppTheme.minButtonHeight,
                child: FilledButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
