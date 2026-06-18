# Rendering Benchmark

This document defines how OpenMD Reader compares rendering quality against leading Markdown tools.

## Fixture Corpus

Current fixture:

- `samples/rendering-fixtures/technical-change-plan.md`

This file intentionally includes:

- Japanese technical writing
- GitHub Flavored Markdown tables
- Inline code
- Blockquotes
- C fenced code blocks
- Mermaid state diagrams
- Mermaid flowcharts with styled nodes

## Comparison Targets

For every major rendering-engine iteration, compare the same fixture in:

- OpenMD Reader WebView2 prototype
- GitHub Markdown rendering
- VS Code Markdown Preview
- Current competitor screenshots supplied by the user

## Quality Criteria

- Mermaid diagrams render as diagrams.
- Mermaid failures provide actionable errors and preserve source.
- Tables stay readable with dense Japanese technical content.
- Code blocks have syntax highlighting and clear language affordance.
- Mixed Japanese/English typography is comfortable.
- Page width and spacing support long-form technical reading.
- Links and local images are handled safely.
- The renderer does not require network access for core rendering.

## Current Decision

The WebView2 prototype is the target renderer for the next comparison pass.

Historical Flutter renderer screenshots can be kept as evidence of why the project moved away from native widget Markdown rendering, but they are not part of the product renderer path.
