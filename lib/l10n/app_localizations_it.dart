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

  @override
  String get welcomeTitle => 'Benvenuto in LEO';

  @override
  String get welcomeBody =>
      'Iniziamo dal profilo del tuo bambino. Bastano nome e data di nascita: il resto puoi aggiungerlo quando vuoi.';

  @override
  String get welcomePrivacy => 'I dati restano solo su questo dispositivo.';

  @override
  String get childNew => 'Nuovo bambino';

  @override
  String get childEdit => 'Modifica profilo';

  @override
  String get childAdd => 'Aggiungi bambino';

  @override
  String get childName => 'Nome';

  @override
  String get childNameRequired => 'Inserisci il nome';

  @override
  String get childBirthDate => 'Data di nascita';

  @override
  String get childBirthDateRequired => 'Scegli la data di nascita';

  @override
  String get childBirthDateFuture => 'La data non può essere nel futuro';

  @override
  String get childSex => 'Sesso';

  @override
  String get childSexFemale => 'Femmina';

  @override
  String get childSexMale => 'Maschio';

  @override
  String get childSexUnset => 'Non indicato';

  @override
  String get childSexHelp =>
      'Serve per confrontare le misure con le curve OMS, che sono diverse per femmine e maschi. Senza, i grafici mostrano solo i tuoi dati.';

  @override
  String get childGestation => 'Età gestazionale alla nascita';

  @override
  String get childGestationHelp =>
      'Facoltativa. Se è nato prima delle 37 settimane, LEO mostra anche l\'età corretta.';

  @override
  String get childGestationWeeks => 'Settimane';

  @override
  String get childGestationDays => 'Giorni';

  @override
  String get childGestationUnknown => 'Non so';

  @override
  String get childNote => 'Note';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get undo => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get edit => 'Modifica';

  @override
  String childDeleteTitle(String name) {
    return 'Eliminare il profilo di $name?';
  }

  @override
  String get childDeleteBody =>
      'Verranno nascosti anche il diario e le misure. Potrai annullare subito; dopo 7 giorni l\'eliminazione diventa definitiva.';

  @override
  String childDeleted(String name) {
    return 'Profilo di $name eliminato';
  }

  @override
  String get childSelected => 'Selezionato';

  @override
  String ageMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String ageDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String ageJoin(String months, String days) {
    return '$months e $days';
  }

  @override
  String get ageNewborn => 'Nato oggi';

  @override
  String ageCorrected(String age) {
    return 'Età corretta: $age';
  }

  @override
  String ageBeforeTerm(String date) {
    return 'Termine previsto: $date';
  }

  @override
  String gestationShort(int weeks, int days) {
    return 'Nato a $weeks+$days settimane';
  }
}
