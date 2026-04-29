import 'package:flutter_test/flutter_test.dart';
import 'package:kinyayang/app/app.dart';

void main() {
  testWidgets('App smoke test — renders without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KinyayangApp());
    expect(find.byType(KinyayangApp), findsOneWidget);
  });
}
