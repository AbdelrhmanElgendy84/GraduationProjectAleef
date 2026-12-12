import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";

import "package:aleef_app/main.dart";

void main() {
  testWidgets("AleefApp renders splash on boot", (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AleefApp()));
    await tester.pump();
    expect(find.text("Aleef"), findsOneWidget);
  });
}
