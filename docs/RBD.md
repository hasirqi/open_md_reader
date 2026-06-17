# Requirements Breakdown Document

This document describes the first requirement breakdown for OpenMD Reader.

## Product Positioning

OpenMD Reader is a local-first Markdown reading app. The first release focuses on Windows PC and validates the reading experience before expanding to other platforms.

## Current Stage

Windows PC MVP.

## In Scope

- Flutter Windows desktop app
- App shell and welcome page
- Local Markdown file opening
- Markdown rendering
- Reading-first typography
- Scrollable document view
- Basic document metadata display
- Error handling for unsupported or unreadable files
- Basic automated tests for app startup and rendering flow

## Out Of Scope

- Markdown editing
- Cloud sync
- Accounts
- AI features
- Plugin system
- Mobile adaptation
- Cross-device state sync

## MVP User Flow

1. User launches OpenMD Reader on Windows.
2. User clicks `Open Markdown File`.
3. User selects a local `.md` or `.markdown` file.
4. App loads the file content.
5. App renders Markdown in a comfortable reading view.
6. User can scroll and read the document.

## MVP Functional Requirements

- The app must start successfully on Windows desktop.
- The home page must show the app name, subtitle, open-file action, and version.
- The app must support opening a local Markdown file.
- The app must render headings, paragraphs, emphasis, links, lists, code blocks, blockquotes, tables, and images.
- The app must show a readable error state when a file cannot be opened.
- The app must keep the reading view stable during window resizing.

## MVP Non-Functional Requirements

- The app should feel fast for common Markdown files.
- The reading layout should prioritize readability over editing density.
- The codebase should keep startup, app composition, and feature pages separated.
- The project should remain open-source friendly with clear docs and tests.

## First Technical Tasks

- Keep `main.dart` limited to app startup.
- Keep `app.dart` responsible for `MaterialApp`.
- Keep the desktop shell in `features/desktop_shell/presentation/`.
- Add a dedicated Markdown reading feature when file loading and rendering begin.
- Add tests for the shell and future Markdown rendering behavior.
