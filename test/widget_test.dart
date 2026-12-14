import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/main/view/main_page.dart';
import 'package:gymtactx/main.dart';

void main() {
  testWidgets('Member preview opens the main page', (WidgetTester tester) async {
    await tester.pumpWidget(const GymtactXApp(demoMode: false));

    expect(find.byType(MainPage), findsOneWidget);
  });
}
