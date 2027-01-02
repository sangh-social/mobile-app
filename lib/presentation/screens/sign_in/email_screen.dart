import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/cubits/sign_in/email_cubit.dart';
import 'package:sangh/presentation/router/app_routes.dart';
import 'package:sangh/presentation/screens/widgets/button_spinner.dart';
import 'package:sangh/presentation/screens/widgets/error_line.dart';
import 'package:sangh/presentation/screens/widgets/form_page.dart';
import 'package:sangh/presentation/utils/error_text.dart';

/// First step of signing in. Task A4 adds the Google and Apple buttons above the
/// email field.
class EmailScreen extends StatefulWidget {
  const EmailScreen({super.key});

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() => context.read<EmailCubit>().send(_email.text);

  void _onChange(BuildContext context, EmailState state) {
    switch (state) {
      case EmailSent(:final email):
        context.go(AppRoutes.code, extra: email);
      case EmailFailed(:final error):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                sendCodeErrorText(AppLocalizations.of(context), error),
              ),
            ),
          );
      case EmailEditing() || EmailInvalid() || EmailSending():
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    return BlocConsumer<EmailCubit, EmailState>(
      listener: _onChange,
      builder: (context, state) {
        final sending = state is EmailSending;
        return FormPage(
          children: [
            const SizedBox(height: 48),
            Semantics(
              header: true,
              child: Text(
                l10n.emailTitle,
                style: theme.textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 10),
            Text(l10n.emailBody, style: muted),
            const SizedBox(height: 36),
            ExcludeSemantics(
              child: Text(l10n.emailLabel, style: theme.textTheme.titleSmall),
            ),
            const SizedBox(height: 8),
            Semantics(
              label: l10n.emailLabel,
              child: TextField(
                controller: _email,
                readOnly: sending,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                scrollPadding: FormPage.fieldScrollPadding,
                decoration: InputDecoration(hintText: l10n.emailHint),
                onChanged: (_) => context.read<EmailCubit>().edited(),
                onSubmitted: (_) => _send(),
              ),
            ),
            if (state is EmailInvalid) ...[
              const SizedBox(height: 8),
              ErrorLine(l10n.emailInvalid),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: sending ? null : _send,
              child: sending
                  ? ButtonSpinner(label: l10n.emailSending)
                  : Text(l10n.emailSend),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.emailNote,
                style: theme.textTheme.bodySmall?.merge(muted),
              ),
            ),
          ],
        );
      },
    );
  }
}
