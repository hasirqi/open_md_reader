import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:open_md_reader/src/features/markdown_reader/application/markdown_document_loader.dart';
import 'package:open_md_reader/src/features/markdown_reader/domain/opened_markdown_document.dart';

class DesktopShellPage extends StatefulWidget {
  const DesktopShellPage({super.key, required this.markdownDocumentLoader});

  static const appVersion = 'v0.1.0';

  final MarkdownDocumentLoader markdownDocumentLoader;

  @override
  State<DesktopShellPage> createState() => _DesktopShellPageState();
}

class _DesktopShellPageState extends State<DesktopShellPage> {
  OpenedMarkdownDocument? _document;
  String? _errorMessage;
  bool _isOpening = false;

  Future<void> _openMarkdownFile() async {
    setState(() {
      _isOpening = true;
      _errorMessage = null;
    });

    try {
      final document = await widget.markdownDocumentLoader.pickAndLoad();
      if (!mounted) {
        return;
      }

      if (document != null) {
        setState(() {
          _document = document;
        });
      }
    } on FileSystemException catch (error) {
      _showOpenError('Could not read this file: ${error.message}');
    } on FormatException catch (_) {
      _showOpenError('Could not decode this Markdown file as text.');
    } catch (_) {
      _showOpenError('Could not open this Markdown file.');
    } finally {
      if (mounted) {
        setState(() {
          _isOpening = false;
        });
      }
    }
  }

  void _showOpenError(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      _errorMessage = message;
    });
  }

  void _returnHome() {
    setState(() {
      _document = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final document = _document;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: document == null
            ? _WelcomeView(
                errorMessage: _errorMessage,
                isOpening: _isOpening,
                onOpenFile: _openMarkdownFile,
              )
            : _MarkdownReaderView(
                document: document,
                isOpening: _isOpening,
                onOpenFile: _openMarkdownFile,
                onReturnHome: _returnHome,
              ),
      ),
    );
  }
}

class _WelcomeView extends StatelessWidget {
  const _WelcomeView({
    required this.errorMessage,
    required this.isOpening,
    required this.onOpenFile,
  });

  final String? errorMessage;
  final bool isOpening;
  final VoidCallback onOpenFile;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Spacer(),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'OpenMD Reader',
                    textAlign: TextAlign.center,
                    style: textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'A reading-first Markdown viewer',
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      color: const Color(0xFF59615D),
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: isOpening ? null : onOpenFile,
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      isOpening ? 'Opening...' : 'Open Markdown File',
                    ),
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            DesktopShellPage.appVersion,
            style: textTheme.bodySmall?.copyWith(
              color: const Color(0xFF68716C),
            ),
          ),
        ],
      ),
    );
  }
}

class _MarkdownReaderView extends StatelessWidget {
  const _MarkdownReaderView({
    required this.document,
    required this.isOpening,
    required this.onOpenFile,
    required this.onReturnHome,
  });

  final OpenedMarkdownDocument document;
  final bool isOpening;
  final VoidCallback onOpenFile;
  final VoidCallback onReturnHome;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        _ReaderTopBar(
          fileName: document.fileName,
          isOpening: isOpening,
          onOpenFile: onOpenFile,
          onReturnHome: onReturnHome,
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 40),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE1E5E0)),
                  ),
                  child: Markdown(
                    data: document.content,
                    selectable: true,
                    padding: const EdgeInsets.fromLTRB(48, 44, 48, 56),
                    styleSheet: _readerMarkdownStyle(context, textTheme),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReaderTopBar extends StatelessWidget {
  const _ReaderTopBar({
    required this.fileName,
    required this.isOpening,
    required this.onOpenFile,
    required this.onReturnHome,
  });

  final String fileName;
  final bool isOpening;
  final VoidCallback onOpenFile;
  final VoidCallback onReturnHome;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F8F6),
        border: Border(bottom: BorderSide(color: Color(0xFFDDE3DD))),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back to home',
            onPressed: onReturnHome,
            icon: const Icon(Icons.home_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          OutlinedButton.icon(
            onPressed: isOpening ? null : onOpenFile,
            icon: const Icon(Icons.upload_file),
            label: Text(isOpening ? 'Opening...' : 'Open another file'),
          ),
        ],
      ),
    );
  }
}

MarkdownStyleSheet _readerMarkdownStyle(
  BuildContext context,
  TextTheme textTheme,
) {
  const bodyColor = Color(0xFF242B28);
  const mutedColor = Color(0xFF59615D);

  return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
    p: textTheme.bodyLarge?.copyWith(
      color: bodyColor,
      fontSize: 17,
      height: 1.72,
    ),
    h1: textTheme.headlineLarge?.copyWith(
      color: bodyColor,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    h2: textTheme.headlineMedium?.copyWith(
      color: bodyColor,
      fontWeight: FontWeight.w700,
      height: 1.25,
    ),
    h3: textTheme.titleLarge?.copyWith(
      color: bodyColor,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    blockquote: textTheme.bodyLarge?.copyWith(
      color: mutedColor,
      fontSize: 17,
      height: 1.68,
    ),
    code: textTheme.bodyMedium?.copyWith(
      backgroundColor: const Color(0xFFF1F4F1),
      color: const Color(0xFF1D3F35),
      fontSize: 15,
      height: 1.5,
    ),
    codeblockDecoration: BoxDecoration(
      color: const Color(0xFFF1F4F1),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: const Color(0xFFDCE4DE)),
    ),
    listBullet: textTheme.bodyLarge?.copyWith(
      color: bodyColor,
      fontSize: 17,
      height: 1.72,
    ),
    tableBody: textTheme.bodyMedium?.copyWith(
      color: bodyColor,
      fontSize: 15,
      height: 1.55,
    ),
    tableHead: textTheme.bodyMedium?.copyWith(
      color: bodyColor,
      fontWeight: FontWeight.w700,
      fontSize: 15,
      height: 1.55,
    ),
    horizontalRuleDecoration: const BoxDecoration(
      border: Border(top: BorderSide(color: Color(0xFFDDE3DD))),
    ),
  );
}
