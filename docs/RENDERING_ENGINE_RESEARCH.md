# Markdown Rendering Engine Research

This document records the first rendering-engine research pass for OpenMD Reader.

The goal is not to build a simple Markdown preview. The goal is to build a top-tier, reading-first Markdown rendering engine for technical documents.

## Current Problem

The initial MVP used `flutter_markdown`, which was useful for validating local file opening and basic Markdown reading. It is not enough for a top-tier reader, and it is no longer the product rendering path.

Observed gaps:

- Mermaid blocks are not rendered as diagrams.
- Code blocks do not have first-class syntax highlighting, copy actions, line handling, or language-aware presentation.
- Tables are usable but not competitive for dense technical documents.
- HTML, local image resolution, heading anchors, table of contents, and link behavior need a more mature rendering pipeline.
- The visual result still feels like a generic preview, not a document-grade technical reader.

## Benchmark Targets

OpenMD Reader should benchmark against these renderer families:

- GitHub README and issue rendering
- VS Code Markdown Preview
- Material for MkDocs technical documentation
- Obsidian / Typora-style document reading
- MarkText and other open-source Markdown desktop tools

## Key Findings

### 1. GitHub uses a specification-first Markdown model

GitHub Flavored Markdown is a formal dialect based on CommonMark. The GFM spec defines headings, tables, task lists, strikethrough, autolinks, raw HTML handling, and parsing behavior.

GitHub's own parser work is centered around `cmark-gfm`, GitHub's fork of `cmark`, and GitHub's markup pipeline decides which renderer to use for different file types.

Implication for OpenMD Reader:

- We should target GFM compatibility as the baseline.
- Rendering should be tested against known GFM examples.
- The engine should separate parsing, transformation, sanitization, and presentation.

References:

- https://github.github.com/gfm/
- https://github.com/github/cmark-gfm
- https://github.com/github/markup

### 2. VS Code and many desktop tools use WebView + markdown-it

VS Code's Markdown Preview uses `markdown-it` under the hood, adds plugins, normalizes links/images, adds heading anchors, tracks source lines, and uses `highlight.js` for code highlighting.

The important lesson is architectural: VS Code does not try to hand-build every Markdown element with native UI widgets. It uses a mature Markdown-to-HTML pipeline and renders the result in a web surface.

Implication for OpenMD Reader:

- A WebView-based reading surface is the pragmatic route for top-tier Markdown rendering.
- We can still keep Flutter for the app shell, file navigation, settings, and native desktop UX.
- The rendering engine should live behind an interface so the MVP Flutter renderer can be replaced.

References:

- https://github.com/microsoft/vscode/blob/main/extensions/markdown-language-features/src/markdownEngine.ts
- https://github.com/markdown-it/markdown-it

### 3. The JS Markdown ecosystem is much stronger than Flutter-native Markdown rendering

The strongest open-source renderer stacks are in JavaScript:

- `markdown-it`: fast, extensible, CommonMark-oriented, plugin-rich.
- `remark`: Markdown processor based on AST and unified plugins.
- `rehype`: HTML processor based on AST and unified plugins.
- `marked`: fast Markdown parser/compiler.

For a product-grade reader, the key is not one parser. It is the ecosystem around the parser: GFM, front matter, heading anchors, syntax highlighting, sanitization, diagrams, math, footnotes, containers, and HTML transforms.

Implication for OpenMD Reader:

- Use a proven JS rendering pipeline inside WebView2 on Windows.
- Prefer a modular AST/HTML pipeline over Flutter widget-by-widget rendering.
- Keep the renderer replaceable.

References:

- https://github.com/markdown-it/markdown-it
- https://github.com/remarkjs/remark
- https://github.com/rehypejs/rehype
- https://github.com/markedjs/marked

### 4. Mermaid is non-negotiable for technical documents

Mermaid is the de facto standard for diagrams inside Markdown-like documentation. GitHub supports Mermaid diagrams in Markdown. Mermaid supports flowcharts, sequence diagrams, class diagrams, state diagrams, ER diagrams, Gantt charts, mind maps, timelines, architecture diagrams, and more.

Mermaid rendering is JavaScript-native. Its own docs recommend controlled initialization and security configuration. Newer integrations should use `mermaid.run`.

Implication for OpenMD Reader:

- Mermaid should render as SVG/HTML diagrams, not as source blocks.
- Failed Mermaid parsing should show a useful error block with source toggle.
- Diagram blocks should support zoom/pan or open-in-large-view later.

References:

- https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams
- https://github.com/mermaid-js/mermaid
- https://mermaid.js.org/intro/
- https://mermaid.js.org/config/usage.html

### 5. Top documentation systems rely on extensions, not bare Markdown

Material for MkDocs shows what mature technical documentation support looks like: admonitions, annotations, code blocks, tabs, data tables, diagrams, footnotes, math, images, lists, and tooltips.

