import 'package:flutter_test/flutter_test.dart';
import 'package:comparex/main.dart';

void main() {
  testWidgets('CompareX home shell renders navigation tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const CompareXApp());

    expect(find.text('CompareX'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Compare'), findsOneWidget);
    expect(find.text('Eligibility'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
