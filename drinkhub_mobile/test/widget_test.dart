
import 'package:flutter_test/flutter_test.dart';
import 'package:drinkhub_mobile/main.dart';

void main() {
  testWidgets('DrinkHub app opens successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DrinkHubApp());

    expect(find.text('POP OPEN'), findsOneWidget);
    expect(find.text('THE FLAVOR'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);
  });
}
