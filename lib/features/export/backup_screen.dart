import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/backup.dart';
import '../../domain/child_age.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import 'file_output.dart';

/// Backup cifrato con password e ripristino da file.
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  /// Solo per i test: iterazioni PBKDF2 ridotte (la cifratura è identica).
  static int? iterationsForTests;

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;

  BackupService get _service => BackupService(
    AppScope.of(context).db,
    iterations:
        BackupScreen.iterationsForTests ?? BackupService.defaultIterations,
  );

  Future<void> _run(Future<String> Function() task) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final msg = await task();
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    } on BackupException catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (e.error) {
            BackupError.wrongPassword => l.backupErrorPassword,
            BackupError.notABackup => l.backupErrorFile,
            BackupError.unsupportedVersion => l.backupErrorVersion,
            BackupError.weakPassword => l.backupPasswordShort,
          }),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final password = await _askPassword(confirm: true);
    if (password == null || !mounted) return;
    final service = _service;
    await _run(() async {
      final bytes = await service.export(password);
      final name = 'LEO_backup_${formatYmd(DateTime.now())}';
      await FileIo.current.save(name, BackupService.fileExtension, bytes);
      return l.backupSaved('$name.${BackupService.fileExtension}');
    });
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    final service = _service;
    final bytes = await FileIo.current.pick(BackupService.fileExtension);
    if (bytes == null || !mounted) return;
    final password = await _askPassword(confirm: false);
    if (password == null || !mounted) return;
    await _run(() async {
      final r = await service.restore(bytes, password);
      return l.backupRestored(r.added, r.updated);
    });
  }

  /// Chiede la password; con [confirm] la fa ripetere e avvisa che senza
  /// password il backup non si recupera.
  Future<String?> _askPassword({required bool confirm}) {
    final l = AppLocalizations.of(context);
    final first = TextEditingController();
    final second = TextEditingController();
    final formKey = GlobalKey<FormState>();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.backupPassword),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: first,
                obscureText: true,
                autofocus: true,
                decoration: InputDecoration(labelText: l.backupPassword),
                validator: (v) =>
                    confirm &&
                        (v ?? '').length < BackupService.minPasswordLength
                    ? l.backupPasswordShort
                    : null,
              ),
              if (confirm) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: second,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l.backupPasswordRepeat,
                  ),
                  validator: (v) =>
                      v != first.text ? l.backupPasswordMismatch : null,
                ),
                const SizedBox(height: 12),
                Text(
                  l.backupPasswordWarning,
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, first.text);
              }
            },
            child: Text(confirm ? l.backupCreate : l.backupRestore),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: LeoColors.textSecondary,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.backupTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(l.backupExplain, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _busy ? null : _create,
              icon: const Icon(Icons.lock_rounded),
              label: Text(l.backupCreate),
            ),
            const SizedBox(height: 32),
            Text(l.backupRestoreExplain, style: muted),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _restore,
              icon: const Icon(Icons.restore_rounded),
              label: Text(l.backupRestore),
            ),
            if (_busy) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(l.backupWorking, style: muted),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
