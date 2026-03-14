import 'package:flutter_test/flutter_test.dart';
import 'package:task_ile_explorer/main.dart';

void main() {
  testWidgets('renders File Explorer app bar', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('File Explorer'), findsOneWidget);
  });
}
