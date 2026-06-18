# Security Policy

## Supported Versions

OpenMD Reader is currently in early development. Security fixes are handled on the latest `master` branch until the project starts publishing stable releases.

## Reporting a Vulnerability

Please do not open a public issue for sensitive security reports.

For now, report vulnerabilities by opening a private GitHub security advisory if available, or contact the maintainer through the GitHub repository owner profile.

When reporting, please include:

- A clear description of the issue
- Steps to reproduce
- Affected files or features
- Potential impact
- Suggested fix, if known

## Security Scope

OpenMD Reader renders local Markdown files through a WebView-based renderer. Security-sensitive areas include:

- Raw HTML sanitization
- Mermaid rendering security settings
- Local file links and images
- WebView permissions
- External link behavior

The renderer should not require network access for core local-file rendering.
