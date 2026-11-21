/// Widget test khởi động ứng dụng và kiểm tra trang chủ hiển thị.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bilingual_quiz_app/app.dart';

import 'helpers/test_setup.dart';

void main() {
  setUp(setupSharedPreferencesMock);

  testWidgets('Trang chủ hiển thị tiêu đề ứng dụng', (WidgetTester tester) async {
    await tester.pumpWidget(const BilingualQuizApp());
    await tester.pump();

    expect(find.text('Flutter Quizizz'), findsWidgets);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
