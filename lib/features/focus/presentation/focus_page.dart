import 'package:material_ui/material_ui.dart';

/// Placeholder focus timer. Session timing arrives in a later phase.
class FocusPage extends StatelessWidget {
  const FocusPage({super.key});

  static const sessionLengthLabel = '25:00';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Focus')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              sessionLengthLabel,
              style: theme.textTheme.displayLarge,
            ),
            const SizedBox(height: 12),
            Text(
              'Focus sessions start here.',
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
