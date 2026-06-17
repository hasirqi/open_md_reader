# OpenMD Reader

OpenMD Reader is an open-source Markdown reader focused on high-quality reading.

## Project Goal

The goal of OpenMD Reader is to build a reading-first Markdown viewer with a strong Markdown rendering engine, polished desktop UX, and reliable local-file workflows.

This project is not trying to become a cloud notes app, account system, AI assistant, editor, or plugin marketplace. Its core value is excellent Markdown reading.

## Current Stage

Windows PC MVP.

## Future Platforms

- macOS
- Android
- iOS

## Core Philosophy

OpenMD Reader is built around a reading-first Markdown rendering engine.

The app should prioritize:

- Accurate Markdown rendering
- Comfortable long-form reading
- Clear typography
- Stable layout for tables, code blocks, images, and links
- Fast local file opening
- A calm desktop reading experience

## How To Run

Confirm the local Flutter desktop environment:

```bash
flutter doctor
flutter config --enable-windows-desktop
flutter devices
```

Install dependencies:

```bash
flutter pub get
```

Run the Windows desktop app:

```bash
flutter run -d windows
```

Run checks:

```bash
flutter analyze
flutter test
```

## License

This project is licensed under the MIT License.
