import 'package:flutter_test/flutter_test.dart';
import 'package:tinyminds/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TinyMindsApp());
    await tester.pumpAndSettle();
    expect(find.byType(TinyMindsApp), findsOneWidget);
  });
}
