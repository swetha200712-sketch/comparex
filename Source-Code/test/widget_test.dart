import 'package:flutter_test/flutter_test.dart';
import 'package:comparex/main.dart';

void main() {
  testWidgets('Welcome screen opens Home screen with key sections', (WidgetTester tester) async {
    await tester.pumpWidget(const CompareXApp());

    expect(find.text('CompareX'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to CompareX'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Featured Schemes'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Compare'), findsWidgets);
    expect(find.text('Eligibility'), findsWidgets);
    expect(find.text('Guide'), findsOneWidget);
  });
}
