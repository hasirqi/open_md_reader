# OpenMD Reader

OpenMD Reader is an open-source, reading-first Markdown viewer built with Flutter and WebView2.

The project focuses on high-quality Markdown reading rather than editing, note-taking, accounts, sync, AI, or plugins.

## Current Status

OpenMD Reader is in the Windows PC MVP stage.

Current capabilities:

- Open local `.md` and `.markdown` files
- Render Markdown in a WebView2-based reading surface
- Support Mermaid diagrams
- Support code highlighting
- Provide a clean desktop reading shell
- Preserve a local-first workflow

## Project Goal

The goal is to build a polished Markdown reader with a strong reading engine for technical documents.

OpenMD Reader prioritizes:

- Accurate Markdown rendering
- Comfortable long-form reading
- Clear typography
- Stable layout for tables, code blocks, diagrams, images, and links
- Fast local file opening
- A calm desktop reading experience

## Platform Roadmap

- macOS
- Android
- iOS

Windows is the active target today. Mobile layout work is intentionally out of scope until the desktop reading experience is strong.

## Rendering Engine

OpenMD Reader uses a hybrid architecture:

- Flutter owns the desktop shell, file opening, navigation, and native app behavior.
- WebView2 renders the Markdown reading surface.
- The renderer is bundled locally and uses `markdown-it`, Mermaid, `highlight.js`, and DOMPurify.

See:

- `docs/ARCHITECTURE.md`
- `docs/RENDERING_ENGINE_RESEARCH.md`
- `docs/RENDERING_BENCHMARK.md`

## Running From Source

Confirm the local Flutter desktop environment:

```powershell
flutter doctor
flutter config --enable-windows-desktop
flutter devices
```

Install dependencies:

```powershell
flutter pub get
```

Build the local Markdown renderer bundle:

```powershell
cd tools/markdown_renderer
npm ci
npm run build
cd ../..
```

Run the Windows desktop app:

```powershell
flutter run -d windows
```

Run checks:

```powershell
flutter analyze
flutter test
```

## Building a Windows Release

```powershell
flutter build windows --release
```

The built app will be in:

```text
build/windows/x64/runner/Release/
```

Distribute the entire `Release` folder as a zip. Do not distribute only `open_md_reader.exe`, because the app also needs its bundled DLLs and data files.

## Contributing

Contributions are welcome, especially focused improvements to Markdown rendering quality, Windows reading UX, documentation, and tests.

Please read `CONTRIBUTING.md` before opening a pull request.

## Security

Please read `SECURITY.md` for vulnerability reporting guidance.

## License

This project is licensed under the MIT License.
