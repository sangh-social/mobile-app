import 'package:material_ui/material_ui.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/screens/widgets/tab_page.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      TabPage(title: AppLocalizations.of(context).tabNotifications);
}
