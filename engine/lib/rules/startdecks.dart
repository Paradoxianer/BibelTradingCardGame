import 'dart:convert';

import '../model/model.dart';
import 'kartenset_parser.dart';

/// Ein fertiges Deck zum Sofort-Losspielen (PLAN M4.1). Die Kartenlisten
/// stehen in `data/sets/<set>_startdecks.json` und werden mit
/// `tools/simulator/bin/startdecks.dart` auf ~50 % Siegquote gegen
/// Zufallsdecks abgestimmt.
class Startdeck {
  final String id;
  final String name;
  final String beschreibung;
  final List<Karte> karten;

  const Startdeck({
    required this.id,
    required this.name,
    required this.beschreibung,
    required this.karten,
  });
}

/// Liest die Startdecks und löst die `card_id`s gegen [set] auf. Name und
/// Beschreibung in [sprache], Deutsch als Rückfall.
List<Startdeck> parseStartdecks(
  String jsonText,
  Kartenset set, {
  String sprache = 'de',
}) {
  final json = jsonDecode(jsonText) as Map<String, dynamic>;
  final nachCardId = {for (final k in set.alleKarten) k.cardId: k};
  String text(Map<String, dynamic> m) => (m[sprache] ?? m['de']) as String;
  return [
    for (final d in (json['startdecks'] as List).cast<Map<String, dynamic>>())
      Startdeck(
        id: d['id'] as String,
        name: text(d['name'] as Map<String, dynamic>),
        beschreibung: text(d['beschreibung'] as Map<String, dynamic>),
        karten: [
          for (final id in (d['karten'] as List).cast<String>())
            nachCardId[id] ??
                (throw FormatException('Startdeck ${d['id']}: $id fehlt')),
        ],
      ),
  ];
}
