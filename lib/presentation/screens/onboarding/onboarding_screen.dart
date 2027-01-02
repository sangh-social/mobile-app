import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/cubits/onboarding/onboarding_cubit.dart';
import 'package:sangh/presentation/screens/onboarding/widgets/details_form.dart';
import 'package:sangh/presentation/utils/error_text.dart';

/// Asks for what an account needs: name, username and age, all on one screen.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listener: (context, state) {
        if (state case OnboardingForm(:final error?)) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(errorText(l10n, error))));
        }
      },
      builder: (context, state) => switch (state) {
        OnboardingLoading() => Scaffold(
          body: Center(
            child: CircularProgressIndicator(semanticsLabel: l10n.loading),
          ),
        ),
        OnboardingLoadFailed(:final error) => _LoadFailed(error: error),
        final OnboardingForm form => DetailsForm(form: form),
      },
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.error});

  final AppError error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              spacing: 20,
              children: [
                Text(errorText(l10n, error), textAlign: TextAlign.center),
                FilledButton(
                  onPressed: () => context.read<OnboardingCubit>().load(),
                  child: Text(l10n.tryAgain),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
