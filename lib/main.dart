import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/app_scope.dart';
import 'data/database.dart';
import 'data/leo_repository.dart';
import 'l10n/app_localizations.dart';
import 'router.dart';
import 'state/app_state.dart';
import 'theme/leo_theme.dart';

const _selectedChildKey = 'selected_child_id';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('it');
  final prefs = await SharedPreferences.getInstance();
  final repository = LeoRepository(LeoDatabase.open());
  // Elimina definitivamente ciò che è stato cancellato da più di 7 giorni.
  repository.purgeDeleted();
  final state = AppState(
    repository,
    initialSelectedId: prefs.getString(_selectedChildKey),
    onSelectedChanged: (id) => prefs.setString(_selectedChildKey, id),
  );
  runApp(LeoApp(state: state));
}

class LeoApp extends StatefulWidget {
  const LeoApp({super.key, required this.state});

  final AppState state;

  @override
  State<LeoApp> createState() => _LeoAppState();
}

class _LeoAppState extends State<LeoApp> {
  late final _router = buildRouter(widget.state);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: MaterialApp.router(
        title: 'LEO',
        debugShowCheckedModeBanner: false,
        theme: LeoTheme.light(),
        routerConfig: _router,
        locale: const Locale('it'),
        supportedLocales: AppLocalizations.supportedLocales,
        // Le localizzazioni Material/Cupertino ora vivono in material_ui:
        // quelle generate da gen-l10n puntano ancora alle vecchie.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
      ),
    );
  }
}
