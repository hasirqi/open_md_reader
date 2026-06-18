import 'package:flutter/material.dart';
import 'package:open_md_reader/src/features/desktop_shell/presentation/desktop_shell_page.dart';
import 'package:open_md_reader/src/features/markdown_reader/infrastructure/local_markdown_file_loader.dart';
import 'package:open_md_reader/src/features/markdown_reader/presentation/webview_markdown_rendering_engine.dart';

class OpenMdReaderApp extends StatelessWidget {
  const OpenMdReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF246B5A),
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'OpenMD Reader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8F6),
      ),
      home: const DesktopShellPage(
        markdownDocumentLoader: LocalMarkdownFileLoader(),
        renderingEngine: WebViewMarkdownRenderingEngine(),
      ),
    );
  }
}
