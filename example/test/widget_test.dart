import 'package:flutter_test/flutter_test.dart';
import 'package:mcq_engine_example/app.dart';

void main() {
  testWidgets('home screen renders demo entry point', (WidgetTester tester) async {
    await tester.pumpWidget(const McqEngineExampleApp());

    expect(find.text('mcq_engine'), findsOneWidget);
    expect(find.text('Start quiz'), findsOneWidget);
  });
}
