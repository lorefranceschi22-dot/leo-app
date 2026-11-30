import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../../widgets/empty_state.dart';

class DiarioScreen extends StatelessWidget {
  const DiarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.diarioTitle)),
      body: EmptyState(
        icon: Icons.event_note_rounded,
        message: l.diarioEmpty,
        color: LeoColors.coral,
      ),
    );
  }
}
