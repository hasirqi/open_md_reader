import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_md_reader/src/features/markdown_reader/domain/opened_markdown_document.dart';
import 'package:open_md_reader/src/features/markdown_reader/presentation/markdown_rendering_engine.dart';
import 'package:webview_windows/webview_windows.dart';

class WebViewMarkdownRenderingEngine implements MarkdownRenderingEngine {
  const WebViewMarkdownRenderingEngine();

  @override
  String get id => 'webview2-prototype';

  @override
  String get label => 'WebView2 prototype';

  @override
  Widget buildDocument(BuildContext context, OpenedMarkdownDocument document) {
    return WebViewMarkdownDocument(document: document);
  }
}

class WebViewMarkdownDocument extends StatefulWidget {
  const WebViewMarkdownDocument({super.key, required this.document});

  final OpenedMarkdownDocument document;

  @override
  State<WebViewMarkdownDocument> createState() =>
      _WebViewMarkdownDocumentState();
}

class _WebViewMarkdownDocumentState extends State<WebViewMarkdownDocument> {
  final WebviewController _controller = WebviewController();
  final MarkdownWebViewPageWriter _pageWriter =
      const MarkdownWebViewPageWriter();

  bool _isReady = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void didUpdateWidget(WebViewMarkdownDocument oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.document.filePath != widget.document.filePath ||
        oldWidget.document.content != widget.document.content) {
      _loadDocument();
    }
  }

  Future<void> _initialize() async {
    try {
      await _controller.initialize();
      await _controller.setPopupWindowPolicy(WebviewPopupWindowPolicy.deny);
      await _controller.setBackgroundColor(const Color(0xFFF4F4F2));
      await _loadDocument();

      if (mounted) {
        setState(() {
          _isReady = true;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'WebView2 renderer failed to start: $error';
        });
      }
    }
  }

  Future<void> _loadDocument() async {
    final pageUri = await _pageWriter.write(widget.document);
    await _controller.loadUrl(pageUri.toString());
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return _WebViewRendererError(message: _errorMessage!);
    }

    return Stack(
      children: [
        if (_isReady) Webview(_controller) else const SizedBox.expand(),
        if (!_isReady) const Center(child: CircularProgressIndicator()),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class MarkdownWebViewPageWriter {
  const MarkdownWebViewPageWriter();

  Future<Uri> write(OpenedMarkdownDocument document) async {
    final directory = await _rendererDirectory();
    final css = await rootBundle.loadString(
      'assets/markdown_renderer/renderer.css',
    );
    final js = await rootBundle.loadString(
      'assets/markdown_renderer/renderer.bundle.js',
    );

    await File(
      '${directory.path}${Platform.pathSeparator}renderer.css',
    ).writeAsString(css, flush: true);
    await File(
      '${directory.path}${Platform.pathSeparator}renderer.bundle.js',
    ).writeAsString(js, flush: true);

    final payload = jsonEncode({
      'fileName': document.fileName,
      'filePath': document.filePath,
      'markdown': document.content,
    }).replaceAll('</', '<\\/');

    final html = _buildHtml(payload);
    final pageFile = File(
      '${directory.path}${Platform.pathSeparator}current-document.html',
    );
    await pageFile.writeAsString(html, flush: true);

    return pageFile.uri;
  }

  Future<Directory> _rendererDirectory() async {
    final directory = Directory(
      '${Directory.systemTemp.path}${Platform.pathSeparator}open_md_reader_renderer',
    );

    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  String _buildHtml(String payload) {
    return '''
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data: file: https:; style-src 'self' 'unsafe-inline' file:; script-src 'self' 'unsafe-inline' file:; font-src data:; connect-src 'none';">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>OpenMD Reader</title>
    <link rel="stylesheet" href="renderer.css">
  </head>
  <body>
    <main class="reader-shell">
      <header class="document-header">
        <div class="document-kicker">OpenMD Reader WebView2 Prototype</div>
        <h1 id="document-title">Markdown Document</h1>
      </header>
      <article id="document-root" class="markdown-body"></article>
    </main>
    <script>
      window.__OPEN_MD_PAYLOAD__ = $payload;
    </script>
    <script src="renderer.bundle.js"></script>
  </body>
</html>
''';
  }
}

class _WebViewRendererError extends StatelessWidget {
  const _WebViewRendererError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4F4),
            border: Border.all(color: const Color(0xFFE4B5B5)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF8A2525),
                height: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
