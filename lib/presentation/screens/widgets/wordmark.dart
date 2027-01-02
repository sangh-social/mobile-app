import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/assets.gen.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/themes/extensions.dart';

/// The name of the app, in its own letters. Give a [height] or a [width].
class Wordmark extends StatelessWidget {
  const Wordmark({this.height, this.width, super.key});

  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) => Assets.images.wordmark.svg(
    height: height,
    width: width,
    semanticsLabel: AppLocalizations.of(context).appName,
    colorFilter: ColorFilter.mode(
      Theme.of(context).colorScheme.emphasis,
      BlendMode.srcIn,
    ),
  );
}
