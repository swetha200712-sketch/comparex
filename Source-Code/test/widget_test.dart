import 'package:flutter_test/flutter_test.dart';
import 'package:comparex/main.dart';

void main() {
  testWidgets('Welcome opens 5-tab bottom navigation shell and core screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CompareXApp());

    // Welcome screen
    expect(find.text('CompareX'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // 5-tab navigation labels (Compare and Saved also appear as Home quick actions)
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Schemes'), findsOneWidget);
    expect(find.text('Compare'), findsWidgets);
    expect(find.text('Saved'), findsWidgets);
    expect(find.text('Profile'), findsOneWidget);

    // Navigate to Schemes tab
    await tester.tap(find.text('Schemes'));
    await tester.pumpAndSettle();
    expect(find.text('Government Schemes'), findsOneWidget);
    expect(find.text('Compare Now'), findsOneWidget);

    // Navigate to Compare tab (default 2 selected schemes)
    await tester.tap(find.text('Compare').last);
    await tester.pumpAndSettle();
    expect(find.text('Side-by-Side Comparison'), findsOneWidget);
    expect(find.text('Comparison Results'), findsOneWidget);

    // Navigate to Saved tab
    await tester.tap(find.text('Saved').last);
    await tester.pumpAndSettle();
    expect(find.text('Saved Schemes'), findsOneWidget);

    // Navigate to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Citizen Profile'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
  });
}
