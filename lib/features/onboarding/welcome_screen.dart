import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../profilo/child_form.dart';

/// Primo avvio: nessun bambino salvato. Dopo il salvataggio il router
/// porta automaticamente alla Home.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = AppScope.stateOf(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.welcomeTitle, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                l.payoff,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: LeoColors.tealText,
                ),
              ),
              const SizedBox(height: 16),
              Text(l.welcomeBody, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: LeoColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l.welcomePrivacy,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ChildForm(onSaved: state.select),
            ],
          ),
        ),
      ),
    );
  }
}
