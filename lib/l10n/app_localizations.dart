import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('it')];

  /// No description provided for @appTitle.
  ///
  /// In it, this message translates to:
  /// **'LEO'**
  String get appTitle;

  /// No description provided for @payoff.
  ///
  /// In it, this message translates to:
  /// **'Grow. Learn. Care.'**
  String get payoff;

  /// No description provided for @navHome.
  ///
  /// In it, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navDiario.
  ///
  /// In it, this message translates to:
  /// **'Diario'**
  String get navDiario;

  /// No description provided for @navCrescita.
  ///
  /// In it, this message translates to:
  /// **'Crescita'**
  String get navCrescita;

  /// No description provided for @navProfilo.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get navProfilo;

  /// No description provided for @homeGreeting.
  ///
  /// In it, this message translates to:
  /// **'Ciao!'**
  String get homeGreeting;

  /// No description provided for @homeSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Ecco la giornata in sintesi.'**
  String get homeSubtitle;

  /// No description provided for @homeEmpty.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi il profilo del bambino per iniziare.'**
  String get homeEmpty;

  /// No description provided for @diarioTitle.
  ///
  /// In it, this message translates to:
  /// **'Diario'**
  String get diarioTitle;

  /// No description provided for @diarioEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun evento registrato oggi.'**
  String get diarioEmpty;

  /// No description provided for @crescitaTitle.
  ///
  /// In it, this message translates to:
  /// **'Crescita'**
  String get crescitaTitle;

  /// No description provided for @crescitaEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna misura registrata.'**
  String get crescitaEmpty;

  /// No description provided for @profiloTitle.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get profiloTitle;

  /// No description provided for @profiloEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun bambino ancora.'**
  String get profiloEmpty;

  /// No description provided for @comingSoon.
  ///
  /// In it, this message translates to:
  /// **'In costruzione'**
  String get comingSoon;

  /// No description provided for @welcomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Benvenuto in LEO'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In it, this message translates to:
  /// **'Iniziamo dal profilo del tuo bambino. Bastano nome e data di nascita: il resto puoi aggiungerlo quando vuoi.'**
  String get welcomeBody;

  /// No description provided for @welcomePrivacy.
  ///
  /// In it, this message translates to:
  /// **'I dati restano solo su questo dispositivo.'**
  String get welcomePrivacy;

  /// No description provided for @childNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo bambino'**
  String get childNew;

  /// No description provided for @childEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica profilo'**
  String get childEdit;

  /// No description provided for @childAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi bambino'**
  String get childAdd;

  /// No description provided for @childName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get childName;

  /// No description provided for @childNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il nome'**
  String get childNameRequired;

  /// No description provided for @childBirthDate.
  ///
  /// In it, this message translates to:
  /// **'Data di nascita'**
  String get childBirthDate;

  /// No description provided for @childBirthDateRequired.
  ///
  /// In it, this message translates to:
  /// **'Scegli la data di nascita'**
  String get childBirthDateRequired;

  /// No description provided for @childBirthDateFuture.
  ///
  /// In it, this message translates to:
  /// **'La data non può essere nel futuro'**
  String get childBirthDateFuture;

  /// No description provided for @childSex.
  ///
  /// In it, this message translates to:
  /// **'Sesso'**
  String get childSex;

  /// No description provided for @childSexFemale.
  ///
  /// In it, this message translates to:
  /// **'Femmina'**
  String get childSexFemale;

  /// No description provided for @childSexMale.
  ///
  /// In it, this message translates to:
  /// **'Maschio'**
  String get childSexMale;

  /// No description provided for @childSexUnset.
  ///
  /// In it, this message translates to:
  /// **'Non indicato'**
  String get childSexUnset;

  /// No description provided for @childSexHelp.
  ///
  /// In it, this message translates to:
  /// **'Serve per confrontare le misure con le curve OMS, che sono diverse per femmine e maschi. Senza, i grafici mostrano solo i tuoi dati.'**
  String get childSexHelp;

  /// No description provided for @childGestation.
  ///
  /// In it, this message translates to:
  /// **'Età gestazionale alla nascita'**
  String get childGestation;

  /// No description provided for @childGestationHelp.
  ///
  /// In it, this message translates to:
  /// **'Facoltativa. Se è nato prima delle 37 settimane, LEO mostra anche l\'età corretta.'**
  String get childGestationHelp;

  /// No description provided for @childGestationWeeks.
  ///
  /// In it, this message translates to:
  /// **'Settimane'**
  String get childGestationWeeks;

  /// No description provided for @childGestationDays.
  ///
  /// In it, this message translates to:
  /// **'Giorni'**
  String get childGestationDays;

  /// No description provided for @childGestationUnknown.
  ///
  /// In it, this message translates to:
  /// **'Non so'**
  String get childGestationUnknown;

  /// No description provided for @childNote.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get childNote;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @undo.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get undo;

  /// No description provided for @delete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get edit;

  /// No description provided for @childDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare il profilo di {name}?'**
  String childDeleteTitle(String name);

  /// No description provided for @childDeleteBody.
  ///
  /// In it, this message translates to:
  /// **'Verranno nascosti anche il diario e le misure. Potrai annullare subito; dopo 7 giorni l\'eliminazione diventa definitiva.'**
  String get childDeleteBody;

  /// No description provided for @childDeleted.
  ///
  /// In it, this message translates to:
  /// **'Profilo di {name} eliminato'**
  String childDeleted(String name);

  /// No description provided for @childSelected.
  ///
  /// In it, this message translates to:
  /// **'Selezionato'**
  String get childSelected;

  /// No description provided for @ageMonths.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 mese} other{{count} mesi}}'**
  String ageMonths(int count);

  /// No description provided for @ageDays.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 giorno} other{{count} giorni}}'**
  String ageDays(int count);

  /// No description provided for @ageJoin.
  ///
  /// In it, this message translates to:
  /// **'{months} e {days}'**
  String ageJoin(String months, String days);

  /// No description provided for @ageNewborn.
  ///
  /// In it, this message translates to:
  /// **'Nato oggi'**
  String get ageNewborn;

  /// No description provided for @ageCorrected.
  ///
  /// In it, this message translates to:
  /// **'Età corretta: {age}'**
  String ageCorrected(String age);

  /// No description provided for @ageBeforeTerm.
  ///
  /// In it, this message translates to:
  /// **'Termine previsto: {date}'**
  String ageBeforeTerm(String date);

  /// No description provided for @gestationShort.
  ///
  /// In it, this message translates to:
  /// **'Nato a {weeks}+{days} settimane'**
  String gestationShort(int weeks, int days);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
