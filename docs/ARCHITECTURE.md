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

## Current Constraints

- Windows desktop is the active target.
- The app is a reader, not an editor.
- Local files are the first data source.
- Accounts, cloud sync, AI, and plugin systems are out of scope.
