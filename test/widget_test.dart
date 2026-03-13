import 'package:flutter_test/flutter_test.dart';
import 'package:spiderquiz/main.dart';

void main() {
  testWidgets('SpiderQuiz app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SpiderQuizApp());
    expect(find.text('SpiderQuiz'), findsOneWidget);
  });
}