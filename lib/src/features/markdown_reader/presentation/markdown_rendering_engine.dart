import 'package:flutter/widgets.dart';
import 'package:open_md_reader/src/features/markdown_reader/domain/opened_markdown_document.dart';

abstract interface class MarkdownRenderingEngine {
  String get id;

  String get label;

  Widget buildDocument(BuildContext context, OpenedMarkdownDocument document);
}
