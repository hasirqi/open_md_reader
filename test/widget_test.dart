import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_md_reader/src/features/desktop_shell/presentation/desktop_shell_page.dart';
import 'package:open_md_reader/src/features/markdown_reader/application/markdown_document_loader.dart';
import 'package:open_md_reader/src/features/markdown_reader/domain/opened_markdown_document.dart';

void main() {
  testWidgets('shows the OpenMD Reader welcome shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DesktopShellPage(
          markdownDocumentLoader: _EmptyMarkdownDocumentLoader(),
        ),
      ),
    );

    expect(find.text('OpenMD Reader'), findsOneWidget);
    expect(find.text('A reading-first Markdown viewer'), findsOneWidget);
    expect(find.text('Open Markdown File'), findsOneWidget);
    expect(find.text('v0.1.0'), findsOneWidget);
  });
}

class _EmptyMarkdownDocumentLoader implements MarkdownDocumentLoader {
  const _EmptyMarkdownDocumentLoader();

  @override
  Future<OpenedMarkdownDocument?> pickAndLoad() async {
    return null;
  }
}
