// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'LEO';

  @override
  String get payoff => 'Grow. Learn. Care.';

  @override
  String get navHome => 'Home';

  @override
  String get navDiario => 'Diario';

  @override
  String get navCrescita => 'Crescita';

  @override
  String get navProfilo => 'Profilo';

  @override
  String get homeGreeting => 'Ciao!';

  @override
  String get homeSubtitle => 'Ecco la giornata in sintesi.';

  @override
  String get homeEmpty => 'Aggiungi il profilo del bambino per iniziare.';

  @override
  String get diarioTitle => 'Diario';

  @override
  String get diarioEmpty => 'Nessun evento registrato oggi.';

  @override
  String get crescitaTitle => 'Crescita';

  @override
  String get crescitaEmpty => 'Nessuna misura registrata.';

  @override
  String get profiloTitle => 'Profilo';

  @override
  String get profiloEmpty => 'Nessun bambino ancora.';

  @override
  String get comingSoon => 'In costruzione';
}
