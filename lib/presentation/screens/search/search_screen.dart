import 'package:material_ui/material_ui.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/screens/widgets/tab_page.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      TabPage(title: AppLocalizations.of(context).tabSearch);
}
