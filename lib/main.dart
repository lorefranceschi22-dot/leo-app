import 'package:material_ui/material_ui.dart';

import 'data/app_scope.dart';
import 'data/database.dart';
import 'data/leo_repository.dart';
import 'l10n/app_localizations.dart';
import 'router.dart';
import 'theme/leo_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = LeoRepository(LeoDatabase.open());
  // Elimina definitivamente ciò che è stato cancellato da più di 7 giorni.
  repository.purgeDeleted();
  runApp(LeoApp(repository: repository));
}

class LeoApp extends StatelessWidget {
  LeoApp({super.key, required this.repository});

  final LeoRepository repository;
  final _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      repository: repository,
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
