import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/gen/assets.gen.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/cubits/sign_in/code_cubit.dart';
import 'package:sangh/presentation/screens/sign_in/widgets/code_field.dart';
import 'package:sangh/presentation/screens/sign_in/widgets/resend_button.dart';
import 'package:sangh/presentation/screens/widgets/error_line.dart';
import 'package:sangh/presentation/screens/widgets/form_page.dart';
import 'package:sangh/presentation/utils/error_text.dart';

/// Second step of signing in. It continues by itself after the sixth digit.
class CodeScreen extends StatefulWidget {
  const CodeScreen({super.key});

  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _verify() => context.read<CodeCubit>().verify(_code.text);

  void _onEdited(String code) {
    context.read<CodeCubit>().edited();
    if (code.length == CodeField.length) _verify();
  }

  Future<void> _resend() async {
    final cubit = context.read<CodeCubit>();
    await cubit.resend();
    // The old code no longer works.
    if (mounted && cubit.state is CodeEntry) _code.clear();
  }

  void _onChange(BuildContext context, CodeState state) {
    final l10n = AppLocalizations.of(context);
    final message = switch (state) {
      CodeResendFailed(:final error) => sendCodeErrorText(l10n, error),
      // It stays while the router opens the next screen.
      CodeAccepted(restored: true) => l10n.welcomeBack,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = TextStyle(color: colors.onSurfaceVariant);
    return BlocConsumer<CodeCubit, CodeState>(
      listener: _onChange,
      builder: (context, state) {
        final checking = state is CodeChecking || state is CodeAccepted;
        final busy = checking || state is CodeResending;
        return FormPage(
          children: [
            const SizedBox(height: 56),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Assets.icons.mail.svg(
                  width: 34,
                  height: 34,
                  colorFilter: ColorFilter.mode(
                    colors.onPrimaryContainer,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Semantics(
              header: true,
              child: Text(l10n.codeTitle, style: theme.textTheme.headlineLarge),
            ),
            const SizedBox(height: 10),
            _SentTo(email: context.read<CodeCubit>().email, style: muted),
            const SizedBox(height: 28),
            CodeField(
              controller: _code,
              wrong: state is CodeWrong,
              readOnly: busy,
              onChanged: _onEdited,
            ),
            const SizedBox(height: 10),
            switch (state) {
              CodeWrong() => ErrorLine(l10n.codeWrong),
              CodeFailed(:final error) => _CheckFailed(
                error: error,
                onRetry: _verify,
              ),
              _ => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Semantics(
                  liveRegion: checking,
                  child: Text(
                    checking ? l10n.codeChecking : l10n.codeNote,
                    style: theme.textTheme.bodySmall?.merge(muted),
                  ),
                ),
              ),
            },
            const SizedBox(height: 28),
            ResendButton(
              resendAt: state.resendAt,
              onPressed: busy ? null : _resend,
            ),
            const SizedBox(height: 24),
            const Spacer(),
            TextButton(
              onPressed: checking ? null : () => context.pop(),
              style: TextButton.styleFrom(
                foregroundColor: colors.onSurfaceVariant,
                textStyle: theme.textTheme.titleSmall,
                minimumSize: const Size(0, 48),
              ),
              child: Text(l10n.codeChangeEmail, textAlign: TextAlign.center),
            ),
          ],
        );
      },
    );
  }
}

/// The sentence with the address in it, which stands out.
class _SentTo extends StatelessWidget {
  const _SentTo({required this.email, required this.style});

  final String email;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final sentence = AppLocalizations.of(context).codeBody(email);
    final start = sentence.indexOf(email);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: sentence.substring(0, start)),
          TextSpan(
            text: email,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(text: sentence.substring(start + email.length)),
        ],
      ),
    );
  }
}

/// The code may be right, so the user can send it again without typing it again.
class _CheckFailed extends StatelessWidget {
  const _CheckFailed({required this.error, required this.onRetry});

  final AppError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (error.code == 'account_suspended') {
      return ErrorLine(l10n.accountSuspended);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ErrorLine(errorText(l10n, error)),
        TextButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
      ],
    );
  }
}
