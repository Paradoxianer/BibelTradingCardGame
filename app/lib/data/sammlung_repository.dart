import 'dart:math';

import 'package:btcg_engine/engine.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'deck_repository.dart';

/// Lokaler Kartenbesitz (docs/SAMMLUNG.md): Sammlung, Siege gegen den
/// Computer und ungeöffnete Packs. Die Regeln (Startbesitz, Pack-Inhalt,
/// Belohnung) liegen in der Engine (`sammlung.dart`) — hier nur Speichern.
/// Im späteren Multiplayer ersetzt ein Server genau diese Klasse.
class SammlungRepository {
  static const String _schluesselSammlung = 'Sammlung';
  static const String _schluesselSiege = 'SammlungSiege';
  static const String _schluesselPacks = 'SammlungPacks';
  static const String _schluesselZufall = 'SammlungZufall';
  static const String _schluesselLaufend = 'SammlungLaufendePartie';

  static Sammlung? laden() {
    final roh = HydratedBloc.storage.read(_schluesselSammlung) as Map<dynamic, dynamic>?;
    return roh?.map((k, v) => MapEntry(k as String, v as int));
  }

  static int siege() => (HydratedBloc.storage.read(_schluesselSiege) as int?) ?? 0;

  static List<PackArt> packs() => [
    for (final n in (HydratedBloc.storage.read(_schluesselPacks) as List<dynamic>?) ?? const [])
      PackArt.values.byName(n as String),
  ];

  /// Legt beim ersten Start eine zufällige Startsammlung an und baut daraus
  /// ein Deck namens [deckName]. Karten aus schon vorhandenen eigenen Decks
  /// werden einmalig in den Besitz übernommen, damit keine Decks verloren
  /// gehen.
  static Future<Sammlung> sicherstellen(List<Karte> alle, {required String deckName}) async {
    final vorhanden = laden();
    if (vorhanden != null) return vorhanden;
    final seed = Random().nextInt(1 << 31);
    var sammlung = startSammlung(alle, SeedableRng.seeded(seed));
    final nachId = {for (final k in alle) k.id: k};
    for (final d in DeckRepository.alle()) {
      final karten = [for (final id in d.kartenIds) if (nachId[id] != null) nachId[id]!];
      for (final f in fehlendeKarten(karten, sammlung)) {
        sammlung = {...sammlung, f.karte.id: f.imDeck};
      }
    }
    await _speichern(sammlung);
    await HydratedBloc.storage.write(_schluesselZufall, seed + 1);
    final deck = deckAusSammlung(sammlung, alle);
    if (deck != null) {
      final id = await DeckRepository.anlegen(deckName);
      await DeckRepository.speichereKarten(id, deck);
    }
    return sammlung;
  }

  /// Merkt, ob die gerade begonnene Partie für die Sammlung zählt (gegen
  /// den Computer mit eigenem Deck).
  static Future<void> partieBeginnt({required bool zaehlt}) =>
      HydratedBloc.storage.write(_schluesselLaufend, zaehlt);

  static bool laufendePartieZaehlt() =>
      HydratedBloc.storage.read(_schluesselLaufend) == true;

  /// Verbucht das Ende einer Partie: hat der Mensch gewonnen und zählte die
  /// Partie, gibt es Packs (Engine: [packsFuerSieg]). Liefert die neuen
  /// Packs; jede Partie wird nur einmal verbucht.
  static Future<List<PackArt>> partieEndet({required bool menschGewinnt}) async {
    final zaehlt = laufendePartieZaehlt();
    await HydratedBloc.storage.write(_schluesselLaufend, false);
    if (!zaehlt || !menschGewinnt) return const [];
    final nummer = siege() + 1;
    await HydratedBloc.storage.write(_schluesselSiege, nummer);
    final neu = packsFuerSieg(nummer);
    await HydratedBloc.storage.write(_schluesselPacks, [...packs(), ...neu].map((p) => p.name).toList());
    return neu;
  }

  /// Öffnet das erste ungeöffnete Pack und legt die Karten in die Sammlung.
  static Future<List<Karte>?> packOeffnen(List<Karte> alle) async {
    final offen = packs();
    if (offen.isEmpty) return null;
    final seed = (HydratedBloc.storage.read(_schluesselZufall) as int?) ?? Random().nextInt(1 << 31);
    final (karten, _) = oeffnePack(offen.first, alle, SeedableRng.seeded(seed));
    await HydratedBloc.storage.write(_schluesselZufall, seed + 1);
    await HydratedBloc.storage.write(_schluesselPacks, offen.skip(1).map((p) => p.name).toList());
    await _speichern(mitKarten(laden() ?? const {}, karten));
    return karten;
  }

  static Future<void> _speichern(Sammlung s) => HydratedBloc.storage.write(_schluesselSammlung, s);
}
