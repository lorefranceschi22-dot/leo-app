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
  String get ageNewborn => 'Primo giorno di vita';

  @override
  String ageCorrected(String age) {
    return 'Età corretta: $age';
  }

  @override
  String ageBeforeTerm(String date) {
    return 'Termine previsto: $date';
  }

  @override
  String get eventBreastfeeding => 'Allattamento';

  @override
  String get eventBottle => 'Biberon';

  @override
  String get eventSleep => 'Sonno';

  @override
  String get eventDiaper => 'Pannolino';

  @override
  String get eventMeasure => 'Misure';

  @override
  String get eventOther => 'Altro';

  @override
  String get eventNote => 'Nota';

  @override
  String get sideLeft => 'Sinistro';

  @override
  String get sideRight => 'Destro';

  @override
  String get sideLeftShort => 'SX';

  @override
  String get sideRightShort => 'DX';

  @override
  String lastSide(String side) {
    return 'Ultima volta: $side';
  }

  @override
  String get startLeft => 'Avvia SX';

  @override
  String get startRight => 'Avvia DX';

  @override
  String switchTo(String side) {
    return 'Passa a $side';
  }

  @override
  String get pause => 'Pausa';

  @override
  String get resume => 'Riprendi';

  @override
  String get stop => 'Fine';

  @override
  String get paused => 'In pausa';

  @override
  String get useTimer => 'Timer';

  @override
  String get manualEntry => 'A mano';

  @override
  String get minutesLeft => 'Minuti SX';

  @override
  String get minutesRight => 'Minuti DX';

  @override
  String get feedingNeedsMinutes => 'Inserisci i minuti di almeno un lato';

  @override
  String get startTime => 'Inizio';

  @override
  String get endTime => 'Fine';

  @override
  String get time => 'Ora';

  @override
  String get date => 'Data';

  @override
  String get startNow => 'Inizia ora';

  @override
  String get endBeforeStart => 'La fine deve essere dopo l\'inizio';

  @override
  String get timeInFuture => 'L\'orario non può essere nel futuro';

  @override
  String get bottleMl => 'Quantità (ml)';

  @override
  String get bottleMlInvalid => 'Inserisci i ml (1–500)';

  @override
  String get milkBreast => 'Materno';

  @override
  String get milkFormula => 'Formula';

  @override
  String get milkOther => 'Altro';

  @override
  String get diaperPee => 'Pipì';

  @override
  String get diaperPoo => 'Cacca';

  @override
  String get diaperBoth => 'Entrambi';

  @override
  String get otherTemperature => 'Temperatura';

  @override
  String get otherMedicine => 'Vitamina o farmaco';

  @override
  String get otherBath => 'Bagnetto';

  @override
  String get otherNote => 'Nota';

  @override
  String get temperatureValue => 'Temperatura (°C)';

  @override
  String get temperatureInvalid => 'Valore tra 34 e 43 °C';

  @override
  String get medicineText => 'Cosa è stato dato';

  @override
  String get medicineHelp =>
      'LEO registra solo ciò che scrivi: non suggerisce né controlla dosi. Segui le indicazioni del pediatra.';

  @override
  String get textRequired => 'Scrivi qualcosa';

  @override
  String get noteOptional => 'Nota (facoltativa)';

  @override
  String get measureWeight => 'Peso (kg)';

  @override
  String get measureLength => 'Lunghezza (cm)';

  @override
  String get measureHead => 'Circonferenza cranica (cm)';

  @override
  String get measureAtLeastOne => 'Inserisci almeno una misura';

  @override
  String get measureInvalid => 'Valore non valido';

  @override
  String get measureHelp =>
      'Basta una sola misura; le altre puoi lasciarle vuote.';

  @override
  String savedWhat(String what) {
    return 'Registrato: $what';
  }

  @override
  String deletedWhat(String what) {
    return 'Eliminato: $what';
  }

  @override
  String get ongoing => 'In corso';

  @override
  String get alreadyRunning => 'Già in corso';

  @override
  String get today => 'Oggi';

  @override
  String get yesterday => 'Ieri';

  @override
  String get previousDay => 'Giorno precedente';

  @override
  String get nextDay => 'Giorno successivo';

  @override
  String get registerTitle => 'Registra';

  @override
  String summaryFeeds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poppate',
      one: '1 poppata',
    );
    return '$_temp0';
  }

  @override
  String summaryBottles(int count, int ml) {
    return '$count biberon · $ml ml';
  }

  @override
  String summaryDiapers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pannolini',
      one: '1 pannolino',
    );
    return '$_temp0';
  }

  @override
  String summarySleep(String duration) {
    return 'Sonno $duration';
  }

  @override
  String durationHm(int h, int m) {
    return '$h h $m min';
  }

  @override
  String durationM(int m) {
    return '$m min';
  }

  @override
  String ml(int ml) {
    return '$ml ml';
  }

  @override
  String sleepFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String celsius(String value) {
    return '$value °C';
  }

  @override
  String get noDetails => '—';

  @override
  String get crescitaWeight => 'Peso';

  @override
  String get crescitaLength => 'Lunghezza';

  @override
  String get crescitaHead => 'Cranio';

  @override
  String get crescitaAxisMonths => 'mesi';

  @override
  String get crescitaNoSex =>
      'Indica il sesso nel profilo per vedere le curve OMS: per ora il grafico mostra solo le tue misure.';

  @override
  String get crescitaCorrected =>
      'Nato pretermine: le misure sono posizionate secondo l\'età corretta.';

  @override
  String get crescitaBeforeTerm =>
      'Le misure prese prima del termine previsto non sono confrontabili con queste curve: compaiono solo nell\'elenco.';

  @override
  String get crescitaBeyond =>
      'Le curve OMS di LEO arrivano a 24 mesi: le misure successive compaiono solo nell\'elenco.';

  @override
  String get crescitaLegend =>
      'Linee: 3°, 15°, 50°, 85° e 97° percentile OMS. Tocca un punto o una misura per i dettagli.';

  @override
  String get crescitaDisclaimer =>
      'I grafici descrivono le misure registrate e non sono una valutazione: l\'andamento della crescita lo valuta il pediatra.';

  @override
  String crescitaSource(String source) {
    return 'Fonte: $source';
  }

  @override
  String get crescitaEmptyIndicator =>
      'Nessuna misura di questo tipo. Basta registrarne una.';

  @override
  String get crescitaAdd => 'Aggiungi misura';

  @override
  String get crescitaHistory => 'Storico';

  @override
  String percentileAbout(int n) {
    return 'circa $n° percentile';
  }

  @override
  String get percentileBelow1 => 'sotto il 1° percentile';

  @override
  String get percentileAbove99 => 'sopra il 99° percentile';

  @override
  String percentileExplain(int n) {
    return 'Il percentile indica la posizione rispetto ai bambini dello standard OMS della stessa età e dello stesso sesso: al $n° percentile, circa $n bambini su 100 hanno un valore più basso.';
  }

  @override
  String get percentileExplainExtreme =>
      'Il percentile indica la posizione rispetto ai bambini dello standard OMS della stessa età e dello stesso sesso.';

  @override
  String get percentileCaution =>
      'Un singolo valore non dice se la crescita va bene: conta l\'andamento nel tempo. Per qualsiasi dubbio, parlane con il pediatra.';

  @override
  String get percentileNoSex =>
      'Percentile non disponibile: manca il sesso nel profilo.';

  @override
  String get percentileBeforeTerm =>
      'Percentile non disponibile: misura presa prima del termine previsto.';

  @override
  String get percentileBeyond => 'Percentile non disponibile: oltre i 24 mesi.';

  @override
  String ageAt(String age) {
    return 'Età: $age';
  }

  @override
  String get close => 'Chiudi';

  @override
  String get homeLastFeed => 'Ultima poppata';

  @override
  String get homeLastSleep => 'Ultimo sonno';

  @override
  String get homeLastMeasure => 'Ultima misura';

  @override
  String get homeNone => 'Ancora niente';

  @override
  String homeAgo(String time, String elapsed) {
    return '$time · $elapsed fa';
  }

  @override
  String homeSleepEnded(String time, String elapsed) {
    return 'finito alle $time · $elapsed fa';
  }

  @override
  String get homeToday => 'Oggi';

  @override
  String get homeOpenDiario => 'Apri il diario';

  @override
  String get durationJustNow => 'meno di 1 min';

  @override
  String noteLabel(String text) {
    return 'Nota: $text';
  }

  @override
  String get reportTitle => 'Riepilogo per la visita pediatrica';

  @override
  String reportPeriod(String from, String to) {
    return 'Periodo: $from – $to';
  }

  @override
  String reportBorn(String date) {
    return 'Data di nascita: $date';
  }

  @override
  String reportGestation(int weeks, int days) {
    return 'Età gestazionale alla nascita: $weeks+$days settimane';
  }

  @override
  String get reportSexFemale => 'Femmina';

  @override
  String get reportSexMale => 'Maschio';

  @override
  String get reportSexUnset => 'Sesso non indicato';

  @override
  String get reportQuestions => 'Domande per il pediatra';

  @override
  String get reportDays => 'Riepilogo giornaliero';

  @override
  String get reportColDay => 'Giorno';

  @override
  String get reportColFeeds => 'Poppate (tempo)';

  @override
  String get reportColBottles => 'Biberon (ml)';

  @override
  String get reportColSleep => 'Sonno';

  @override
  String get reportColDiapers => 'Pannolini';

  @override
  String get reportMeasures => 'Misure del periodo';

  @override
  String get reportNoMeasures => 'Nessuna misura nel periodo.';

  @override
  String get reportColDate => 'Data';

  @override
  String get reportColAge => 'Età';

  @override
  String get reportColWeight => 'Peso (kg)';

  @override
  String get reportColLength => 'Lunghezza (cm)';

  @override
  String get reportColHead => 'Cranio (cm)';

  @override
  String get reportColPct => 'Pct OMS';

  @override
  String reportCharts(String date) {
    return 'Curve di crescita OMS (tutte le misure fino al $date)';
  }

  @override
  String get reportNotes => 'Note, temperature, farmaci';

  @override
  String get reportNoNotes => 'Nessuna nota nel periodo.';

  @override
  String reportFooter(String date, String source) {
    return 'Generato da LEO il $date. Dati inseriti dal genitore: non è un referto. Percentili: $source; per i nati pretermine calcolati sull\'età corretta.';
  }

  @override
  String reportPage(int page, int pages) {
    return 'Pagina $page di $pages';
  }

  @override
  String get exportTitle => 'Esporta per il pediatra';

  @override
  String get exportSubtitle =>
      'Un PDF con riepilogo, misure, curve e note da portare alla visita.';

  @override
  String get exportLast7 => 'Ultimi 7 giorni';

  @override
  String get exportLast30 => 'Ultimi 30 giorni';

  @override
  String get exportCustom => 'Date a scelta';

  @override
  String get exportFrom => 'Dal';

  @override
  String get exportTo => 'Al';

  @override
  String get exportQuestionsHint =>
      'Domande da fare (facoltative), una per riga';

  @override
  String get exportCreate => 'Crea PDF';

  @override
  String exportDone(String name) {
    return 'PDF creato: $name';
  }

  @override
  String get exportPrivacy =>
      'Il PDF contiene dati sanitari di tuo figlio: condividilo solo con chi lo cura.';

  @override
  String get pctBelow1 => '<1°';

  @override
  String get pctAbove99 => '>99°';

  @override
  String pctValue(int n) {
    return '$n°';
  }

  @override
  String durationH(int h) {
    return '$h h';
  }

  @override
  String get backupTitle => 'Backup e ripristino';

  @override
  String get backupSubtitle =>
      'Salva tutti i dati in un file protetto da password.';

  @override
  String get backupExplain =>
      'I dati di LEO restano solo su questo dispositivo: se cancelli i dati del browser o cambi telefono, li perdi. Un backup è un file da conservare (per esempio su Drive o in una mail a te stesso) da cui puoi recuperarli.';

  @override
  String get backupCreate => 'Crea backup';

  @override
  String get backupRestore => 'Ripristina da file';

  @override
  String get backupPassword => 'Password del backup';

  @override
  String get backupPasswordRepeat => 'Ripeti la password';

  @override
  String get backupPasswordShort => 'Almeno 8 caratteri';

  @override
  String get backupPasswordMismatch => 'Le password non coincidono';

  @override
  String get backupPasswordWarning =>
      'Senza questa password il backup non si può aprire, da nessuno: nemmeno da LEO. Conservala in un posto sicuro.';

  @override
  String get backupWorking => 'Un momento…';

  @override
  String backupSaved(String name) {
    return 'Backup salvato: $name';
  }

  @override
  String backupRestored(int added, int updated) {
    return 'Ripristino completato: $added voci nuove, $updated aggiornate.';
  }

  @override
  String get backupRestoreExplain =>
      'I dati del file si aggiungono a quelli presenti; una voce già presente viene sostituita solo se nel backup è più recente. Non viene cancellato nulla.';

  @override
  String get backupErrorPassword => 'Password errata.';

  @override
  String get backupErrorFile => 'Questo file non è un backup di LEO.';

  @override
  String get backupErrorVersion =>
      'Questo backup è stato creato da una versione più recente di LEO.';

  @override
  String get backupLastExport => 'Esporta';

  @override
  String get profileTools => 'Dati';

  @override
  String get childRegion => 'Regione di residenza';

  @override
  String get childRegionUnset => 'Non indicata';

  @override
  String get childRegionHelp =>
      'Facoltativa. Serve per mostrarti subito il calendario vaccinale della tua regione; senza, LEO usa quello nazionale.';

  @override
  String get navVaccini => 'Vaccini';

  @override
  String get vacciniTitle => 'Vaccini';

  @override
  String vacciniUpdated(String title, String updated) {
    return '$title · aggiornato $updated';
  }

  @override
  String vacciniNotVerified(String region) {
    return 'Per $region non abbiamo ancora verificato il calendario regionale: mostriamo quello nazionale. Possono esserci differenze locali.';
  }

  @override
  String get vacciniNoRegion =>
      'Indica la regione nel profilo per vedere il calendario della tua regione.';

  @override
  String get vacciniSetRegion => 'Indica la regione';

  @override
  String vacciniPreterm(int weeks) {
    return 'Nascita a $weeks settimane di gestazione: il calendario include le eventuali dosi in più previste per i nati pretermine. Le date contano dalla nascita (età anagrafica).';
  }

  @override
  String get vacciniDisclaimer =>
      'Le date indicate sono le prime possibili secondo il calendario ufficiale: la data esatta te la comunica il centro vaccinale. LEO non sostituisce le indicazioni del pediatra.';

  @override
  String get vacciniSources => 'Fonti';

  @override
  String vacciniGroupMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String vacciniGroupWeeks(int count) {
    return '$count settimane';
  }

  @override
  String get vacciniGroupRsv => 'Anticorpo anti-RSV';

  @override
  String get vacciniGroupFlu => 'Influenza';

  @override
  String vacciniFrom(String date) {
    return 'dal $date';
  }

  @override
  String get vacciniAllDone => 'Fatto';

  @override
  String doseOrdinal(int n) {
    return '$nª dose';
  }

  @override
  String doseDoneOn(String date) {
    return 'Fatta il $date';
  }

  @override
  String doseUpcoming(String date) {
    return 'Prevista dal $date';
  }

  @override
  String doseDue(String date) {
    return 'Da fare: dal $date';
  }

  @override
  String get doseCheck =>
      'Non risulta segnata: verifica con il centro vaccinale';

  @override
  String get doseOptional => 'Solo con alcuni vaccini';

  @override
  String get doseMark => 'Segna come fatta';

  @override
  String get doseGivenOn => 'Data della vaccinazione';

  @override
  String get doseUnmark => 'Annulla registrazione';

  @override
  String doseMarked(String name) {
    return '$name segnata come fatta';
  }

  @override
  String get doseUnmarked => 'Registrazione annullata';

  @override
  String doseProtects(String what) {
    return 'Protegge da: $what';
  }

  @override
  String get homeNextVaccines => 'Prossime vaccinazioni';

  @override
  String homeVaccinesCheck(String names) {
    return 'Da verificare: $names';
  }

  @override
  String get homeVaccinesAllDone =>
      'Tutte le vaccinazioni previste finora risultano fatte.';
}
