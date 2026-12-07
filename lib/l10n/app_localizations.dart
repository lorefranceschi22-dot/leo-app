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
  /// **'Primo giorno di vita'**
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

  /// No description provided for @eventBreastfeeding.
  ///
  /// In it, this message translates to:
  /// **'Allattamento'**
  String get eventBreastfeeding;

  /// No description provided for @eventBottle.
  ///
  /// In it, this message translates to:
  /// **'Biberon'**
  String get eventBottle;

  /// No description provided for @eventSleep.
  ///
  /// In it, this message translates to:
  /// **'Sonno'**
  String get eventSleep;

  /// No description provided for @eventDiaper.
  ///
  /// In it, this message translates to:
  /// **'Pannolino'**
  String get eventDiaper;

  /// No description provided for @eventMeasure.
  ///
  /// In it, this message translates to:
  /// **'Misure'**
  String get eventMeasure;

  /// No description provided for @eventOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get eventOther;

  /// No description provided for @eventNote.
  ///
  /// In it, this message translates to:
  /// **'Nota'**
  String get eventNote;

  /// No description provided for @sideLeft.
  ///
  /// In it, this message translates to:
  /// **'Sinistro'**
  String get sideLeft;

  /// No description provided for @sideRight.
  ///
  /// In it, this message translates to:
  /// **'Destro'**
  String get sideRight;

  /// No description provided for @sideLeftShort.
  ///
  /// In it, this message translates to:
  /// **'SX'**
  String get sideLeftShort;

  /// No description provided for @sideRightShort.
  ///
  /// In it, this message translates to:
  /// **'DX'**
  String get sideRightShort;

  /// No description provided for @lastSide.
  ///
  /// In it, this message translates to:
  /// **'Ultima volta: {side}'**
  String lastSide(String side);

  /// No description provided for @startLeft.
  ///
  /// In it, this message translates to:
  /// **'Avvia SX'**
  String get startLeft;

  /// No description provided for @startRight.
  ///
  /// In it, this message translates to:
  /// **'Avvia DX'**
  String get startRight;

  /// No description provided for @switchTo.
  ///
  /// In it, this message translates to:
  /// **'Passa a {side}'**
  String switchTo(String side);

  /// No description provided for @pause.
  ///
  /// In it, this message translates to:
  /// **'Pausa'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In it, this message translates to:
  /// **'Riprendi'**
  String get resume;

  /// No description provided for @stop.
  ///
  /// In it, this message translates to:
  /// **'Fine'**
  String get stop;

  /// No description provided for @paused.
  ///
  /// In it, this message translates to:
  /// **'In pausa'**
  String get paused;

  /// No description provided for @useTimer.
  ///
  /// In it, this message translates to:
  /// **'Timer'**
  String get useTimer;

  /// No description provided for @manualEntry.
  ///
  /// In it, this message translates to:
  /// **'A mano'**
  String get manualEntry;

  /// No description provided for @minutesLeft.
  ///
  /// In it, this message translates to:
  /// **'Minuti SX'**
  String get minutesLeft;

  /// No description provided for @minutesRight.
  ///
  /// In it, this message translates to:
  /// **'Minuti DX'**
  String get minutesRight;

  /// No description provided for @feedingNeedsMinutes.
  ///
  /// In it, this message translates to:
  /// **'Inserisci i minuti di almeno un lato'**
  String get feedingNeedsMinutes;

  /// No description provided for @startTime.
  ///
  /// In it, this message translates to:
  /// **'Inizio'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In it, this message translates to:
  /// **'Fine'**
  String get endTime;

  /// No description provided for @time.
  ///
  /// In it, this message translates to:
  /// **'Ora'**
  String get time;

  /// No description provided for @date.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get date;

  /// No description provided for @startNow.
  ///
  /// In it, this message translates to:
  /// **'Inizia ora'**
  String get startNow;

  /// No description provided for @endBeforeStart.
  ///
  /// In it, this message translates to:
  /// **'La fine deve essere dopo l\'inizio'**
  String get endBeforeStart;

  /// No description provided for @timeInFuture.
  ///
  /// In it, this message translates to:
  /// **'L\'orario non può essere nel futuro'**
  String get timeInFuture;

  /// No description provided for @bottleMl.
  ///
  /// In it, this message translates to:
  /// **'Quantità (ml)'**
  String get bottleMl;

  /// No description provided for @bottleMlInvalid.
  ///
  /// In it, this message translates to:
  /// **'Inserisci i ml (1–500)'**
  String get bottleMlInvalid;

  /// No description provided for @milkBreast.
  ///
  /// In it, this message translates to:
  /// **'Materno'**
  String get milkBreast;

  /// No description provided for @milkFormula.
  ///
  /// In it, this message translates to:
  /// **'Formula'**
  String get milkFormula;

  /// No description provided for @milkOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get milkOther;

  /// No description provided for @diaperPee.
  ///
  /// In it, this message translates to:
  /// **'Pipì'**
  String get diaperPee;

  /// No description provided for @diaperPoo.
  ///
  /// In it, this message translates to:
  /// **'Cacca'**
  String get diaperPoo;

  /// No description provided for @diaperBoth.
  ///
  /// In it, this message translates to:
  /// **'Entrambi'**
  String get diaperBoth;

  /// No description provided for @otherTemperature.
  ///
  /// In it, this message translates to:
  /// **'Temperatura'**
  String get otherTemperature;

  /// No description provided for @otherMedicine.
  ///
  /// In it, this message translates to:
  /// **'Vitamina o farmaco'**
  String get otherMedicine;

  /// No description provided for @otherBath.
  ///
  /// In it, this message translates to:
  /// **'Bagnetto'**
  String get otherBath;

  /// No description provided for @otherNote.
  ///
  /// In it, this message translates to:
  /// **'Nota'**
  String get otherNote;

  /// No description provided for @temperatureValue.
  ///
  /// In it, this message translates to:
  /// **'Temperatura (°C)'**
  String get temperatureValue;

  /// No description provided for @temperatureInvalid.
  ///
  /// In it, this message translates to:
  /// **'Valore tra 34 e 43 °C'**
  String get temperatureInvalid;

  /// No description provided for @medicineText.
  ///
  /// In it, this message translates to:
  /// **'Cosa è stato dato'**
  String get medicineText;

  /// No description provided for @medicineHelp.
  ///
  /// In it, this message translates to:
  /// **'LEO registra solo ciò che scrivi: non suggerisce né controlla dosi. Segui le indicazioni del pediatra.'**
  String get medicineHelp;

  /// No description provided for @textRequired.
  ///
  /// In it, this message translates to:
  /// **'Scrivi qualcosa'**
  String get textRequired;

  /// No description provided for @noteOptional.
  ///
  /// In it, this message translates to:
  /// **'Nota (facoltativa)'**
  String get noteOptional;

  /// No description provided for @measureWeight.
  ///
  /// In it, this message translates to:
  /// **'Peso (kg)'**
  String get measureWeight;

  /// No description provided for @measureLength.
  ///
  /// In it, this message translates to:
  /// **'Lunghezza (cm)'**
  String get measureLength;

  /// No description provided for @measureHead.
  ///
  /// In it, this message translates to:
  /// **'Circonferenza cranica (cm)'**
  String get measureHead;

  /// No description provided for @measureAtLeastOne.
  ///
  /// In it, this message translates to:
  /// **'Inserisci almeno una misura'**
  String get measureAtLeastOne;

  /// No description provided for @measureInvalid.
  ///
  /// In it, this message translates to:
  /// **'Valore non valido'**
  String get measureInvalid;

  /// No description provided for @measureHelp.
  ///
  /// In it, this message translates to:
  /// **'Basta una sola misura; le altre puoi lasciarle vuote.'**
  String get measureHelp;

  /// No description provided for @savedWhat.
  ///
  /// In it, this message translates to:
  /// **'Registrato: {what}'**
  String savedWhat(String what);

  /// No description provided for @deletedWhat.
  ///
  /// In it, this message translates to:
  /// **'Eliminato: {what}'**
  String deletedWhat(String what);

  /// No description provided for @ongoing.
  ///
  /// In it, this message translates to:
  /// **'In corso'**
  String get ongoing;

  /// No description provided for @alreadyRunning.
  ///
  /// In it, this message translates to:
  /// **'Già in corso'**
  String get alreadyRunning;

  /// No description provided for @today.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In it, this message translates to:
  /// **'Ieri'**
  String get yesterday;

  /// No description provided for @previousDay.
  ///
  /// In it, this message translates to:
  /// **'Giorno precedente'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In it, this message translates to:
  /// **'Giorno successivo'**
  String get nextDay;

  /// No description provided for @registerTitle.
  ///
  /// In it, this message translates to:
  /// **'Registra'**
  String get registerTitle;

  /// No description provided for @summaryFeeds.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 poppata} other{{count} poppate}}'**
  String summaryFeeds(int count);

  /// No description provided for @summaryBottles.
  ///
  /// In it, this message translates to:
  /// **'{count} biberon · {ml} ml'**
  String summaryBottles(int count, int ml);

  /// No description provided for @summaryDiapers.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 pannolino} other{{count} pannolini}}'**
  String summaryDiapers(int count);

  /// No description provided for @summarySleep.
  ///
  /// In it, this message translates to:
  /// **'Sonno {duration}'**
  String summarySleep(String duration);

  /// No description provided for @durationHm.
  ///
  /// In it, this message translates to:
  /// **'{h} h {m} min'**
  String durationHm(int h, int m);

  /// No description provided for @durationM.
  ///
  /// In it, this message translates to:
  /// **'{m} min'**
  String durationM(int m);

  /// No description provided for @ml.
  ///
  /// In it, this message translates to:
  /// **'{ml} ml'**
  String ml(int ml);

  /// No description provided for @sleepFromTo.
  ///
  /// In it, this message translates to:
  /// **'{from} – {to}'**
  String sleepFromTo(String from, String to);

  /// No description provided for @celsius.
  ///
  /// In it, this message translates to:
  /// **'{value} °C'**
  String celsius(String value);

  /// No description provided for @noDetails.
  ///
  /// In it, this message translates to:
  /// **'—'**
  String get noDetails;

  /// No description provided for @crescitaWeight.
  ///
  /// In it, this message translates to:
  /// **'Peso'**
  String get crescitaWeight;

  /// No description provided for @crescitaLength.
  ///
  /// In it, this message translates to:
  /// **'Lunghezza'**
  String get crescitaLength;

  /// No description provided for @crescitaHead.
  ///
  /// In it, this message translates to:
  /// **'Cranio'**
  String get crescitaHead;

  /// No description provided for @crescitaAxisMonths.
  ///
  /// In it, this message translates to:
  /// **'mesi'**
  String get crescitaAxisMonths;

  /// No description provided for @crescitaNoSex.
  ///
  /// In it, this message translates to:
  /// **'Indica il sesso nel profilo per vedere le curve OMS: per ora il grafico mostra solo le tue misure.'**
  String get crescitaNoSex;

  /// No description provided for @crescitaCorrected.
  ///
  /// In it, this message translates to:
  /// **'Nato pretermine: le misure sono posizionate secondo l\'età corretta.'**
  String get crescitaCorrected;

  /// No description provided for @crescitaBeforeTerm.
  ///
  /// In it, this message translates to:
  /// **'Le misure prese prima del termine previsto non sono confrontabili con queste curve: compaiono solo nell\'elenco.'**
  String get crescitaBeforeTerm;

  /// No description provided for @crescitaBeyond.
  ///
  /// In it, this message translates to:
  /// **'Le curve OMS di LEO arrivano a 24 mesi: le misure successive compaiono solo nell\'elenco.'**
  String get crescitaBeyond;

  /// No description provided for @crescitaLegend.
  ///
  /// In it, this message translates to:
  /// **'Linee: 3°, 15°, 50°, 85° e 97° percentile OMS. Tocca un punto o una misura per i dettagli.'**
  String get crescitaLegend;

  /// No description provided for @crescitaDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'I grafici descrivono le misure registrate e non sono una valutazione: l\'andamento della crescita lo valuta il pediatra.'**
  String get crescitaDisclaimer;

  /// No description provided for @crescitaSource.
  ///
  /// In it, this message translates to:
  /// **'Fonte: {source}'**
  String crescitaSource(String source);

  /// No description provided for @crescitaEmptyIndicator.
  ///
  /// In it, this message translates to:
  /// **'Nessuna misura di questo tipo. Basta registrarne una.'**
  String get crescitaEmptyIndicator;

  /// No description provided for @crescitaAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi misura'**
  String get crescitaAdd;

  /// No description provided for @crescitaHistory.
  ///
  /// In it, this message translates to:
  /// **'Storico'**
  String get crescitaHistory;

  /// No description provided for @percentileAbout.
  ///
  /// In it, this message translates to:
  /// **'circa {n}° percentile'**
  String percentileAbout(int n);

  /// No description provided for @percentileBelow1.
  ///
  /// In it, this message translates to:
  /// **'sotto il 1° percentile'**
  String get percentileBelow1;

  /// No description provided for @percentileAbove99.
  ///
  /// In it, this message translates to:
  /// **'sopra il 99° percentile'**
  String get percentileAbove99;

  /// No description provided for @percentileExplain.
  ///
  /// In it, this message translates to:
  /// **'Il percentile indica la posizione rispetto ai bambini dello standard OMS della stessa età e dello stesso sesso: al {n}° percentile, circa {n} bambini su 100 hanno un valore più basso.'**
  String percentileExplain(int n);

  /// No description provided for @percentileExplainExtreme.
  ///
  /// In it, this message translates to:
  /// **'Il percentile indica la posizione rispetto ai bambini dello standard OMS della stessa età e dello stesso sesso.'**
  String get percentileExplainExtreme;

  /// No description provided for @percentileCaution.
  ///
  /// In it, this message translates to:
  /// **'Un singolo valore non dice se la crescita va bene: conta l\'andamento nel tempo. Per qualsiasi dubbio, parlane con il pediatra.'**
  String get percentileCaution;

  /// No description provided for @percentileNoSex.
  ///
  /// In it, this message translates to:
  /// **'Percentile non disponibile: manca il sesso nel profilo.'**
  String get percentileNoSex;

  /// No description provided for @percentileBeforeTerm.
  ///
  /// In it, this message translates to:
  /// **'Percentile non disponibile: misura presa prima del termine previsto.'**
  String get percentileBeforeTerm;

  /// No description provided for @percentileBeyond.
  ///
  /// In it, this message translates to:
  /// **'Percentile non disponibile: oltre i 24 mesi.'**
  String get percentileBeyond;

  /// No description provided for @ageAt.
  ///
  /// In it, this message translates to:
  /// **'Età: {age}'**
  String ageAt(String age);

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// No description provided for @homeLastFeed.
  ///
  /// In it, this message translates to:
  /// **'Ultima poppata'**
  String get homeLastFeed;

  /// No description provided for @homeLastSleep.
  ///
  /// In it, this message translates to:
  /// **'Ultimo sonno'**
  String get homeLastSleep;

  /// No description provided for @homeLastMeasure.
  ///
  /// In it, this message translates to:
  /// **'Ultima misura'**
  String get homeLastMeasure;

  /// No description provided for @homeNone.
  ///
  /// In it, this message translates to:
  /// **'Ancora niente'**
  String get homeNone;

  /// No description provided for @homeAgo.
  ///
  /// In it, this message translates to:
  /// **'{time} · {elapsed} fa'**
  String homeAgo(String time, String elapsed);

  /// No description provided for @homeSleepEnded.
  ///
  /// In it, this message translates to:
  /// **'finito alle {time} · {elapsed} fa'**
  String homeSleepEnded(String time, String elapsed);

  /// No description provided for @homeToday.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get homeToday;

  /// No description provided for @homeOpenDiario.
  ///
  /// In it, this message translates to:
  /// **'Apri il diario'**
  String get homeOpenDiario;

  /// No description provided for @durationJustNow.
  ///
  /// In it, this message translates to:
  /// **'meno di 1 min'**
  String get durationJustNow;

  /// No description provided for @noteLabel.
  ///
  /// In it, this message translates to:
  /// **'Nota: {text}'**
  String noteLabel(String text);

  /// No description provided for @reportTitle.
  ///
  /// In it, this message translates to:
  /// **'Riepilogo per la visita pediatrica'**
  String get reportTitle;

  /// No description provided for @reportPeriod.
  ///
  /// In it, this message translates to:
  /// **'Periodo: {from} – {to}'**
  String reportPeriod(String from, String to);

  /// No description provided for @reportBorn.
  ///
  /// In it, this message translates to:
  /// **'Data di nascita: {date}'**
  String reportBorn(String date);

  /// No description provided for @reportGestation.
  ///
  /// In it, this message translates to:
  /// **'Età gestazionale alla nascita: {weeks}+{days} settimane'**
  String reportGestation(int weeks, int days);

  /// No description provided for @reportSexFemale.
  ///
  /// In it, this message translates to:
  /// **'Femmina'**
  String get reportSexFemale;

  /// No description provided for @reportSexMale.
  ///
  /// In it, this message translates to:
  /// **'Maschio'**
  String get reportSexMale;

  /// No description provided for @reportSexUnset.
  ///
  /// In it, this message translates to:
  /// **'Sesso non indicato'**
  String get reportSexUnset;

  /// No description provided for @reportQuestions.
  ///
  /// In it, this message translates to:
  /// **'Domande per il pediatra'**
  String get reportQuestions;

  /// No description provided for @reportDays.
  ///
  /// In it, this message translates to:
  /// **'Riepilogo giornaliero'**
  String get reportDays;

  /// No description provided for @reportColDay.
  ///
  /// In it, this message translates to:
  /// **'Giorno'**
  String get reportColDay;

  /// No description provided for @reportColFeeds.
  ///
  /// In it, this message translates to:
  /// **'Poppate (tempo)'**
  String get reportColFeeds;

  /// No description provided for @reportColBottles.
  ///
  /// In it, this message translates to:
  /// **'Biberon (ml)'**
  String get reportColBottles;

  /// No description provided for @reportColSleep.
  ///
  /// In it, this message translates to:
  /// **'Sonno'**
  String get reportColSleep;

  /// No description provided for @reportColDiapers.
  ///
  /// In it, this message translates to:
  /// **'Pannolini'**
  String get reportColDiapers;

  /// No description provided for @reportMeasures.
  ///
  /// In it, this message translates to:
  /// **'Misure del periodo'**
  String get reportMeasures;

  /// No description provided for @reportNoMeasures.
  ///
  /// In it, this message translates to:
  /// **'Nessuna misura nel periodo.'**
  String get reportNoMeasures;

  /// No description provided for @reportColDate.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get reportColDate;

  /// No description provided for @reportColAge.
  ///
  /// In it, this message translates to:
  /// **'Età'**
  String get reportColAge;

  /// No description provided for @reportColWeight.
  ///
  /// In it, this message translates to:
  /// **'Peso (kg)'**
  String get reportColWeight;

  /// No description provided for @reportColLength.
  ///
  /// In it, this message translates to:
  /// **'Lunghezza (cm)'**
  String get reportColLength;

  /// No description provided for @reportColHead.
  ///
  /// In it, this message translates to:
  /// **'Cranio (cm)'**
  String get reportColHead;

  /// No description provided for @reportColPct.
  ///
  /// In it, this message translates to:
  /// **'Pct OMS'**
  String get reportColPct;

  /// No description provided for @reportCharts.
  ///
  /// In it, this message translates to:
  /// **'Curve di crescita OMS (tutte le misure fino al {date})'**
  String reportCharts(String date);

  /// No description provided for @reportNotes.
  ///
  /// In it, this message translates to:
  /// **'Note, temperature, farmaci'**
  String get reportNotes;

  /// No description provided for @reportNoNotes.
  ///
  /// In it, this message translates to:
  /// **'Nessuna nota nel periodo.'**
  String get reportNoNotes;

  /// No description provided for @reportFooter.
  ///
  /// In it, this message translates to:
  /// **'Generato da LEO il {date}. Dati inseriti dal genitore: non è un referto. Percentili: {source}; per i nati pretermine calcolati sull\'età corretta.'**
  String reportFooter(String date, String source);

  /// No description provided for @reportPage.
  ///
  /// In it, this message translates to:
  /// **'Pagina {page} di {pages}'**
  String reportPage(int page, int pages);

  /// No description provided for @exportTitle.
  ///
  /// In it, this message translates to:
  /// **'Esporta per il pediatra'**
  String get exportTitle;

  /// No description provided for @exportSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Un PDF con riepilogo, misure, curve e note da portare alla visita.'**
  String get exportSubtitle;

  /// No description provided for @exportLast7.
  ///
  /// In it, this message translates to:
  /// **'Ultimi 7 giorni'**
  String get exportLast7;

  /// No description provided for @exportLast30.
  ///
  /// In it, this message translates to:
  /// **'Ultimi 30 giorni'**
  String get exportLast30;

  /// No description provided for @exportCustom.
  ///
  /// In it, this message translates to:
  /// **'Date a scelta'**
  String get exportCustom;

  /// No description provided for @exportFrom.
  ///
  /// In it, this message translates to:
  /// **'Dal'**
  String get exportFrom;

  /// No description provided for @exportTo.
  ///
  /// In it, this message translates to:
  /// **'Al'**
  String get exportTo;

  /// No description provided for @exportQuestionsHint.
  ///
  /// In it, this message translates to:
  /// **'Domande da fare (facoltative), una per riga'**
  String get exportQuestionsHint;

  /// No description provided for @exportCreate.
  ///
  /// In it, this message translates to:
  /// **'Crea PDF'**
  String get exportCreate;

  /// No description provided for @exportDone.
  ///
  /// In it, this message translates to:
  /// **'PDF creato: {name}'**
  String exportDone(String name);

  /// No description provided for @exportPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Il PDF contiene dati sanitari di tuo figlio: condividilo solo con chi lo cura.'**
  String get exportPrivacy;

  /// No description provided for @pctBelow1.
  ///
  /// In it, this message translates to:
  /// **'<1°'**
  String get pctBelow1;

  /// No description provided for @pctAbove99.
  ///
  /// In it, this message translates to:
  /// **'>99°'**
  String get pctAbove99;

  /// No description provided for @pctValue.
  ///
  /// In it, this message translates to:
  /// **'{n}°'**
  String pctValue(int n);

  /// No description provided for @durationH.
  ///
  /// In it, this message translates to:
  /// **'{h} h'**
  String durationH(int h);

  /// No description provided for @backupTitle.
  ///
  /// In it, this message translates to:
  /// **'Backup e ripristino'**
  String get backupTitle;

  /// No description provided for @backupSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Salva tutti i dati in un file protetto da password.'**
  String get backupSubtitle;

  /// No description provided for @backupExplain.
  ///
  /// In it, this message translates to:
  /// **'I dati di LEO restano solo su questo dispositivo: se cancelli i dati del browser o cambi telefono, li perdi. Un backup è un file da conservare (per esempio su Drive o in una mail a te stesso) da cui puoi recuperarli.'**
  String get backupExplain;

  /// No description provided for @backupCreate.
  ///
  /// In it, this message translates to:
  /// **'Crea backup'**
  String get backupCreate;

  /// No description provided for @backupRestore.
  ///
  /// In it, this message translates to:
  /// **'Ripristina da file'**
  String get backupRestore;

  /// No description provided for @backupPassword.
  ///
  /// In it, this message translates to:
  /// **'Password del backup'**
  String get backupPassword;

  /// No description provided for @backupPasswordRepeat.
  ///
  /// In it, this message translates to:
  /// **'Ripeti la password'**
  String get backupPasswordRepeat;

  /// No description provided for @backupPasswordShort.
  ///
  /// In it, this message translates to:
  /// **'Almeno 8 caratteri'**
  String get backupPasswordShort;

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In it, this message translates to:
  /// **'Le password non coincidono'**
  String get backupPasswordMismatch;

  /// No description provided for @backupPasswordWarning.
  ///
  /// In it, this message translates to:
  /// **'Senza questa password il backup non si può aprire, da nessuno: nemmeno da LEO. Conservala in un posto sicuro.'**
  String get backupPasswordWarning;

  /// No description provided for @backupWorking.
  ///
  /// In it, this message translates to:
  /// **'Un momento…'**
  String get backupWorking;

  /// No description provided for @backupSaved.
  ///
  /// In it, this message translates to:
  /// **'Backup salvato: {name}'**
  String backupSaved(String name);

  /// No description provided for @backupRestored.
  ///
  /// In it, this message translates to:
  /// **'Ripristino completato: {added} voci nuove, {updated} aggiornate.'**
  String backupRestored(int added, int updated);

  /// No description provided for @backupRestoreExplain.
  ///
  /// In it, this message translates to:
  /// **'I dati del file si aggiungono a quelli presenti; una voce già presente viene sostituita solo se nel backup è più recente. Non viene cancellato nulla.'**
  String get backupRestoreExplain;

  /// No description provided for @backupErrorPassword.
  ///
  /// In it, this message translates to:
  /// **'Password errata.'**
  String get backupErrorPassword;

  /// No description provided for @backupErrorFile.
  ///
  /// In it, this message translates to:
  /// **'Questo file non è un backup di LEO.'**
  String get backupErrorFile;

  /// No description provided for @backupErrorVersion.
  ///
  /// In it, this message translates to:
  /// **'Questo backup è stato creato da una versione più recente di LEO.'**
  String get backupErrorVersion;

  /// No description provided for @backupLastExport.
  ///
  /// In it, this message translates to:
  /// **'Esporta'**
  String get backupLastExport;

  /// No description provided for @profileTools.
  ///
  /// In it, this message translates to:
  /// **'Dati'**
  String get profileTools;

  /// No description provided for @childRegion.
  ///
  /// In it, this message translates to:
  /// **'Regione di residenza'**
  String get childRegion;

  /// No description provided for @childRegionUnset.
  ///
  /// In it, this message translates to:
  /// **'Non indicata'**
  String get childRegionUnset;

  /// No description provided for @childRegionHelp.
  ///
  /// In it, this message translates to:
  /// **'Facoltativa. Serve per mostrarti subito il calendario vaccinale della tua regione; senza, LEO usa quello nazionale.'**
  String get childRegionHelp;

  /// No description provided for @navVaccini.
  ///
  /// In it, this message translates to:
  /// **'Vaccini'**
  String get navVaccini;

  /// No description provided for @vacciniTitle.
  ///
  /// In it, this message translates to:
  /// **'Vaccini'**
  String get vacciniTitle;

  /// No description provided for @vacciniUpdated.
  ///
  /// In it, this message translates to:
  /// **'{title} · aggiornato {updated}'**
  String vacciniUpdated(String title, String updated);

  /// No description provided for @vacciniNotVerified.
  ///
  /// In it, this message translates to:
  /// **'Per {region} non abbiamo ancora verificato il calendario regionale: mostriamo quello nazionale. Possono esserci differenze locali.'**
  String vacciniNotVerified(String region);

  /// No description provided for @vacciniNoRegion.
  ///
  /// In it, this message translates to:
  /// **'Indica la regione nel profilo per vedere il calendario della tua regione.'**
  String get vacciniNoRegion;

  /// No description provided for @vacciniSetRegion.
  ///
  /// In it, this message translates to:
  /// **'Indica la regione'**
  String get vacciniSetRegion;

  /// No description provided for @vacciniPreterm.
  ///
  /// In it, this message translates to:
  /// **'Nascita a {weeks} settimane di gestazione: il calendario include le eventuali dosi in più previste per i nati pretermine. Le date contano dalla nascita (età anagrafica).'**
  String vacciniPreterm(int weeks);

  /// No description provided for @vacciniDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'Le date indicate sono le prime possibili secondo il calendario ufficiale: la data esatta te la comunica il centro vaccinale. LEO non sostituisce le indicazioni del pediatra.'**
  String get vacciniDisclaimer;

  /// No description provided for @vacciniSources.
  ///
  /// In it, this message translates to:
  /// **'Fonti'**
  String get vacciniSources;

  /// No description provided for @vacciniGroupMonths.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 mese} other{{count} mesi}}'**
  String vacciniGroupMonths(int count);

  /// No description provided for @vacciniGroupWeeks.
  ///
  /// In it, this message translates to:
  /// **'{count} settimane'**
  String vacciniGroupWeeks(int count);

  /// No description provided for @vacciniGroupRsv.
  ///
  /// In it, this message translates to:
  /// **'Anticorpo anti-RSV'**
  String get vacciniGroupRsv;

  /// No description provided for @vacciniGroupFlu.
  ///
  /// In it, this message translates to:
  /// **'Influenza'**
  String get vacciniGroupFlu;

  /// No description provided for @vacciniFrom.
  ///
  /// In it, this message translates to:
  /// **'dal {date}'**
  String vacciniFrom(String date);

  /// No description provided for @vacciniAllDone.
  ///
  /// In it, this message translates to:
  /// **'Fatto'**
  String get vacciniAllDone;

  /// No description provided for @doseOrdinal.
  ///
  /// In it, this message translates to:
  /// **'{n}ª dose'**
  String doseOrdinal(int n);

  /// No description provided for @doseDoneOn.
  ///
  /// In it, this message translates to:
  /// **'Fatta il {date}'**
  String doseDoneOn(String date);

  /// No description provided for @doseUpcoming.
  ///
  /// In it, this message translates to:
  /// **'Prevista dal {date}'**
  String doseUpcoming(String date);

  /// No description provided for @doseDue.
  ///
  /// In it, this message translates to:
  /// **'Da fare: dal {date}'**
  String doseDue(String date);

  /// No description provided for @doseCheck.
  ///
  /// In it, this message translates to:
  /// **'Non risulta segnata: verifica con il centro vaccinale'**
  String get doseCheck;

  /// No description provided for @doseOptional.
  ///
  /// In it, this message translates to:
  /// **'Solo con alcuni vaccini'**
  String get doseOptional;

  /// No description provided for @doseMark.
  ///
  /// In it, this message translates to:
  /// **'Segna come fatta'**
  String get doseMark;

  /// No description provided for @doseGivenOn.
  ///
  /// In it, this message translates to:
  /// **'Data della vaccinazione'**
  String get doseGivenOn;

  /// No description provided for @doseUnmark.
  ///
  /// In it, this message translates to:
  /// **'Annulla registrazione'**
  String get doseUnmark;

  /// No description provided for @doseMarked.
  ///
  /// In it, this message translates to:
  /// **'{name} segnata come fatta'**
  String doseMarked(String name);

  /// No description provided for @doseUnmarked.
  ///
  /// In it, this message translates to:
  /// **'Registrazione annullata'**
  String get doseUnmarked;

  /// No description provided for @doseProtects.
  ///
  /// In it, this message translates to:
  /// **'Protegge da: {what}'**
  String doseProtects(String what);

  /// No description provided for @homeNextVaccines.
  ///
  /// In it, this message translates to:
  /// **'Prossime vaccinazioni'**
  String get homeNextVaccines;

  /// No description provided for @homeVaccinesCheck.
  ///
  /// In it, this message translates to:
  /// **'Da verificare: {names}'**
  String homeVaccinesCheck(String names);

  /// No description provided for @homeVaccinesAllDone.
  ///
  /// In it, this message translates to:
  /// **'Tutte le vaccinazioni previste finora risultano fatte.'**
  String get homeVaccinesAllDone;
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
