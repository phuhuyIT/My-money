import 'package:flutter_test/flutter_test.dart';

import 'package:my_money/main.dart';

void main() {
  testWidgets('MyMoney bootstrap app renders title', (WidgetTester tester) async {
    await tester.pumpWidget(const MyMoneyBootstrapApp());
    expect(find.text('MyMoney'), findsOneWidget);
  });
}
