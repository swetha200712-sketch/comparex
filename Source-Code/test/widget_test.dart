import 'package:flutter_test/flutter_test.dart';
import 'package:comparex/main.dart';

void main() {
  testWidgets('Welcome screen displays CompareX and opens home shell', (WidgetTester tester) async {
    await tester.pumpWidget(const CompareXApp());

    expect(find.text('CompareX'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Compare'), findsOneWidget);
    expect(find.text('Eligibility'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
