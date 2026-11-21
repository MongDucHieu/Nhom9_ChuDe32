/// Widget test cho các widget hiển thị trạng thái dùng chung.
library;

import 'package:bilingual_quiz_app/ui/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoadingView', () {
    testWidgets('hiển thị vòng xoay và thông điệp', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: LoadingView(message: 'Đang tải câu hỏi')),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Đang tải câu hỏi'), findsOneWidget);
    });

    testWidgets('nút bấm có chiều cao tối thiểu 48dp', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(message: 'Lỗi', onRetry: () {}),
          ),
        ),
      );

      final Finder button = find.byType(FilledButton);
      expect(button, findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    });
  });

  group('ErrorView', () {
    testWidgets('hiển thị thông điệp lỗi và gọi onRetry', (
      WidgetTester tester,
    ) async {
      int retryCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(
              message: 'Không thể tải dữ liệu',
              onRetry: () => retryCount++,
            ),
          ),
        ),
      );

      expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      expect(retryCount, 1);
    });

    testWidgets('ẩn nút thử lại khi không có onRetry', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ErrorView(message: 'Lỗi')),
        ),
      );

      expect(find.byType(FilledButton), findsNothing);
    });
  });

  group('EmptyView', () {
    testWidgets('hiển thị thông điệp và gọi onAction', (
      WidgetTester tester,
    ) async {
      int actionCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyView(
              message: 'Chưa có câu sai nào',
              actionLabel: 'Về trang chủ',
              onAction: () => actionCount++,
            ),
          ),
        ),
      );

      expect(find.text('Chưa có câu sai nào'), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      expect(actionCount, 1);
    });
  });
}