Its ecosystem uses Python Markdown Extensions and PyMdown Extensions such as SuperFences, Highlight, InlineHilite, Tasklist, Details, and Arithmatex.

Implication for OpenMD Reader:

- We should define an explicit feature matrix for technical reading.
- Markdown rendering should support common documentation extensions gradually.
- We should design for extensibility internally, even if we do not expose a plugin system.

References:

- https://squidfunk.github.io/mkdocs-material/setup/extensions/python-markdown-extensions/
- https://squidfunk.github.io/mkdocs-material/reference/diagrams/
- https://facelessuser.github.io/pymdown-extensions/extensions/superfences/

### 6. Security is part of rendering quality

Rendering Markdown to HTML creates a security boundary. GitHub performs post-processing and sanitization after Markdown is converted to HTML. DOMPurify is a mature sanitizer for HTML, SVG, and MathML, and is widely used in browser-based pipelines.

Implication for OpenMD Reader:

- Raw HTML must be sanitized before rendering.
- Mermaid security level must be deliberate.
- Local file image/link handling must avoid unexpected remote or script execution.
- WebView permissions should be locked down.

References:

- https://github.github.com/gfm/
- https://github.com/cure53/DOMPurify
- https://github.com/rehypejs/rehype-sanitize
- https://mermaid.js.org/config/usage.html

### 7. Flutter-native rendering is not the right long-term core

Flutter-native Markdown packages are attractive for simple apps, but top-tier Markdown readers need mature browser-grade layout and JS rendering libraries.

Flutter should own:

- Window and desktop shell
- Native file access
- Reader controls
- Settings
- Search shell
- Theme selection
- Future cross-platform navigation

The rendering surface should likely be:

- Windows MVP: WebView2
- macOS later: WKWebView
- Android later: Android WebView
- iOS later: WKWebView

References:

- https://pub.dev/packages/webview_windows
- https://pub.dev/packages/flutter_inappwebview
- https://pub.dev/packages/webview_flutter

## Recommended Engine Direction

Adopt a hybrid architecture:

```text
Flutter app shell
  -> Markdown document model
  -> Rendering engine interface
  -> HTML rendering pipeline
  -> WebView-based reader surface
```

Recommended first production-grade stack:

```text
Markdown source
  -> markdown-it or unified/remark
  -> GFM plugin support
  -> code highlighting with Shiki or highlight.js
  -> Mermaid rendering
  -> DOMPurify / rehype-sanitize
  -> document CSS theme
  -> WebView2
```

## Candidate JS Stack

Option A: `markdown-it` stack

- `markdown-it`
- `markdown-it-anchor`
- `markdown-it-github-headings`
- `markdown-it-task-lists`
- `markdown-it-container`
- `markdown-it-footnote`
- `highlight.js` or `Shiki`
- `mermaid`
- `DOMPurify`

Pros:

- Close to VS Code style architecture.
- Easy plugin model.
- Fast route to good results.

Cons:

- HTML transform pipeline is less semantically structured than unified.

Option B: unified stack

- `remark-parse`
- `remark-gfm`
- `remark-rehype`
- `rehype-raw`
- `rehype-sanitize`
- `rehype-slug`
- `rehype-autolink-headings`
- `rehype-highlight` or Shiki integration
- Mermaid transform/render step

Pros:

- AST-first and highly composable.
- Better long-term control over transformations.

Cons:

- More implementation complexity.

Recommendation:

- Prototype `markdown-it` first for speed and VS Code parity.
- Re-evaluate unified if we need deeper AST transformations.

## Rendering Quality Bar

The next engine iteration should prove:

- Mermaid renders real diagrams.
- Tables are readable at dense technical-document sizes.
- Code blocks have syntax highlighting and copy affordance.
- Local images resolve correctly relative to the opened Markdown file.
- Headings have stable anchors and optional outline.
- Links are handled safely.
- Raw HTML is sanitized.
- Typography is tuned for Japanese and English mixed technical documents.
- Large documents scroll smoothly.

## Immediate Next Steps

1. Build a small `docs/rendering-fixtures/` corpus with real-world Markdown samples.
2. Add visual benchmark screenshots from GitHub, VS Code, Material for MkDocs, and our app.
3. Prototype a WebView2 rendering surface behind a `MarkdownRenderer` interface.
4. Bundle a local HTML renderer with JS dependencies.
5. Render Mermaid inside WebView.
6. Add visual regression tests for the fixture corpus.

## Decision

`flutter_markdown` was removed after the WebView2 prototype became viable.

For OpenMD Reader to become a top-tier Markdown reader, the core rendering engine should move to a WebView-based, HTML/CSS/JavaScript rendering pipeline inspired by GitHub, VS Code, and Material for MkDocs.
