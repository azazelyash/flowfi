import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/main.dart';

void main() {
  testWidgets('FlowfiApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FlowfiApp());
    expect(find.text('Flowfi Initialized'), findsOneWidget);
  });
}
