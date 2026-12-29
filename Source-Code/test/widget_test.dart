import 'package:flutter_test/flutter_test.dart';
import 'package:comparex/main.dart';

void main() {
  testWidgets('Welcome opens 5-tab bottom navigation shell', (WidgetTester tester) async {
    await tester.pumpWidget(const CompareXApp());

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Schemes'), findsOneWidget);
    expect(find.text('Compare'), findsWidgets);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Schemes'));
    await tester.pumpAndSettle();
    expect(find.text('All Government Schemes'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Schemes'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Citizen Profile'), findsOneWidget);
  });
}
