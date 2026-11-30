import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'router.dart';
import 'theme/leo_theme.dart';

void main() {
  runApp(LeoApp());
}

class LeoApp extends StatelessWidget {
  LeoApp({super.key});

  final _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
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
    );
  }
}
