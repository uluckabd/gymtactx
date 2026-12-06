import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/main/view/main_page.dart';
import 'package:gymtactx/main.dart';

void main() {
  testWidgets('GymtactXApp opens the main page', (WidgetTester tester) async {
    await tester.pumpWidget(const GymtactXApp());

    expect(find.byType(MainPage), findsOneWidget);
  });
}
