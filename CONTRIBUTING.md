# Contributing to OpenMD Reader

Thank you for your interest in OpenMD Reader.

OpenMD Reader is a reading-first Markdown viewer. The project values careful rendering quality, stable local-file workflows, and a calm desktop reading experience.

## Current Focus

- Windows desktop MVP
- WebView2-based Markdown rendering
- GitHub Flavored Markdown compatibility
- Mermaid diagrams
- Code highlighting
- Technical-document reading quality

## Out of Scope for Now

- Markdown editing
- Cloud sync
- Accounts
- AI features
- Plugin systems
- Mobile-first layout work

## Development Setup

Install Flutter with Windows desktop support, then run:

```powershell
flutter config --enable-windows-desktop
flutter pub get
flutter run -d windows
```

The JavaScript renderer lives in `tools/markdown_renderer`:

```powershell
cd tools/markdown_renderer
npm ci
npm run build
```

## Checks Before Opening a PR

Please run:

```powershell
flutter analyze
flutter test
```

If you changed the renderer JavaScript or CSS, also run:

```powershell
cd tools/markdown_renderer
npm run build
```

## Rendering Changes

Rendering changes should be tested against files in `samples/rendering-fixtures/`.

When changing Markdown rendering behavior, include before/after notes or screenshots where useful. The project prefers small, observable improvements over broad rewrites.

## Pull Request Guidelines

- Keep PRs focused.
- Explain user-visible rendering changes.
- Mention any known limitations.
- Do not introduce editing, accounts, sync, AI, or plugin features without prior discussion.
