import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/ui/screens/exam_room_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/tutor_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      LocalStoreKeys.appRole: 'student',
      LocalStoreKeys.examRooms: '[]',
    });
  });

  testWidgets('exam room page builds with app Material UI localizations', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExamRoomScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Phòng thi'), findsOneWidget);
    expect(find.text('Tham gia phòng thi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AI tutor page builds with app Material UI localizations', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TutorScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Gia sư AI'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
