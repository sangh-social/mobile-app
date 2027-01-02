import 'package:material_ui/material_ui.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/utils/initials.dart';

/// How the user's name and username will look to others.
class PreviewCard extends StatelessWidget {
  const PreviewCard({required this.name, required this.handle, super.key});

  final String name;
  final String handle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final shownName = name.trim().isEmpty ? l10n.nameLabel : name.trim();
    final shownHandle = handle.isEmpty ? l10n.handleHint : handle;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.outline),
        ),
        child: Row(
          spacing: 12,
          children: [
            ExcludeSemantics(
              child: CircleAvatar(
                radius: 22,
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                // The circle does not grow with the text.
                child: Text(
                  initialsOf(name),
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.previewTitle,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    shownName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge,
                  ),
                  Text(
                    '@$shownHandle',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
