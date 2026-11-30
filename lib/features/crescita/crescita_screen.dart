import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../../widgets/empty_state.dart';

class CrescitaScreen extends StatelessWidget {
  const CrescitaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.crescitaTitle)),
      body: EmptyState(
        icon: Icons.insights_rounded,
        message: l.crescitaEmpty,
        color: LeoColors.growth,
      ),
    );
  }
}
