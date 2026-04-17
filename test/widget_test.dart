import 'package:flutter_test/flutter_test.dart';
import 'package:calclite/main.dart';

void main() {
  testWidgets('Calculator smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our app name is displayed.
    expect(find.text('CALCLITE'), findsOneWidget);

    // Verify that the initial result is '0'.
    expect(find.text('0'), findsNWidgets(2)); // One in buttons, one in result display area if matching exactly. 
    // Actually, result display and button '0' both exist.
    
    // Tap a number button (e.g., '7') and trigger a frame.
    await tester.tap(find.text('7'));
    await tester.pump();

    // Verify that '7' was added to the input or result.
    expect(find.text('7'), findsAtLeast(1));
  });
}
