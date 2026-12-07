import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/features/focus/presentation/focus_page.dart';

void main() {
  testWidgets('Focus page shows the session length', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FocusPage()));

    expect(find.text(FocusPage.sessionLengthLabel), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
  });
}
