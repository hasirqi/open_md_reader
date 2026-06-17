import 'package:open_md_reader/src/features/markdown_reader/domain/opened_markdown_document.dart';

abstract interface class MarkdownDocumentLoader {
  Future<OpenedMarkdownDocument?> pickAndLoad();
}
