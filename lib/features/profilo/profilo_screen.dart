import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/database.dart';
import '../../domain/child_age.dart';
import '../../domain/vaccines/regions.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../../widgets/age_text.dart';

/// Elenco dei bambini: tocco per selezionare, matita per modificare.
class ProfiloScreen extends StatelessWidget {
  const ProfiloScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.stateOf(context);
    final selectedId = state.selected?.id;
    return Scaffold(
      appBar: AppBar(title: Text(l.profiloTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final c in state.children) ...[
            _ChildCard(
              child: c,
              selected: c.id == selectedId,
              onTap: () => state.select(c.id),
              onEdit: () => context.push('/profilo/bambino/${c.id}'),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: () => context.push('/profilo/nuovo'),
            icon: const Icon(Icons.add_rounded),
            label: Text(l.childAdd),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: LeoColors.navy,
            ),
          ),
          const SizedBox(height: 28),
          Text(l.profileTools, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_rounded),
                  title: Text(l.exportTitle),
                  subtitle: Text(l.exportSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/profilo/esporta'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_rounded),
                  title: Text(l.backupTitle),
                  subtitle: Text(l.backupSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/profilo/backup'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({
    required this.child,
    required this.selected,
    required this.onTap,
    required this.onEdit,
  });

  final Child child;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final labels = AgeLabels(l);
    final now = DateTime.now();
    final corrected = labels.corrected(child, now);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected ? LeoColors.teal : LeoColors.outline,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFCCF4F1),
                child: Text(
                  child.name.characters.first.toUpperCase(),
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(child.name, style: theme.textTheme.titleMedium),
                    Text(labels.current(child, now), style: secondary),
                    if (corrected != null) Text(corrected, style: secondary),
                    if (regionByCode(child.region) != null)
                      Text(regionByCode(child.region)!.name, style: secondary),
                    Text(
                      DateFormat(
                        'd MMMM y',
                        'it',
                      ).format(parseYmd(child.birthDate)),
                      style: secondary,
                    ),
                    if (selected)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          l.childSelected,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: LeoColors.tealText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: onEdit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
