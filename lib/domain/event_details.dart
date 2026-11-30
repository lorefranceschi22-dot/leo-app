import '../data/database.dart';

/// Dettagli tipizzati salvati nel campo JSON `details` degli eventi.
/// Ogni classe sa leggersi da e scriversi in una mappa JSON.

enum Side { left, right }

/// Allattamento al seno. Il timer accumula i secondi per lato: `running`
/// indica il lato in corso e da quando. In pausa `running` è nullo ma
/// l'evento resta aperto (fine vuota) finché non si preme "Fine".
class FeedingDetails {
  const FeedingDetails({
    this.leftSeconds = 0,
    this.rightSeconds = 0,
    this.lastSide,
    this.runningSide,
    this.runningSince,
  });

  final int leftSeconds;
  final int rightSeconds;

  /// Ultimo lato usato: serve per suggerire da quale iniziare la prossima volta.
  final Side? lastSide;
  final Side? runningSide;
  final DateTime? runningSince;

  bool get isRunning => runningSide != null;

  factory FeedingDetails.fromJson(Map<String, Object?> j) => FeedingDetails(
    leftSeconds: (j['left'] as num?)?.toInt() ?? 0,
    rightSeconds: (j['right'] as num?)?.toInt() ?? 0,
    lastSide: _side(j['lastSide']),
    runningSide: _side(j['runningSide']),
    runningSince: j['runningSince'] == null
        ? null
        : DateTime.parse(j['runningSince'] as String),
  );

  Map<String, Object?> toJson() => {
    'left': leftSeconds,
    'right': rightSeconds,
    if (lastSide != null) 'lastSide': lastSide!.name,
    if (runningSide != null) 'runningSide': runningSide!.name,
    if (runningSince != null)
      'runningSince': runningSince!.toUtc().toIso8601String(),
  };

  /// Inserimento manuale: minuti per lato. Ultimo lato = quello indicato,
  /// altrimenti l'unico con minuti.
  factory FeedingDetails.manual({
    required int leftMinutes,
    required int rightMinutes,
    Side? lastSide,
  }) => FeedingDetails(
    leftSeconds: leftMinutes * 60,
    rightSeconds: rightMinutes * 60,
    lastSide:
        lastSide ??
        (rightMinutes > 0 && leftMinutes == 0
            ? Side.right
            : (leftMinutes > 0 ? Side.left : null)),
  );

  int secondsFor(Side side, DateTime now) {
    final base = side == Side.left ? leftSeconds : rightSeconds;
    if (runningSide != side || runningSince == null) return base;
    final extra = now.difference(runningSince!).inSeconds;
    return base + (extra > 0 ? extra : 0);
  }

  Duration total(DateTime now) => Duration(
    seconds: secondsFor(Side.left, now) + secondsFor(Side.right, now),
  );

  /// Avvia (o cambia) lato: il tempo del lato precedente viene accumulato.
  FeedingDetails start(Side side, DateTime now) {
    final p = pause(now);
    return FeedingDetails(
      leftSeconds: p.leftSeconds,
      rightSeconds: p.rightSeconds,
      lastSide: side,
      runningSide: side,
      runningSince: now,
    );
  }

  FeedingDetails pause(DateTime now) => FeedingDetails(
    leftSeconds: secondsFor(Side.left, now),
    rightSeconds: secondsFor(Side.right, now),
    lastSide: lastSide,
  );

  FeedingDetails resume(DateTime now) =>
      lastSide == null ? this : start(lastSide!, now);

  static Side? _side(Object? v) =>
      v == null ? null : Side.values.byName(v as String);
}

enum MilkType { breast, formula, other }

class BottleDetails {
  const BottleDetails({required this.ml, this.milk});
  final int ml;
  final MilkType? milk;

  factory BottleDetails.fromJson(Map<String, Object?> j) => BottleDetails(
    ml: (j['ml'] as num?)?.toInt() ?? 0,
    milk: j['milk'] == null
        ? null
        : MilkType.values.byName(j['milk'] as String),
  );

  Map<String, Object?> toJson() => {
    'ml': ml,
    if (milk != null) 'milk': milk!.name,
  };
}

class DiaperDetails {
  const DiaperDetails({required this.pee, required this.poo});
  final bool pee;
  final bool poo;

  factory DiaperDetails.fromJson(Map<String, Object?> j) =>
      DiaperDetails(pee: j['pee'] == true, poo: j['poo'] == true);

  Map<String, Object?> toJson() => {'pee': pee, 'poo': poo};
}

enum OtherKind { temperature, medicine, bath, other }

/// Voci di "Altro". LEO registra solo ciò che il genitore scrive:
/// nessuna interpretazione della temperatura, nessuna dose suggerita.
class OtherDetails {
  const OtherDetails({required this.kind, this.celsius, this.text});
  final OtherKind kind;
  final double? celsius;
  final String? text;

  factory OtherDetails.fromJson(Map<String, Object?> j) => OtherDetails(
    kind: OtherKind.values.byName((j['kind'] as String?) ?? 'other'),
    celsius: (j['celsius'] as num?)?.toDouble(),
    text: j['text'] as String?,
  );

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    if (celsius != null) 'celsius': celsius,
    if (text != null) 'text': text,
  };
}

/// Valori ammessi per la temperatura registrata.
const minCelsius = 34.0;
const maxCelsius = 43.0;

/// Riepilogo descrittivo di un giorno (nessuna valutazione).
class DaySummary {
  const DaySummary({
    required this.feeds,
    required this.feedingTime,
    required this.bottles,
    required this.bottleMl,
    required this.sleep,
    required this.diapers,
  });

  final int feeds;
  final Duration feedingTime;
  final int bottles;
  final int bottleMl;

  /// Sonno che cade dentro il giorno (un sonno notturno viene diviso
  /// tra i due giorni).
  final Duration sleep;
  final int diapers;

  static DaySummary of(
    List<DiaryEvent> events,
    DateTime day,
    DateTime now,
    Map<String, Object?> Function(DiaryEvent) details,
  ) {
    final from = DateTime(day.year, day.month, day.day);
    final to = DateTime(day.year, day.month, day.day + 1);
    bool startsToday(DiaryEvent e) =>
        !e.startAt.isBefore(from) && e.startAt.isBefore(to);

    var feeds = 0, bottles = 0, ml = 0, diapers = 0;
    var feedingTime = Duration.zero, sleep = Duration.zero;
    for (final e in events) {
      switch (e.type) {
        case EventType.breastfeeding when startsToday(e):
          feeds++;
          feedingTime += FeedingDetails.fromJson(details(e)).total(now);
        case EventType.bottle when startsToday(e):
          bottles++;
          ml += BottleDetails.fromJson(details(e)).ml;
        case EventType.diaper when startsToday(e):
          diapers++;
        case EventType.sleep:
          final start = e.startAt.isBefore(from) ? from : e.startAt;
          var end = e.endAt ?? now;
          if (end.isAfter(to)) end = to;
          if (end.isAfter(start)) sleep += end.difference(start);
        default:
          break;
      }
    }
    return DaySummary(
      feeds: feeds,
      feedingTime: feedingTime,
      bottles: bottles,
      bottleMl: ml,
      sleep: sleep,
      diapers: diapers,
    );
  }
}
