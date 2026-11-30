import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';
import 'package:leo/data/leo_repository.dart';
import 'package:leo/domain/event_details.dart';

void main() {
  final t0 = DateTime(2026, 11, 30, 10, 0, 0);
  DateTime at(int min, [int sec = 0]) =>
      t0.add(Duration(minutes: min, seconds: sec));

  group('timer allattamento', () {
    test('lato sinistro poi destro: i tempi si sommano per lato', () {
      var f = const FeedingDetails().start(Side.left, at(0));
      expect(f.secondsFor(Side.left, at(7)), 7 * 60);

      f = f.start(Side.right, at(7));
      expect(f.leftSeconds, 7 * 60);
      expect(f.secondsFor(Side.right, at(12)), 5 * 60);
      expect(f.total(at(12)), const Duration(minutes: 12));
      expect(f.lastSide, Side.right);
    });

    test('la pausa ferma il conteggio, riprendi riparte dall’ultimo lato', () {
      var f = const FeedingDetails().start(Side.left, at(0)).pause(at(5));
      expect(f.isRunning, isFalse);
      expect(f.total(at(30)), const Duration(minutes: 5));

      f = f.resume(at(30));
      expect(f.runningSide, Side.left);
      expect(f.total(at(32)), const Duration(minutes: 7));
    });

    test('sopravvive al salvataggio JSON (timer attivo)', () {
      final f = const FeedingDetails(leftSeconds: 60).start(Side.right, at(1));
      final back = FeedingDetails.fromJson(f.toJson());
      expect(back.leftSeconds, 60);
      expect(back.runningSide, Side.right);
      expect(back.runningSince!.isAtSameMomentAs(at(1)), isTrue);
      expect(back.secondsFor(Side.right, at(3)), 120);
    });

    test('inserimento manuale: ultimo lato dedotto', () {
      expect(
        FeedingDetails.manual(leftMinutes: 0, rightMinutes: 10).lastSide,
        Side.right,
      );
      expect(
        FeedingDetails.manual(leftMinutes: 8, rightMinutes: 0).lastSide,
        Side.left,
      );
      expect(
        FeedingDetails.manual(
          leftMinutes: 8,
          rightMinutes: 4,
          lastSide: Side.right,
        ).total(t0),
        const Duration(minutes: 12),
      );
    });
  });

  test('biberon, pannolino e altro: andata e ritorno JSON', () {
    final b = BottleDetails.fromJson(
      const BottleDetails(ml: 120, milk: MilkType.formula).toJson(),
    );
    expect((b.ml, b.milk), (120, MilkType.formula));

    final d = DiaperDetails.fromJson(
      const DiaperDetails(pee: true, poo: false).toJson(),
    );
    expect((d.pee, d.poo), (true, false));

    final o = OtherDetails.fromJson(
      const OtherDetails(kind: OtherKind.temperature, celsius: 37.8).toJson(),
    );
    expect((o.kind, o.celsius), (OtherKind.temperature, 37.8));
  });

  group('riepilogo del giorno', () {
    var n = 0;
    DiaryEvent ev(
      EventType type,
      DateTime start, {
      DateTime? end,
      Map<String, Object?>? details,
    }) => DiaryEvent(
      id: '${n++}',
      childId: 'c',
      type: type,
      startAt: start,
      endAt: end,
      details: details == null ? null : jsonEncode(details),
      source: EntrySource.manual,
      createdAt: start,
      updatedAt: start,
    );

    test('conta poppate, biberon, pannolini e somma il sonno del giorno', () {
      final day = DateTime(2026, 11, 30);
      final events = [
        ev(
          EventType.breastfeeding,
          DateTime(2026, 11, 30, 8),
          end: DateTime(2026, 11, 30, 8, 15),
          details: FeedingDetails.manual(
            leftMinutes: 10,
            rightMinutes: 5,
          ).toJson(),
        ),
        ev(
          EventType.bottle,
          DateTime(2026, 11, 30, 12),
          details: const BottleDetails(ml: 90).toJson(),
        ),
        ev(
          EventType.bottle,
          DateTime(2026, 11, 30, 16),
          details: const BottleDetails(ml: 120).toJson(),
        ),
        ev(EventType.diaper, DateTime(2026, 11, 30, 9)),
        // Sonno notturno iniziato ieri alle 22: conta solo dalla mezzanotte.
        ev(
          EventType.sleep,
          DateTime(2026, 11, 29, 22),
          end: DateTime(2026, 11, 30, 5),
        ),
        // Sonno in corso dalle 20: conta fino ad "adesso" (21).
        ev(EventType.sleep, DateTime(2026, 11, 30, 20)),
      ];
      final s = DaySummary.of(
        events,
        day,
        DateTime(2026, 11, 30, 21),
        LeoRepository.decodeDetails,
      );
      expect(s.feeds, 1);
      expect(s.feedingTime, const Duration(minutes: 15));
      expect(s.bottles, 2);
      expect(s.bottleMl, 210);
      expect(s.diapers, 1);
      expect(s.sleep, const Duration(hours: 6));
    });
  });
}
