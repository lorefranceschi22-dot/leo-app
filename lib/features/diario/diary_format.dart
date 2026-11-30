import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/leo_repository.dart';
import '../../domain/event_details.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';

/// Aspetto (icona, colore, nome) di ogni voce del diario.
class EntryStyle {
  const EntryStyle(this.icon, this.color);
  final IconData icon;
  final Color color;

  static EntryStyle of(EventType t) => switch (t) {
    EventType.breastfeeding => const EntryStyle(
      Icons.favorite_rounded,
      LeoColors.coral,
    ),
    EventType.bottle => const EntryStyle(
      Icons.local_drink_rounded,
      LeoColors.coral,
    ),
    EventType.sleep => const EntryStyle(
      Icons.bedtime_rounded,
      LeoColors.lavender,
    ),
    EventType.diaper => const EntryStyle(
      Icons.baby_changing_station_rounded,
      LeoColors.teal,
    ),
    EventType.note => const EntryStyle(
      Icons.sticky_note_2_rounded,
      LeoColors.purple,
    ),
    EventType.other => const EntryStyle(Icons.add_rounded, LeoColors.gold),
  };

  static const measure = EntryStyle(Icons.straighten_rounded, LeoColors.teal);
}

/// Testi del diario (descrittivi: nessuna valutazione dei valori).
class DiaryText {
  DiaryText(this.l);
  final AppLocalizations l;

  static final _hm = DateFormat.Hm('it');
  static final _num1 = NumberFormat('0.0', 'it');
  static final _num2 = NumberFormat('0.00', 'it');

  String time(DateTime t) => _hm.format(t);

  String duration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h == 0) return l.durationM(m);
    return m == 0 ? l.durationH(h) : l.durationHm(h, m);
  }

  /// Timer: 05:07 oppure 1:05:07.
  static String clock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  String side(Side s) => s == Side.left ? l.sideLeft : l.sideRight;
  String sideShort(Side s) =>
      s == Side.left ? l.sideLeftShort : l.sideRightShort;

  String type(EventType t) => switch (t) {
    EventType.breastfeeding => l.eventBreastfeeding,
    EventType.bottle => l.eventBottle,
    EventType.sleep => l.eventSleep,
    EventType.diaper => l.eventDiaper,
    EventType.note => l.eventNote,
    EventType.other => l.eventOther,
  };

  String otherKind(OtherKind k) => switch (k) {
    OtherKind.temperature => l.otherTemperature,
    OtherKind.medicine => l.otherMedicine,
    OtherKind.bath => l.otherBath,
    OtherKind.other => l.otherNote,
  };

  String milk(MilkType m) => switch (m) {
    MilkType.breast => l.milkBreast,
    MilkType.formula => l.milkFormula,
    MilkType.other => l.milkOther,
  };

  String celsius(double c) => l.celsius(_num1.format(c));

  /// Titolo della voce in timeline.
  String title(DiaryEvent e) {
    if (e.type == EventType.other) {
      return otherKind(
        OtherDetails.fromJson(LeoRepository.decodeDetails(e)).kind,
      );
    }
    return type(e.type);
  }

  /// Riga di dettaglio della voce in timeline.
  String detail(DiaryEvent e, DateTime now) {
    final d = LeoRepository.decodeDetails(e);
    final parts = <String>[];
    switch (e.type) {
      case EventType.breastfeeding:
        final f = FeedingDetails.fromJson(d);
        // Solo i lati usati per almeno un minuto: "SX 12 min", non
        // "SX 12 min · DX 0 min". Se nessuno arriva al minuto, il maggiore.
        final left = f.secondsFor(Side.left, now);
        final right = f.secondsFor(Side.right, now);
        String side(String name, int s) =>
            '$name ${duration(Duration(seconds: s))}';
        final sides = [
          if (left >= 60) side(l.sideLeftShort, left),
          if (right >= 60) side(l.sideRightShort, right),
        ];
        if (sides.isEmpty) {
          sides.add(
            right > left
                ? side(l.sideRightShort, right)
                : side(l.sideLeftShort, left),
          );
        }
        parts.add(sides.join(' · '));
        if (e.endAt == null) parts.add(l.ongoing);
      case EventType.bottle:
        final b = BottleDetails.fromJson(d);
        parts.add(l.ml(b.ml));
        if (b.milk != null) parts.add(milk(b.milk!));
      case EventType.sleep:
        if (e.endAt == null) {
          parts.add(l.ongoing);
          parts.add(duration(now.difference(e.startAt)));
        } else {
          parts.add(l.sleepFromTo(time(e.startAt), time(e.endAt!)));
          parts.add(duration(e.endAt!.difference(e.startAt)));
        }
      case EventType.diaper:
        final p = DiaperDetails.fromJson(d);
        parts.add(
          p.pee && p.poo ? l.diaperBoth : (p.poo ? l.diaperPoo : l.diaperPee),
        );
      case EventType.other:
        final o = OtherDetails.fromJson(d);
        if (o.celsius != null) parts.add(celsius(o.celsius!));
        if (o.text != null) parts.add(o.text!);
      case EventType.note:
        break;
    }
    // Per le note libere il testo è il contenuto; altrove è un'aggiunta.
    if (e.note != null) {
      parts.add(e.type == EventType.note ? e.note! : l.noteLabel(e.note!));
    }
    return parts.isEmpty ? '' : parts.join(' · ');
  }

  String measurement(Measurement m) => [
    if (m.weightGrams != null) '${_num2.format(m.weightGrams! / 1000)} kg',
    if (m.lengthMm != null) '${_num1.format(m.lengthMm! / 10)} cm',
    if (m.headCircumferenceMm != null)
      '${_num1.format(m.headCircumferenceMm! / 10)} cm (cranio)',
    if (m.note != null) l.noteLabel(m.note!),
  ].join(' · ');
}
