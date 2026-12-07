import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';

import 'database.dart';

/// Backup dei dati in un file cifrato con una password scelta dal genitore.
///
/// Formato (JSON): un'intestazione in chiaro con i parametri di cifratura e
/// i dati cifrati con AES-256-GCM; la chiave deriva dalla password con
/// PBKDF2-HMAC-SHA256. L'intestazione è autenticata (AAD): se viene
/// alterata il file non si apre. Senza la password i dati non sono
/// recuperabili, da nessuno.
class BackupService {
  BackupService(this.db, {this.iterations = defaultIterations});

  final LeoDatabase db;

  /// Iterazioni PBKDF2 (raccomandazione OWASP 2023 per SHA-256).
  static const defaultIterations = 600000;
  final int iterations;

  static const format = 'leo-backup';
  static const version = 1;
  static const minPasswordLength = 8;
  static const fileExtension = 'leo';

  // ------------------------------------------------------------- Esporta

  Future<Uint8List> export(String password, {DateTime? now}) async {
    _checkPassword(password);
    final children = await (db.select(
      db.children,
    )..where((c) => c.deletedAt.isNull())).get();
    final events = await (db.select(
      db.diaryEvents,
    )..where((e) => e.deletedAt.isNull())).get();
    final measures = await (db.select(
      db.measurements,
    )..where((m) => m.deletedAt.isNull())).get();
    final doses = await (db.select(
      db.vaccineDoses,
    )..where((v) => v.deletedAt.isNull())).get();
    final keep = children.map((c) => c.id).toSet();

    final payload = utf8.encode(
      jsonEncode({
        'schema': db.schemaVersion,
        'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
        'children': [for (final c in children) c.toJson()],
        'events': [
          for (final e in events)
            if (keep.contains(e.childId)) e.toJson(),
        ],
        'measurements': [
          for (final m in measures)
            if (keep.contains(m.childId)) m.toJson(),
        ],
        'vaccineDoses': [
          for (final v in doses)
            if (keep.contains(v.childId)) v.toJson(),
        ],
      }),
    );

    final salt = _random(16);
    final nonce = _random(12);
    final header = {
      'format': format,
      'version': version,
      'kdf': {
        'name': 'pbkdf2-hmac-sha256',
        'iterations': iterations,
        'salt': base64Encode(salt),
      },
      'cipher': {'name': 'aes-256-gcm', 'nonce': base64Encode(nonce)},
    };
    final key = await _key(password, salt, iterations);
    final box = await AesGcm.with256bits().encrypt(
      payload,
      secretKey: key,
      nonce: nonce,
      aad: _aad(header),
    );
    return Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          ...header,
          'data': base64Encode([...box.cipherText, ...box.mac.bytes]),
        }),
      ),
    );
  }

  // ------------------------------------------------------------ Ripristina

  /// Legge un backup e unisce i dati: le voci nuove vengono aggiunte, quelle
  /// già presenti vengono sostituite solo se nel backup sono più recenti.
  Future<RestoreResult> restore(Uint8List file, String password) async {
    final Map<String, Object?> envelope;
    try {
      envelope = (jsonDecode(utf8.decode(file)) as Map).cast();
    } catch (_) {
      throw const BackupException(BackupError.notABackup);
    }
    if (envelope['format'] != format) {
      throw const BackupException(BackupError.notABackup);
    }
    if (envelope['version'] != version) {
      throw const BackupException(BackupError.unsupportedVersion);
    }

    final List<int> plain;
    try {
      final kdf = (envelope['kdf'] as Map).cast<String, Object?>();
      final cipher = (envelope['cipher'] as Map).cast<String, Object?>();
      final salt = base64Decode(kdf['salt'] as String);
      final nonce = base64Decode(cipher['nonce'] as String);
      final data = base64Decode(envelope['data'] as String);
      final header = {
        'format': envelope['format'],
        'version': envelope['version'],
        'kdf': kdf,
        'cipher': cipher,
      };
      final key = await _key(password, salt, kdf['iterations'] as int);
      plain = await AesGcm.with256bits().decrypt(
        SecretBox(
          data.sublist(0, data.length - 16),
          nonce: nonce,
          mac: Mac(data.sublist(data.length - 16)),
        ),
        secretKey: key,
        aad: _aad(header),
      );
    } on SecretBoxAuthenticationError {
      throw const BackupException(BackupError.wrongPassword);
    } catch (_) {
      throw const BackupException(BackupError.notABackup);
    }

    final p = (jsonDecode(utf8.decode(plain)) as Map).cast<String, Object?>();
    if ((p['schema'] as int) > db.schemaVersion) {
      throw const BackupException(BackupError.unsupportedVersion);
    }
    // Una sezione assente (backup di una versione precedente) è vuota.
    List<Map<String, dynamic>> list(String k) => [
      for (final x in (p[k] as List?) ?? const [])
        (x as Map).cast<String, dynamic>(),
    ];

    var added = 0, updated = 0;
    await db.transaction(() async {
      Future<void> upsert<T extends Table, D>(
        TableInfo<T, D> table,
        Insertable<D> row,
        String id,
        DateTime updatedAt,
        DateTime? Function(D) existingUpdatedAt,
        Expression<bool> Function(T) whereId,
      ) async {
        final existing = await (db.select(
          table,
        )..where(whereId)).getSingleOrNull();
        if (existing == null) {
          await db.into(table).insert(row);
          added++;
        } else if (updatedAt.isAfter(existingUpdatedAt(existing)!)) {
          await db.into(table).insertOnConflictUpdate(row);
          updated++;
        }
      }

      for (final j in list('children')) {
        final c = Child.fromJson(j);
        await upsert(
          db.children,
          c,
          c.id,
          c.updatedAt,
          (x) => x.updatedAt,
          (t) => t.id.equals(c.id),
        );
      }
      for (final j in list('events')) {
        final e = DiaryEvent.fromJson(j);
        await upsert(
          db.diaryEvents,
          e,
          e.id,
          e.updatedAt,
          (x) => x.updatedAt,
          (t) => t.id.equals(e.id),
        );
      }
      for (final j in list('measurements')) {
        final m = Measurement.fromJson(j);
        await upsert(
          db.measurements,
          m,
          m.id,
          m.updatedAt,
          (x) => x.updatedAt,
          (t) => t.id.equals(m.id),
        );
      }
      for (final j in list('vaccineDoses')) {
        final v = VaccineDose.fromJson(j);
        await upsert(
          db.vaccineDoses,
          v,
          v.id,
          v.updatedAt,
          (x) => x.updatedAt,
          (t) => t.id.equals(v.id),
        );
      }
    });
    return RestoreResult(added: added, updated: updated);
  }

  // ---------------------------------------------------------------- Utilità

  static void _checkPassword(String p) {
    if (p.length < minPasswordLength) {
      throw const BackupException(BackupError.weakPassword);
    }
  }

  static Future<SecretKey> _key(String password, List<int> salt, int iter) =>
      Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iter,
        bits: 256,
      ).deriveKeyFromPassword(password: password, nonce: salt);

  static List<int> _aad(Map<String, Object?> header) =>
      utf8.encode(jsonEncode(header));

  static List<int> _random(int n) => SecretKeyData.random(length: n).bytes;
}

class RestoreResult {
  const RestoreResult({required this.added, required this.updated});
  final int added;
  final int updated;
}

enum BackupError { notABackup, unsupportedVersion, wrongPassword, weakPassword }

class BackupException implements Exception {
  const BackupException(this.error);
  final BackupError error;

  @override
  String toString() => 'BackupException(${error.name})';
}
