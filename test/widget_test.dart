import 'package:flutter_test/flutter_test.dart';
import 'package:emowell/main.dart';

void main() {
  testWidgets('App should display splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const EmoWellApp());
    expect(find.text('EMO WELL'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
