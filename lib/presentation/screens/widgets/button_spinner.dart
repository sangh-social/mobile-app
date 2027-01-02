import 'package:material_ui/material_ui.dart';

/// Takes the place of a button's text while it works.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({required this.label, super.key});

  /// Read out by screen readers.
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 20,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      color: Theme.of(context).colorScheme.onPrimary,
      semanticsLabel: label,
    ),
  );
}
