import 'dart:convert';
import 'dart:io';

import 'package:btcg_engine/bots/bots.dart';
import 'package:btcg_engine/engine.dart';

/// Stellt die Startdecks (PLAN M4.1) zusammen: je Thema mehrere Kandidaten
/// aus festen Kategorie-Anteilen, jeder spielt Greedy gegen Greedy auf
/// beiden Plätzen gegen zufällige Decks. Genommen wird der Kandidat, dessen
/// Siegquote am nächsten an 50 % liegt — Startdecks sollen sofort spielbar
/// sein, aber nicht stärker als ein selbst gebautes Deck (kein Pay-to-win).
///
///   dart run bin/startdecks.dart [--kandidaten 12] [--partien 200]
///
/// Schreibt `data/sets/base_startdecks.json`.
const _themen = [
  (
    id: 'gebet',
    de: 'Gebet',
    en: 'Prayer',
    deText: 'Reden mit Gott — viele Gebetskarten, dazu Grundwahrheiten.',
    enText: 'Talking with God — many prayer cards, plus core truths.',
    anteile: {Kategorie.gebet: 20, Kategorie.lehre: 8},
  ),
  (
    id: 'glauben_tun',
    de: 'Glauben & Tun',
    en: 'Faith & Deeds',
    deText: 'Gott vertrauen und danach handeln.',
    enText: 'Trusting God and acting on it.',
    anteile: {Kategorie.glauben: 12, Kategorie.tun: 12, Kategorie.lehre: 4},
  ),
  (
    id: 'gemeinde',
    de: 'Gemeinde',
    en: 'Church',
    deText: 'Gemeinsam Gott ehren — Gottesdienst, Gebet und Lehre.',
    enText: 'Honouring God together — worship, prayer and teaching.',
    anteile: {
      Kategorie.gottesdienst: 14,
      Kategorie.gebet: 8,
      Kategorie.lehre: 6,
    },
  ),
];

void main(List<String> args) {
  var kandidaten = 12;
  var partien = 200;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--kandidaten') kandidaten = int.parse(args[++i]);
    if (args[i] == '--partien') partien = int.parse(args[++i]);
  }
  final set = parseKartenset(
    File('../../data/sets/base.json').readAsStringSync(),
  );
  final alle = set.alleKarten;
  final eStart = alle.firstWhere((k) => k.kategorie == Kategorie.start);
  final evil = alle.where((k) => k.kategorie == Kategorie.evil).toList();

  final ausgabe = <Map<String, dynamic>>[];
  for (final thema in _themen) {
    List<Karte>? bestes;
    var besteAbweichung = 1.0;
    var besteQuote = 0.0;
    for (var k = 0; k < kandidaten; k++) {
      var rng = SeedableRng.seeded(1000 * (k + 1) + thema.id.length);
      final deck = <Karte>[];
      for (final e in thema.anteile.entries) {
        final pool = alle.where((c) => c.kategorie == e.key).toList();
        final (gemischt, r) = mische(pool, rng);
        rng = r;
        deck.addAll(gemischt.take(e.value));
      }
      final (evilGemischt, r2) = mische(evil, rng);
      rng = r2;
      deck.addAll(evilGemischt.take(kEvilAnzahlImDeck));
      assert(pruefeDeck(deck).isEmpty, pruefeDeck(deck).join(', '));

      final quote = _siegquote(deck, eStart, alle, partien, k);
      final abweichung = (quote - 0.5).abs();
      stdout.writeln(
        '${thema.id} Kandidat $k: ${(quote * 100).toStringAsFixed(1)} %',
      );
      if (abweichung < besteAbweichung) {
        besteAbweichung = abweichung;
        besteQuote = quote;
        bestes = deck;
      }
    }
    stdout.writeln(
      '→ ${thema.id}: ${(besteQuote * 100).toStringAsFixed(1)} % gewählt',
    );
    ausgabe.add({
      'id': thema.id,
      'name': {'de': thema.de, 'en': thema.en},
      'beschreibung': {'de': thema.deText, 'en': thema.enText},
      'siegquote': double.parse(besteQuote.toStringAsFixed(3)),
      'karten': [for (final k in bestes!) k.cardId],
    });
  }
  File('../../data/sets/base_startdecks.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert({'set': set.set, 'startdecks': ausgabe})}\n',
  );
}

/// Anteil gewonnener Partien des [deck] gegen zufällige Decks, je zur
/// Hälfte als Start- und als Zweitspieler.
double _siegquote(
  List<Karte> deck,
  Karte eStart,
  List<Karte> alle,
  int partien,
  int kandidat,
) {
  final engine = GameEngine();
  var siege = 0;
  for (var i = 0; i < partien; i++) {
    final seed = 77 + 13 * i + 100000 * kandidat;
    final eigenes = SpielerAufbau(
      id: 'a',
      name: 'a',
      deck: deck,
      eStart: eStart,
    );
    final gegner = baueZufaelligesDeck(
      id: 'b',
      name: 'b',
      alleKarten: alle,
      seed: seed + 1,
    );
    final aufbau = i.isEven ? [eigenes, gegner] : [gegner, eigenes];
    final ende = spielePartieBisEnde(
      engine: engine,
      anfangszustand: neuesSpiel(spieler: aufbau, seed: seed),
      bots: const {'a': GreedyBot(), 'b': GreedyBot()},
      botRng: SeedableRng.seeded(seed + 2),
    );
    if (ende.gewinnerId == 'a') siege++;
  }
  return siege / partien;
}
