import 'package:flutter/material.dart';

class DesktopShellPage extends StatelessWidget {
  const DesktopShellPage({super.key});

  static const appVersion = 'v0.1.0';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Spacer(),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'OpenMD Reader',
                        textAlign: TextAlign.center,
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'A reading-first Markdown viewer',
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium?.copyWith(
                          color: const Color(0xFF59615D),
                        ),
                      ),
                      const SizedBox(height: 32),
                      FilledButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Open Markdown File'),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Text(
                appVersion,
                style: textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF68716C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
