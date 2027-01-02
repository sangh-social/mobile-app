import 'dart:async';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/l10n/app_localizations.dart';

/// Counts down to [resendAt], and then works. It follows the clock, so the time is
/// still right after a visit to the email app.
class ResendButton extends StatefulWidget {
  const ResendButton({
    required this.resendAt,
    required this.onPressed,
    super.key,
  });

  final DateTime resendAt;

  /// Null while something else is going on.
  final VoidCallback? onPressed;

  @override
  State<ResendButton> createState() => _ResendButtonState();
}

class _ResendButtonState extends State<ResendButton> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final wait = widget.resendAt.difference(clock.now());
    final waiting = wait > Duration.zero;
    return OutlinedButton(
      onPressed: waiting ? null : widget.onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: waiting ? null : colors.surface,
        foregroundColor: colors.onSurface,
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontWeight: FontWeight.w500),
      ),
      child: Text(
        waiting ? l10n.codeResendIn(_format(wait)) : l10n.codeResend,
        textAlign: TextAlign.center,
      ),
    );
  }

  /// As `0:30`, rounded up so that it never shows `0:00`.
  static String _format(Duration wait) {
    final seconds = (wait.inMilliseconds / 1000).ceil();
    return '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
  }
}
