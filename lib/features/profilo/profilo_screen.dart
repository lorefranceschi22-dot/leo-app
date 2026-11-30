import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../../widgets/empty_state.dart';

/// Per ora elenca i bambini salvati; il modulo di inserimento arriva nel
/// passo "Profilo bambino".
class ProfiloScreen extends StatelessWidget {
  const ProfiloScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final repo = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.profiloTitle)),
      body: StreamBuilder<List<Child>>(
        stream: repo.watchChildren(),
        builder: (context, snap) {
          // La lettura locale dura pochi millisecondi: niente spinner, che
          // lampeggerebbe e basta.
          if (!snap.hasData) return const SizedBox.shrink();
          final children = snap.data!;
          if (children.isEmpty) {
            return EmptyState(
              icon: Icons.person_rounded,
              message: l.profiloEmpty,
              color: LeoColors.purple,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final c in children)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.child_care_rounded),
                    title: Text(c.name),
                    subtitle: Text(c.birthDate),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
