import 'package:flutter_test/flutter_test.dart';

import 'package:open_md_reader/src/app/app.dart';

void main() {
  testWidgets('shows the OpenMD Reader shell', (WidgetTester tester) async {
    await tester.pumpWidget(const OpenMdReaderApp());

    expect(find.text('OpenMD Reader'), findsOneWidget);
    expect(find.text('A reading-first Markdown viewer'), findsOneWidget);
    expect(find.text('Open Markdown File'), findsOneWidget);
    expect(find.text('v0.1.0'), findsOneWidget);
  });
}
