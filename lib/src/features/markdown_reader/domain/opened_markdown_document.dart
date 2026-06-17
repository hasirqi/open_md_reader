class OpenedMarkdownDocument {
  const OpenedMarkdownDocument({
    required this.fileName,
    required this.filePath,
    required this.content,
  });

  final String fileName;
  final String filePath;
  final String content;
}
