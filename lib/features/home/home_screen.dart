import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../../widgets/age_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final child = AppScope.stateOf(context).selected;
    final labels = AgeLabels(l);
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            Text(l.homeGreeting, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              l.homeSubtitle,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            if (child != null)
              // Bambino selezionato (PDF, sezione 5): tocco → Profilo.
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFFCCF4F1),
                    child: Text(
                      child.name.characters.first.toUpperCase(),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  title: Text(child.name, style: theme.textTheme.titleLarge),
                  subtitle: Text(
                    [
                      labels.current(child, now),
                      ?labels.corrected(child, now),
                    ].join('\n'),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: LeoColors.textSecondary,
                  ),
                  onTap: () => context.go('/profilo'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
