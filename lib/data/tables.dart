import 'package:drift/drift.dart';

/// Struttura dati di LEO (PDF, sezione 15), rivista:
/// - una sola tabella per gli eventi del diario, una per le misure
///   (niente duplicazione "Misure" evento/misurazione);
/// - più bambini fin da subito;
/// - cancellazione morbida (`deletedAt`) per poter annullare;
/// - istanti salvati come Unix time (indipendenti dal fuso e dall'ora legale),
///   mostrati in ora locale;
/// - `source` e `createdBy` già pronti per voce e caregiver.
///
/// Gli id sono UUID testuali: serviranno quando ci sarà la sincronizzazione
/// tra più telefoni, dove gli id numerici progressivi entrerebbero in conflitto.

enum Sex { female, male }

enum EventType { breastfeeding, bottle, sleep, diaper, note, other }

enum EntrySource { manual, voice, import }

/// Campi comuni a ogni riga modificabile dall'utente.
mixin Tracked on Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Valorizzato quando l'utente cancella: la riga resta per l'annulla e
  /// viene eliminata davvero dopo qualche giorno.
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

@DataClassName('Child')
class Children extends Table with Tracked {
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// Data di nascita come giorno di calendario 'AAAA-MM-GG', non come istante:
  /// non deve spostarsi se si cambia fuso orario.
  TextColumn get birthDate => text().withLength(min: 10, max: 10)();

  /// Necessario per le curve OMS, che sono distinte per sesso.
  TextColumn get sex => textEnum<Sex>().nullable()();

  /// Età gestazionale alla nascita (es. 36 settimane + 4 giorni), per l'età
  /// corretta dei prematuri.
  IntColumn get gestationWeeks => integer().nullable()();
  IntColumn get gestationDays => integer().nullable()();

  TextColumn get note => text().nullable()();

  /// Regione di residenza (codice, es. 'lombardia'), per il calendario
  /// vaccinale. Facoltativa: senza si usa il calendario nazionale.
  TextColumn get region => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DiaryEvent')
class DiaryEvents extends Table with Tracked {
  TextColumn get childId => text().references(Children, #id)();
  TextColumn get type => textEnum<EventType>()();
  DateTimeColumn get startAt => dateTime()();

  /// Nullo finché l'evento è in corso (sonno o allattamento col timer attivo).
  /// Per gli eventi istantanei (pannolino, nota) è nullo per sempre.
  DateTimeColumn get endAt => dateTime().nullable()();

  /// Dettagli specifici del tipo in JSON (lato del seno, ml, pipì/cacca…).
  TextColumn get details => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get source =>
      textEnum<EntrySource>().withDefault(Constant(EntrySource.manual.name))();

  /// Chi ha registrato l'evento: vuoto finché non ci sono i caregiver.
  TextColumn get createdBy => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (end_at IS NULL OR end_at >= start_at)',
  ];
}

@DataClassName('Measurement')
class Measurements extends Table with Tracked {
  TextColumn get childId => text().references(Children, #id)();
  DateTimeColumn get measuredAt => dateTime()();

  // Interi per evitare arrotondamenti: grammi e millimetri.
  IntColumn get weightGrams => integer().nullable()();
  IntColumn get lengthMm => integer().nullable()();
  IntColumn get headCircumferenceMm => integer().nullable()();

  TextColumn get note => text().nullable()();
  TextColumn get source =>
      textEnum<EntrySource>().withDefault(Constant(EntrySource.manual.name))();
  TextColumn get createdBy => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  /// Requisito approvato (PDF, sezione 8): basta una sola misura per salvare.
  @override
  List<String> get customConstraints => [
    'CHECK (weight_grams IS NOT NULL OR length_mm IS NOT NULL '
        'OR head_circumference_mm IS NOT NULL)',
    'CHECK (weight_grams IS NULL OR weight_grams > 0)',
    'CHECK (length_mm IS NULL OR length_mm > 0)',
    'CHECK (head_circumference_mm IS NULL OR head_circumference_mm > 0)',
  ];
}

/// Dose di vaccino che il genitore ha segnato come fatta. Le dosi
/// "previste" non si salvano: si calcolano dal calendario.
@DataClassName('VaccineDose')
class VaccineDoses extends Table with Tracked {
  TextColumn get childId => text().references(Children, #id)();

  /// Chiave stabile della dose nel calendario, es. 'esavalente-1'.
  TextColumn get doseKey => text()();

  /// Giorno della somministrazione 'AAAA-MM-GG'.
  TextColumn get givenOn => text().withLength(min: 10, max: 10)();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
