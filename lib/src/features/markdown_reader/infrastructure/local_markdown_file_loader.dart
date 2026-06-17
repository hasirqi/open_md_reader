import 'dart:io';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:open_md_reader/src/features/markdown_reader/application/markdown_document_loader.dart';
import 'package:open_md_reader/src/features/markdown_reader/domain/opened_markdown_document.dart';
import 'package:path/path.dart' as p;
import 'package:win32/win32.dart';

class LocalMarkdownFileLoader implements MarkdownDocumentLoader {
  const LocalMarkdownFileLoader();

  @override
  Future<OpenedMarkdownDocument?> pickAndLoad() async {
    final selectedPath = _pickMarkdownFilePath();
    if (selectedPath == null) {
      return null;
    }

    final file = File(selectedPath);
    final content = await file.readAsString();

    return OpenedMarkdownDocument(
      fileName: p.basename(selectedPath),
      filePath: selectedPath,
      content: content,
    );
  }

  String? _pickMarkdownFilePath() {
    if (!Platform.isWindows) {
      throw UnsupportedError(
        'Local file picking is only implemented on Windows.',
      );
    }

    const maxPathLength = 32768;
    final openFileName = calloc<OPENFILENAME>();
    final filePathBuffer = calloc<Uint16>(maxPathLength);
    final filter =
        'Markdown files (*.md;*.markdown)\x00*.md;*.markdown\x00'
                'All files (*.*)\x00*.*\x00'
                '\x00'
            .toNativeUtf16();
    final title = 'Open Markdown File'.toNativeUtf16();
    final defaultExtension = 'md'.toNativeUtf16();

    try {
      openFileName.ref
        ..lStructSize = sizeOf<OPENFILENAME>()
        ..hwndOwner = 0
        ..lpstrFilter = filter
        ..lpstrFile = filePathBuffer.cast<Utf16>()
        ..nMaxFile = maxPathLength
        ..lpstrTitle = title
        ..Flags =
            OFN_EXPLORER |
            OFN_FILEMUSTEXIST |
            OFN_PATHMUSTEXIST |
            OFN_NOCHANGEDIR
        ..lpstrDefExt = defaultExtension;

      final didSelectFile = GetOpenFileName(openFileName) != 0;
      if (!didSelectFile) {
        return null;
      }

      return filePathBuffer.cast<Utf16>().toDartString();
    } finally {
      calloc.free(defaultExtension);
      calloc.free(title);
      calloc.free(filter);
      calloc.free(filePathBuffer);
      calloc.free(openFileName);
    }
  }
}
