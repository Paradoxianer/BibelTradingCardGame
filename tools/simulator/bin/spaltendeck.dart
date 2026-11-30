import 'dart:io';

import 'package:btcg_engine/bots/bots.dart';
import 'package:btcg_engine/engine.dart';

/// Misst die Spalten-Strategie (SPIELDESIGN V5): ein Deck nur aus Karten der
/// Stufe [--stufe] (Standard: haeufig), deren Löcher und Werte in den
/// Spalten [--spalten] (Standard: 0,1,2 = V1,V2,S1) liegen — gegen zufällige
/// Decks aus dem ganzen Pool, Greedy gegen Greedy.
///
///   dart run bin/spaltendeck.dart [--spalten 0,1,2] [--stufe haeufig] [--partien 400]
void main(List<String> args) {
  var spalten = {0, 1, 2};
  var stufe = 'haeufig';
  var partien = 400;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--spalten') {
      spalten = args[++i].split(',').map(int.parse).toSet();
    }
    if (args[i] == '--stufe') stufe = args[++i];
    if (args[i] == '--partien') partien = int.parse(args[++i]);
  }
  final set = parseKartenset(File('../../data/sets/base.json').readAsStringSync());
  final alle = set.alleKarten;
  final eStart = alle.firstWhere((k) => k.kategorie == Kategorie.start);
  final evil = alle.where((k) => k.kategorie == Kategorie.evil).take(kEvilAnzahlImDeck);

  int passung(Karte k) {
    var p = 0;
    for (var i = 0; i < 6; i++) {
      final s = k.slots[i];
      final drin = spalten.contains(i);
      switch (s) {
        case Loch():
          p += drin ? 2 : -1;
        case Farbig(:final wert):
          p += drin ? 2 * wert : -wert;
        case Schwarz():
          p -= 2;
      }
    }
    return p;
  }

  final kandidaten = alle
      .where((k) => k.seltenheit == stufe && k.kategorie != Kategorie.evil && k.kategorie != Kategorie.start)
      .toList()
    ..sort((a, b) => passung(b).compareTo(passung(a)));
  final deck = <Karte>[];
  for (final k in kandidaten) {
    for (var n = 0; n < k.anzahlImDeckMax && deck.length < 28; n++) {
      deck.add(k);
    }
  }
  deck.addAll(evil);
  if (pruefeDeck(deck).isNotEmpty) {
    stderr.writeln(pruefeDeck(deck));
    exit(1);
  }

  final engine = GameEngine();
  var siege = 0;
  for (var i = 0; i < partien; i++) {
    final seed = 991 + 17 * i;
    final eigenes = SpielerAufbau(id: 'a', name: 'a', deck: deck, eStart: eStart);
    final gegner = baueZufaelligesDeck(id: 'b', name: 'b', alleKarten: alle, seed: seed + 1);
    final ende = spielePartieBisEnde(
      engine: engine,
      anfangszustand: neuesSpiel(spieler: i.isEven ? [eigenes, gegner] : [gegner, eigenes], seed: seed),
      bots: const {'a': GreedyBot(), 'b': GreedyBot()},
      botRng: SeedableRng.seeded(seed + 2),
    );
    if (ende.gewinnerId == 'a') siege++;
  }
  stdout.writeln(
    'Spalten $spalten, Stufe $stufe: Siegquote ${(100 * siege / partien).toStringAsFixed(1)} % '
    'gegen Zufallsdecks ($partien Partien)',
  );
}
