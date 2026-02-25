import 'package:flutter_test/flutter_test.dart';

import 'package:online_shopping/main.dart';

void main() {
  testWidgets('Product list screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const OnlineShoppingApp());
    expect(find.text('Products'), findsOneWidget);
  });
}
