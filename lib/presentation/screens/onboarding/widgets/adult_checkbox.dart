import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/assets.gen.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/themes/extensions.dart';

/// The whole row works, not only the small box.
class AdultCheckbox extends StatelessWidget {
  const AdultCheckbox({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final bool value;

  /// Null while saving.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final toggle = onChanged == null ? null : () => onChanged!(!value);
    return MergeSemantics(
      child: Semantics(
        checked: value,
        enabled: onChanged != null,
        child: InkWell(
          onTap: toggle,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Row(
                spacing: 12,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: value ? colors.primary : null,
                      borderRadius: BorderRadius.circular(7),
                      // Maroon alone cannot be seen on the dark background.
                      border: Border.all(
                        color: value
                            ? colors.emphasis
                            : colors.onSurfaceVariant,
                        width: 1.5,
                      ),
                    ),
                    child: value
                        ? Assets.icons.check.svg(
                            width: 14,
                            height: 14,
                            colorFilter: ColorFilter.mode(
                              colors.onPrimary,
                              BlendMode.srcIn,
                            ),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).adult,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
