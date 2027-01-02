import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/assets.gen.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/cubits/onboarding/onboarding_cubit.dart';
import 'package:sangh/presentation/screens/onboarding/widgets/adult_checkbox.dart';
import 'package:sangh/presentation/screens/onboarding/widgets/preview_card.dart';
import 'package:sangh/presentation/screens/widgets/button_spinner.dart';
import 'package:sangh/presentation/screens/widgets/change_email_button.dart';
import 'package:sangh/presentation/screens/widgets/error_line.dart';
import 'package:sangh/presentation/screens/widgets/form_page.dart';
import 'package:sangh/presentation/utils/error_text.dart';
import 'package:sangh/presentation/utils/keyboard.dart';

class DetailsForm extends StatefulWidget {
  const DetailsForm({required this.form, super.key});

  final OnboardingForm form;

  @override
  State<DetailsForm> createState() => _DetailsFormState();
}

class _DetailsFormState extends State<DetailsForm> {
  // Filled with what the account has already.
  late final _name = TextEditingController(text: widget.form.name);
  late final _handle = TextEditingController(text: widget.form.handle);

  final _nameField = GlobalKey();
  final _handleField = GlobalKey();

  void _save() {
    closeKeyboard();
    context.read<OnboardingCubit>().save();
  }

  /// A field that the server refused may be scrolled out of view.
  @override
  void didUpdateWidget(DetailsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final form = widget.form;
    final saved = oldWidget.form.saving && !form.saving;
    if (!saved || !(form.nameRefused || _handleIsWrong)) return;
    final field = form.nameRefused ? _nameField : _handleField;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        field.currentContext!,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final cubit = context.read<OnboardingCubit>();
    final form = widget.form;
    return FormPage(
      children: [
        const SizedBox(height: 40),
        Semantics(
          header: true,
          child: Text(l10n.detailsTitle, style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: 8),
        Text(l10n.detailsBody, style: TextStyle(color: muted)),
        const SizedBox(height: 28),
        _LabeledField(
          key: _nameField,
          label: l10n.nameLabel,
          note: _nameNote(l10n),
          isError: form.nameTooLong || form.nameRefused,
          field: TextField(
            controller: _name,
            readOnly: form.busy,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            scrollPadding: FormPage.fieldScrollPadding,
            decoration: InputDecoration(hintText: l10n.nameHint),
            onChanged: cubit.nameChanged,
          ),
        ),
        const SizedBox(height: 18),
        _LabeledField(
          key: _handleField,
          label: l10n.handleLabel,
          note: _handleNote(l10n),
          isError: _handleIsWrong,
          field: TextField(
            controller: _handle,
            readOnly: form.busy,
            // Keeps the keyboard from suggesting and changing words.
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            inputFormatters: [
              HandleFormatter(),
              LengthLimitingTextInputFormatter(20),
            ],
            scrollPadding: FormPage.fieldScrollPadding,
            decoration: InputDecoration(
              hintText: l10n.handleHint,
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 18, right: 2),
                child: Text(
                  '@',
                  style: theme.textTheme.bodyLarge?.copyWith(color: muted),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(),
              suffixIcon: _handleIcon(l10n),
              enabledBorder: _handleIsWrong
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: theme.colorScheme.onSurface,
                      ),
                    )
                  : null,
            ),
            onChanged: cubit.handleChanged,
          ),
        ),
        const SizedBox(height: 22),
        PreviewCard(name: form.name, handle: form.handle),
        const SizedBox(height: 8),
        AdultCheckbox(
          value: form.adult,
          onChanged: form.busy ? null : cubit.adultChanged,
        ),
        const SizedBox(height: 24),
        const Spacer(),
        // Not a snackbar, which would cover the button.
        if (form.error case final error?)
          ErrorLine(errorText(l10n, error))
        else
          Text(
            l10n.detailsNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: form.canContinue ? _save : null,
          child: form.saving
              ? ButtonSpinner(label: l10n.detailsSaving)
              : Text(l10n.detailsContinue),
        ),
        // Far enough from Continue not to be tapped by mistake.
        const SizedBox(height: 12),
        ChangeEmailButton(
          onPressed: form.leaving ? null : cubit.useDifferentEmail,
        ),
      ],
    );
  }

  String _nameNote(AppLocalizations l10n) {
    final form = widget.form;
    if (form.nameTooLong) return l10n.nameTooLong(OnboardingForm.maxName);
    if (form.nameRefused) return l10n.nameRefused;
    return form.name.trim().isEmpty ? l10n.nameMissing : l10n.nameNote;
  }

  bool get _handleIsWrong => switch (widget.form.handleStatus) {
    HandleStatus.empty ||
    HandleStatus.checking ||
    HandleStatus.available => false,
    _ => true,
  };

  String _handleNote(AppLocalizations l10n) {
    final form = widget.form;
    return switch (form.handleStatus) {
      HandleStatus.empty || HandleStatus.invalid => l10n.handleRules,
      HandleStatus.tooShort => l10n.handleTooShort,
      HandleStatus.wrongCharacter => l10n.handleWrongCharacter,
      HandleStatus.wrongDots => l10n.handleWrongDots,
      HandleStatus.checking => l10n.handleChecking,
      HandleStatus.available => l10n.handleAvailable(form.handle),
      HandleStatus.taken => l10n.handleTaken(form.handle),
      HandleStatus.checkFailed => errorText(l10n, form.handleError!),
    };
  }

  Widget? _handleIcon(AppLocalizations l10n) =>
      switch (widget.form.handleStatus) {
        // The text under the field says it too.
        HandleStatus.available => Padding(
          padding: const EdgeInsets.all(14),
          child: Assets.icons.check.svg(
            width: 20,
            height: 20,
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.onSurface,
              BlendMode.srcIn,
            ),
          ),
        ),
        HandleStatus.checkFailed => IconButton(
          onPressed: context.read<OnboardingCubit>().checkAgain,
          tooltip: l10n.handleCheckAgain,
          icon: const Icon(Icons.refresh_rounded),
        ),
        _ => null,
      };
}

/// A field with its label above, and below it a hint or what is wrong.
class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.note,
    required this.isError,
    required this.field,
    super.key,
  });

  final String label;
  final String note;
  final bool isError;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text(label, style: theme.textTheme.titleSmall)),
        const SizedBox(height: 8),
        Semantics(label: label, child: field),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            liveRegion: true,
            child: Text(
              note,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isError
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Lowercase as typed, and without spaces. Other wrong characters stay, and the
/// text under the field explains them.
@visibleForTesting
class HandleFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String clean(String text) =>
        text.replaceAll(RegExp(r'\s'), '').toLowerCase();

    final cursor = newValue.selection.end;
    final before = cursor < 0
        ? newValue.text
        : newValue.text.substring(0, cursor);
    return TextEditingValue(
      text: clean(newValue.text),
      selection: TextSelection.collapsed(offset: clean(before).length),
    );
  }
}
