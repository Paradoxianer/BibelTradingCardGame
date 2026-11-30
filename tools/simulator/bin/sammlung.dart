import 'dart:io';

import 'package:btcg_engine/bots/bots.dart';
import 'package:btcg_engine/engine.dart';

/// Wie fair ist der Sammel-Modus für Anfänger? Spieler (Greedy) mit einem
/// Deck aus seiner zufälligen Startsammlung gegen einen Computer mit
/// passendem Gegnerdeck, je Schwierigkeit (docs/SAMMLUNG.md).
void main() {
  final alle = parseKartenset(File('../../data/sets/base.json').readAsStringSync()).alleKarten;
  final eStart = alle.firstWhere((k) => k.kategorie == Kategorie.start);
  final engine = GameEngine();
  for (final (name, bot) in [
    ('leicht', const ZufallsBot() as Bot),
    ('mittel', const DefensivBot()),
    ('schwer', const GreedyBot()),
  ]) {
    var siege = 0;
    const partien = 400;
    for (var i = 0; i < partien; i++) {
      final seed = 5000 + 31 * i;
      final deck = deckAusSammlung(startSammlung(alle, SeedableRng.seeded(seed)), alle)!;
      final gegner = passendesGegnerDeck(deck, alle, SeedableRng.seeded(seed + 1));
      final a = SpielerAufbau(id: 'a', name: 'a', deck: deck, eStart: eStart);
      final b = SpielerAufbau(id: 'b', name: 'b', deck: gegner, eStart: eStart);
      final ende = spielePartieBisEnde(
        engine: engine,
        anfangszustand: neuesSpiel(spieler: [a, b], seed: seed + 2),
        bots: {'a': const GreedyBot(), 'b': bot},
        botRng: SeedableRng.seeded(seed + 3),
      );
      if (ende.gewinnerId == 'a') siege++;
    }
    stdout.writeln('Anfänger (Greedy) gegen $name: ${(100 * siege / partien).toStringAsFixed(1)} %');
  }
}
