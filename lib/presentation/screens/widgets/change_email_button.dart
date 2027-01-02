import 'package:material_ui/material_ui.dart';
import 'package:sangh/l10n/app_localizations.dart';

/// The quiet way back to the email field, at the bottom of a form.
class ChangeEmailButton extends StatelessWidget {
  const ChangeEmailButton({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.onSurfaceVariant,
        textStyle: theme.textTheme.titleSmall,
        minimumSize: const Size(0, 48),
      ),
      child: Text(
        AppLocalizations.of(context).changeEmail,
        textAlign: TextAlign.center,
      ),
    );
  }
}
