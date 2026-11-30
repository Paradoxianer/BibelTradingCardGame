import 'package:btcg_engine/bots/bots.dart';
import 'package:btcg_engine/engine.dart';
import 'package:test/test.dart';

import '../test_helpers.dart';

/// Neue Fähigkeiten aus SPIELDESIGN V1 (EFFEKTE.md 2.9–2.12).
void main() {
  final engine = GameEngine();
  const leer = ['0', '0', '0', '0', '0', '0'];
  final evil = testKarte('e', [
    '-1',
    '-1',
    '-1',
    '-1',
    '-1',
    '-1',
  ], kategorie: Kategorie.evil);
  final start = testKarte('s', [
    '-1',
    '-1',
    '-1',
    '-1',
    '-1',
    '-1',
  ], kategorie: Kategorie.start);

  test('Vergebung entfernt Evil aus dem Stapel, auf den sie gelegt wird', () {
    final karte = testKarte('v', [
      'x',
      'x',
      'x',
      'x',
      'x',
      'x',
    ], effekt: const Vergebung());
    final basis = testKarte('b', ['1', '1', '1', '1', '1', '1']);
    final s1 = testSpieler(
      'p1',
      hand: [karte],
      spielfelder: [
        testFeld([evil, basis]),
        testFeld([evil]),
        const Spielfeld(),
      ],
    );
    final (neu, events) = engine.apply(
      testState([s1, testSpieler('p2')]).copyWith(rundeNummer: 2),
      const KarteBauen(feldIndex: 0, karteId: 'v'),
    );
    final felder = neu.spielerMitId('p1').spielfelder;
    expect(felder[0].stapel.map((l) => l.karte.id), ['v', 'b']);
    expect(felder[1].stapel.map((l) => l.karte.id), [
      'e',
    ], reason: 'nur das eigene Feld');
    expect(events.whereType<EffektAusgeloest>(), hasLength(1));
  });

  test('Segen gibt jede Wertung Bonus, solange die Karte oben liegt', () {
    final segen = testKarte('g', leer, effekt: const Segen(2));
    final state = testState([
      testSpieler(
        'p1',
        spielfelder: [
          testFeld([segen]),
          const Spielfeld(),
          const Spielfeld(),
        ],
      ),
      testSpieler('p2'),
    ]);
    expect(berechneWertung(state, 'p1').punkte, 2);
  });

  test('Aufholen zählt nur, wenn man zurückliegt', () {
    final karte = testKarte('a', leer, effekt: const Aufholen(3));
    Wertung bei(int ich, int gegner) => berechneWertung(
      testState([
        testSpieler(
          'p1',
          heiligkeit: ich,
          spielfelder: [
            testFeld([karte]),
            const Spielfeld(),
            const Spielfeld(),
          ],
        ),
        testSpieler('p2', heiligkeit: gegner),
      ]),
      'p1',
    );
    expect(bei(20, 40).punkte, 3);
    expect(bei(40, 20).punkte, 0);
  });

  test('Befreiung: die Startkarte zählt +1 statt −1', () {
    final befreiung = testKarte('j', leer, effekt: const Befreiung());
    Wertung mit(bool befreit) => berechneWertung(
      testState([
        testSpieler(
          'p1',
          spielfelder: [
            testFeld([start]),
            if (befreit) testFeld([befreiung]) else const Spielfeld(),
            const Spielfeld(),
          ],
        ),
        testSpieler('p2'),
      ]),
      'p1',
    );
    expect(mit(false).punkte, -6);
    expect(mit(true).punkte, 8);
  });

  test('Greedy-Bot wehrt mit Sofort-Schutz ab', () {
    final schild = testKarte(
      'sch',
      leer,
      sofort: true,
      effekt: const Schutz(reichweite: SchutzReichweite.feld),
    );
    final angreifer = testSpieler('p1', hand: [evil]);
    final opfer = testSpieler('p2', hand: [schild]);
    var state = testState([
      angreifer,
      opfer,
    ]).copyWith(rundeNummer: 2, phase: ZugPhase.evilSpielen);
    (state, _) = engine.apply(
      state,
      const EvilSpielen(zielSpielerId: 'p2', zielFeldIndex: 1, karteId: 'e'),
    );
    expect(state.phase, ZugPhase.reaktion);
    final (cmd, _) = const GreedyBot().waehleCommand(
      state,
      'p2',
      SeedableRng.seeded(1),
    );
    expect(cmd, isA<SofortReagieren>());
  });
}
