import '../model/model.dart';
import 'spiel_aufbau.dart';

const int kDeckGroesse = 35;
const int kEvilAnzahlImDeck = 7;

/// Baut zufällig ein regelkonformes 35-Karten-Deck (REGELWERK §2): 7
/// unterschiedliche Evil-Karten + 28 Ressourcenkarten (Wiederholungen bis
/// `anzahlImDeckMax`). Genutzt von Simulator, Bot-Gegner und als
/// Schnellstart-Fallback in der App, wenn (noch) kein eigenes Deck
/// gespeichert ist (Deckbau-Screen, Issue #17).
SpielerAufbau baueZufaelligesDeck({
  required String id,
  required String name,
  required List<Karte> alleKarten,
  required int seed,
}) {
  var rng = SeedableRng.seeded(seed);

  final ressourcen =
      alleKarten
          .where(
            (k) =>
                k.kategorie != Kategorie.evil && k.kategorie != Kategorie.start,
          )
          .toList();
  final eStart = alleKarten.firstWhere((k) => k.kategorie == Kategorie.start);

  final (evilGemischt, rng1) = mische(
    alleKarten.where((k) => k.kategorie == Kategorie.evil).toList(),
    rng,
  );
  rng = rng1;

  final pool = <Karte>[
    for (final karte in ressourcen)
      for (var i = 0; i < karte.anzahlImDeckMax; i++) karte,
  ];
  final (poolGemischt, rng2) = mische(pool, rng);
  rng = rng2;

  final deck = <Karte>[
    ...evilGemischt.take(kEvilAnzahlImDeck),
    ...poolGemischt.take(kDeckGroesse - kEvilAnzahlImDeck),
  ];

  return SpielerAufbau(id: id, name: name, deck: deck, eStart: eStart);
}

/// Ein Verstoß gegen die Deckbau-Regeln (REGELWERK §2). Die App übersetzt
/// ihn anhand des Typs; [toString] liefert den deutschen Satz (Tests, Logs).
sealed class DeckFehler {
  const DeckFehler();
}

class StartkarteImDeck extends DeckFehler {
  const StartkarteImDeck();
  @override
  String toString() =>
      'Die Startkarte gehört nicht ins Deck, sie liegt automatisch aus.';
}

class FalscheEvilAnzahl extends DeckFehler {
  final int ist;
  const FalscheEvilAnzahl(this.ist);
  @override
  String toString() => '$ist von genau $kEvilAnzahlImDeck Evil-Karten.';
}

class EvilDoppelt extends DeckFehler {
  const EvilDoppelt();
  @override
  String toString() => 'Evil-Karten müssen alle unterschiedlich sein.';
}

class KarteZuOft extends DeckFehler {
  final Karte karte;
  final int anzahl;
  const KarteZuOft(this.karte, this.anzahl);
  @override
  String toString() =>
      '"${karte.name}" $anzahl× im Deck, erlaubt sind höchstens '
      '${karte.anzahlImDeckMax}.';
}

class FalscheDeckGroesse extends DeckFehler {
  final int ist;
  const FalscheDeckGroesse(this.ist);
  @override
  String toString() => '$ist von genau $kDeckGroesse Karten.';
}

/// Prüft ein selbst zusammengestelltes Deck gegen REGELWERK §2. Leere Liste
/// heißt gültig.
List<DeckFehler> pruefeDeckDetail(List<Karte> deck) {
  final fehler = <DeckFehler>[];

  if (deck.any((k) => k.kategorie == Kategorie.start)) {
    fehler.add(const StartkarteImDeck());
  }

  final evil = deck.where((k) => k.kategorie == Kategorie.evil).toList();
  if (evil.length != kEvilAnzahlImDeck) {
    fehler.add(FalscheEvilAnzahl(evil.length));
  }
  if (evil.map((k) => k.id).toSet().length != evil.length) {
    fehler.add(const EvilDoppelt());
  }

  final anzahlJeId = <String, int>{};
  for (final karte in deck) {
    anzahlJeId[karte.id] = (anzahlJeId[karte.id] ?? 0) + 1;
  }
  final karteNachId = {for (final k in deck) k.id: k};
  for (final eintrag in anzahlJeId.entries) {
    final karte = karteNachId[eintrag.key]!;
    if (eintrag.value > karte.anzahlImDeckMax) {
      fehler.add(KarteZuOft(karte, eintrag.value));
    }
  }

  if (deck.length != kDeckGroesse) {
    fehler.add(FalscheDeckGroesse(deck.length));
  }

  return fehler;
}

/// Wie [pruefeDeckDetail], als deutsche Sätze.
List<String> pruefeDeck(List<Karte> deck) =>
    pruefeDeckDetail(deck).map((f) => f.toString()).toList();
