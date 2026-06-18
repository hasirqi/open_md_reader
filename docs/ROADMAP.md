# Roadmap

## 1. Windows MVP

- Initialize Flutter Windows desktop app.
- Build the desktop shell and welcome page.
- Add local Markdown file opening.
- Add first Markdown rendering implementation.
- Support core Markdown elements.
- Add basic error states.
- Add startup and rendering tests.

## 2. Advanced Markdown Reading Engine

- Research mainstream Markdown rendering engines and define the target architecture.
- Introduce a rendering-engine abstraction.
- Prototype WebView2-based rendering on Windows.
- Render Mermaid diagrams as diagrams, not source blocks.
- Improve typography and spacing for long-form reading.
- Strengthen table rendering.
- Improve fenced code block rendering.
- Support image sizing and loading states.
- Improve link behavior.
- Add document outline navigation.
- Add rendering tests for complex Markdown samples.

## 3. macOS Support

- Enable macOS desktop target.
- Validate file opening behavior on macOS.
- Adjust platform-specific window and menu behavior.
- Verify rendering parity with Windows.

## 4. Android Support

- Add Android target after desktop reading quality is stable.
- Design mobile reading layout separately.
- Validate file access and permissions.
- Optimize touch scrolling and small-screen readability.

## 5. iOS Support

- Add iOS target after Android and desktop foundations are stable.
- Validate iOS file access workflows.
- Tune reading layout for iPhone and iPad.
- Verify rendering parity across supported platforms.
