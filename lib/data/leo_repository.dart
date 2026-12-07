import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'database.dart';

/// Unico punto d'accesso ai dati per le schermate.
///
/// Le letture escludono sempre le righe cancellate. Le cancellazioni sono
/// morbide: [restoreEvent] / [restoreMeasurement] le annullano, e
/// [purgeDeleted] le elimina davvero dopo [keepDeletedFor].
class LeoRepository {
  LeoRepository(this.db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final LeoDatabase db;
  final DateTime Function() _now;
  static const _uuid = Uuid();
  static const keepDeletedFor = Duration(days: 7);

  // ---------------------------------------------------------------- Bambini

  Stream<List<Child>> watchChildren() =>
      (db.select(db.children)
            ..where((c) => c.deletedAt.isNull())
            ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
          .watch();

  Future<String> addChild({
    required String name,
    required String birthDate,
    Sex? sex,
    int? gestationWeeks,
    int? gestationDays,
    String? note,
    String? region,
  }) async {
    _checkBirthDate(birthDate);
    final id = _uuid.v4();
    final now = _now();
    await db
        .into(db.children)
        .insert(
          ChildrenCompanion.insert(
            id: id,
            name: name.trim(),
            birthDate: birthDate,
            sex: Value(sex),
            gestationWeeks: Value(gestationWeeks),
            gestationDays: Value(gestationDays),
            note: Value(note),
            region: Value(region),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> updateChild(Child child) async {
    _checkBirthDate(child.birthDate);
    await db
        .update(db.children)
        .replace(child.copyWith(name: child.name.trim(), updatedAt: _now()));
  }

  /// Nasconde il bambino (e quindi i suoi dati); annullabile con
  /// [restoreChild] per [keepDeletedFor].
  Future<void> deleteChild(String id) =>
      (db.update(db.children)..where((c) => c.id.equals(id))).write(
        ChildrenCompanion(deletedAt: Value(_now())),
      );

  Future<void> restoreChild(String id) =>
      (db.update(db.children)..where((c) => c.id.equals(id))).write(
        const ChildrenCompanion(deletedAt: Value(null)),
      );

  // ----------------------------------------------------------------- Eventi

  /// Eventi che toccano il giorno locale [day]: iniziati quel giorno, oppure
  /// iniziati prima e finiti (o ancora in corso) dopo la mezzanotte.
  Stream<List<DiaryEvent>> watchEventsOfDay(String childId, DateTime day) {
    final from = DateTime(day.year, day.month, day.day);
    final to = DateTime(day.year, day.month, day.day + 1);
    return (db.select(db.diaryEvents)
          ..where(
            (e) =>
                e.childId.equals(childId) &
                e.deletedAt.isNull() &
                e.startAt.isSmallerThanValue(to) &
                (e.endAt.isNull() & e.type.isInValues(_durationTypes) |
                    e.endAt.isBiggerOrEqualValue(from) |
                    e.startAt.isBiggerOrEqualValue(from)),
          )
          ..orderBy([(e) => OrderingTerm.desc(e.startAt)]))
        .watch();
  }

  /// Eventi con durata ancora aperti (timer attivi) per il bambino.
  Stream<List<DiaryEvent>> watchOngoing(String childId) =>
      (db.select(db.diaryEvents)..where(
            (e) =>
                e.childId.equals(childId) &
                e.deletedAt.isNull() &
                e.endAt.isNull() &
                e.type.isInValues(_durationTypes),
          ))
          .watch();

  Future<String> addEvent({
    required String childId,
    required EventType type,
    DateTime? startAt,
    DateTime? endAt,
    Map<String, Object?>? details,
    String? note,
    EntrySource source = EntrySource.manual,
  }) async {
    final start = startAt ?? _now();
    if (endAt != null && endAt.isBefore(start)) {
      throw ArgumentError('La fine non può precedere l’inizio.');
    }
    final id = _uuid.v4();
    final now = _now();
    await db
        .into(db.diaryEvents)
        .insert(
          DiaryEventsCompanion.insert(
            id: id,
            childId: childId,
            type: type,
            startAt: start,
            endAt: Value(endAt),
            details: Value(details == null ? null : jsonEncode(details)),
            note: Value(note),
            source: Value(source),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  /// L'ultimo evento di un tipo (es. per suggerire il lato del seno).
  Stream<DiaryEvent?> watchLastOfType(String childId, EventType type) =>
      watchLastOfTypes(childId, [type]);

  /// L'ultimo evento tra più tipi (es. poppata o biberon).
  Stream<DiaryEvent?> watchLastOfTypes(String childId, List<EventType> types) =>
      (db.select(db.diaryEvents)
            ..where(
              (e) =>
                  e.childId.equals(childId) &
                  e.deletedAt.isNull() &
                  e.type.isInValues(types),
            )
            ..orderBy([(e) => OrderingTerm.desc(e.startAt)])
            ..limit(1))
          .watchSingleOrNull();

  /// L'ultima misura registrata (qualsiasi tipo).
  Stream<Measurement?> watchLastMeasurement(String childId) =>
      (db.select(db.measurements)
            ..where((m) => m.childId.equals(childId) & m.deletedAt.isNull())
            ..orderBy([(m) => OrderingTerm.desc(m.measuredAt)])
            ..limit(1))
          .watchSingleOrNull();

  /// Modifica una voce esistente dal suo pannello.
  Future<void> editEvent(
    DiaryEvent e, {
    required DateTime startAt,
    DateTime? endAt,
    Map<String, Object?>? details,
    String? note,
  }) {
    if (endAt != null && endAt.isBefore(startAt)) {
      throw ArgumentError('La fine non può precedere l’inizio.');
    }
    return updateEvent(
      e.copyWith(
        startAt: startAt,
        endAt: Value(endAt),
        details: Value(details == null ? null : jsonEncode(details)),
        note: Value(note),
      ),
    );
  }

  /// Aggiorna solo i dettagli JSON (es. il timer dell'allattamento).
  Future<void> updateDetails(String id, Map<String, Object?> details) =>
      (db.update(db.diaryEvents)..where((e) => e.id.equals(id))).write(
        DiaryEventsCompanion(
          details: Value(jsonEncode(details)),
          updatedAt: Value(_now()),
        ),
      );

  /// Chiude un evento in corso (ferma il timer).
  Future<void> stopEvent(String id, {DateTime? endAt}) async {
    final end = endAt ?? _now();
    await (db.update(db.diaryEvents)..where((e) => e.id.equals(id))).write(
      DiaryEventsCompanion(endAt: Value(end), updatedAt: Value(_now())),
    );
  }

  Future<void> updateEvent(DiaryEvent event) =>
      db.update(db.diaryEvents).replace(event.copyWith(updatedAt: _now()));

  Future<void> deleteEvent(String id) =>
      (db.update(db.diaryEvents)..where((e) => e.id.equals(id))).write(
        DiaryEventsCompanion(deletedAt: Value(_now())),
      );

  Future<void> restoreEvent(String id) =>
      (db.update(db.diaryEvents)..where((e) => e.id.equals(id))).write(
        const DiaryEventsCompanion(deletedAt: Value(null)),
      );

  static Map<String, Object?> decodeDetails(DiaryEvent e) => e.details == null
      ? const {}
      : (jsonDecode(e.details!) as Map).cast<String, Object?>();

  // ------------------------------------------------------------------ Misure

  Stream<List<Measurement>> watchMeasurements(String childId) =>
      (db.select(db.measurements)
            ..where((m) => m.childId.equals(childId) & m.deletedAt.isNull())
            ..orderBy([(m) => OrderingTerm.asc(m.measuredAt)]))
          .watch();

  /// Misure prese nel giorno locale [day], per la timeline del diario.
  Stream<List<Measurement>> watchMeasurementsOfDay(
    String childId,
    DateTime day,
  ) {
    final from = DateTime(day.year, day.month, day.day);
    final to = DateTime(day.year, day.month, day.day + 1);
    return (db.select(db.measurements)..where(
          (m) =>
              m.childId.equals(childId) &
              m.deletedAt.isNull() &
              m.measuredAt.isBiggerOrEqualValue(from) &
              m.measuredAt.isSmallerThanValue(to),
        ))
        .watch();
  }

  /// Basta una sola misura; le altre restano vuote (nessuna interpolazione).
  Future<String> addMeasurement({
    required String childId,
    DateTime? measuredAt,
    int? weightGrams,
    int? lengthMm,
    int? headCircumferenceMm,
    String? note,
    EntrySource source = EntrySource.manual,
  }) async {
    if (weightGrams == null &&
        lengthMm == null &&
        headCircumferenceMm == null) {
      throw ArgumentError('Serve almeno una misura.');
    }
    final id = _uuid.v4();
    final now = _now();
    await db
        .into(db.measurements)
        .insert(
          MeasurementsCompanion.insert(
            id: id,
            childId: childId,
            measuredAt: measuredAt ?? now,
            weightGrams: Value(weightGrams),
            lengthMm: Value(lengthMm),
            headCircumferenceMm: Value(headCircumferenceMm),
            note: Value(note),
            source: Value(source),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> updateMeasurement(Measurement m) =>
      db.update(db.measurements).replace(m.copyWith(updatedAt: _now()));

  Future<void> deleteMeasurement(String id) =>
      (db.update(db.measurements)..where((m) => m.id.equals(id))).write(
        MeasurementsCompanion(deletedAt: Value(_now())),
      );

  Future<void> restoreMeasurement(String id) =>
      (db.update(db.measurements)..where((m) => m.id.equals(id))).write(
        const MeasurementsCompanion(deletedAt: Value(null)),
      );

  // ----------------------------------------------------------------- Vaccini

  /// Dosi segnate come fatte per il bambino.
  Stream<List<VaccineDose>> watchVaccineDoses(String childId) => (db.select(
    db.vaccineDoses,
  )..where((v) => v.childId.equals(childId) & v.deletedAt.isNull())).watch();

  /// Segna (o corregge) una dose come fatta il giorno [givenOn]
  /// ('AAAA-MM-GG'). Per ogni dose resta una sola registrazione attiva.
  Future<String> markVaccineDose({
    required String childId,
    required String doseKey,
    required String givenOn,
    String? note,
  }) async {
    _checkBirthDate(givenOn);
    final now = _now();
    return db.transaction(() async {
      final existing =
          await (db.select(db.vaccineDoses)..where(
                (v) =>
                    v.childId.equals(childId) &
                    v.doseKey.equals(doseKey) &
                    v.deletedAt.isNull(),
              ))
              .getSingleOrNull();
      if (existing != null) {
        await db
            .update(db.vaccineDoses)
            .replace(
              existing.copyWith(
                givenOn: givenOn,
                note: Value(note),
                updatedAt: now,
              ),
            );
        return existing.id;
      }
      final id = _uuid.v4();
      await db
          .into(db.vaccineDoses)
          .insert(
            VaccineDosesCompanion.insert(
              id: id,
              childId: childId,
              doseKey: doseKey,
              givenOn: givenOn,
              note: Value(note),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return id;
    });
  }

  Future<void> deleteVaccineDose(String id) =>
      (db.update(db.vaccineDoses)..where((v) => v.id.equals(id))).write(
        VaccineDosesCompanion(deletedAt: Value(_now())),
      );

  Future<void> restoreVaccineDose(String id) =>
      (db.update(db.vaccineDoses)..where((v) => v.id.equals(id))).write(
        const VaccineDosesCompanion(deletedAt: Value(null)),
      );

  // ------------------------------------------------------- Report e backup

  /// Eventi che toccano l'intervallo di giorni locali [from]-[to] compresi.
  Future<List<DiaryEvent>> eventsBetween(
    String childId,
    DateTime from,
    DateTime to,
  ) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day + 1);
    return (db.select(db.diaryEvents)
          ..where(
            (e) =>
                e.childId.equals(childId) &
                e.deletedAt.isNull() &
                e.startAt.isSmallerThanValue(end) &
                (e.startAt.isBiggerOrEqualValue(start) |
                    e.endAt.isBiggerOrEqualValue(start)),
          )
          ..orderBy([(e) => OrderingTerm.asc(e.startAt)]))
        .get();
  }

  Future<List<Measurement>> measurementsOf(String childId) =>
      watchMeasurements(childId).first;

  // ---------------------------------------------------------------- Pulizia

  /// Elimina davvero ciò che è stato cancellato da più di [keepDeletedFor].
  Future<void> purgeDeleted() async {
    final limit = _now().subtract(keepDeletedFor);
    await db.transaction(() async {
      await (db.delete(
        db.diaryEvents,
      )..where((e) => e.deletedAt.isSmallerThanValue(limit))).go();
      await (db.delete(
        db.measurements,
      )..where((m) => m.deletedAt.isSmallerThanValue(limit))).go();
      await (db.delete(
        db.vaccineDoses,
      )..where((v) => v.deletedAt.isSmallerThanValue(limit))).go();

      // Bambini cancellati: prima tutti i loro dati, poi il profilo.
      final gone = db.selectOnly(db.children)
        ..addColumns([db.children.id])
        ..where(db.children.deletedAt.isSmallerThanValue(limit));
      await (db.delete(
        db.diaryEvents,
      )..where((e) => e.childId.isInQuery(gone))).go();
      await (db.delete(
        db.measurements,
      )..where((m) => m.childId.isInQuery(gone))).go();
      await (db.delete(
        db.vaccineDoses,
      )..where((v) => v.childId.isInQuery(gone))).go();
      await (db.delete(
        db.children,
      )..where((c) => c.deletedAt.isSmallerThanValue(limit))).go();
    });
  }

  // ------------------------------------------------------------------ Utilità

  /// Tipi che hanno una durata e possono restare "in corso".
  static const _durationTypes = [EventType.breastfeeding, EventType.sleep];

  static void _checkBirthDate(String d) {
    final parsed = DateTime.tryParse(d);
    if (parsed == null ||
        !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(d) ||
        _ymd(parsed) != d) {
      throw ArgumentError('Data di nascita non valida: $d');
    }
  }

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
