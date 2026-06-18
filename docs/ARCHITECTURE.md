# Architecture

OpenMD Reader uses a simple Flutter feature-oriented architecture. The current codebase is intentionally small, but the structure should make future reading-engine work easy to add without crowding `main.dart`.

## Current Structure

```text
lib/
  main.dart
  src/
    app/
      app.dart
    features/
      desktop_shell/
        presentation/
          desktop_shell_page.dart
```

## Responsibilities

- `lib/main.dart` starts the app only.
- `lib/src/app/app.dart` owns `MaterialApp`, app title, theme, and root page wiring.
- `lib/src/features/desktop_shell/presentation/desktop_shell_page.dart` owns the Windows desktop welcome page.
- `test/` owns widget and behavior tests.
- `windows/` contains the generated Flutter Windows runner.

## Planned Feature Areas

Future Markdown reading work should be added as separate feature modules, for example:

```text
lib/src/features/markdown_reader/
  application/
  domain/
  presentation/
```

The intended split is:

- `domain/` for document models and rendering concepts.
- `application/` for loading, parsing, and orchestration logic.
- `presentation/` for Flutter widgets and reading UI.

## Rendering Engine Direction

OpenMD Reader uses a hybrid architecture for Markdown rendering:

- Flutter owns the desktop shell, native file access, settings, and reader controls.
- A rendering-engine interface owns Markdown-to-rendered-document conversion.
- A WebView-based surface renders HTML/CSS/JavaScript output.
- The Markdown pipeline should target GitHub Flavored Markdown compatibility, Mermaid diagrams, syntax highlighting, safe HTML sanitization, local image resolution, heading anchors, and document outline support.

The earlier Flutter-native Markdown renderer has been removed. It was useful for validating the MVP, but it is not the product direction for a top-tier technical reader.

See `docs/RENDERING_ENGINE_RESEARCH.md` for the research basis.

## Current Constraints

- Windows desktop is the active target.
- The app is a reader, not an editor.
- Local files are the first data source.
- Accounts, cloud sync, AI, and plugin systems are out of scope.
