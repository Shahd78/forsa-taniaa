






import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('app loads onboarding screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SecondChanceApp());

    expect(find.text('Welcome to Second Chance!'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });
}
