import '../model/model.dart';
import 'deckbau.dart';

/// Kartenbesitz und Booster (docs/SAMMLUNG.md). Reine Funktionen mit
/// seedbarem Zufall: lokal würfelt das Gerät, später im Multiplayer der
/// Server — mit derselben Logik, die App zeigt nur das Ergebnis.

/// Wie viele Exemplare je Kartentyp-ID (`BASE-RG0101`) man besitzt.
typedef Sammlung = Map<String, int>;

/// Seltenheitsstufen, schwächste zuerst (KARTEN_SPEZIFIKATION §7).
const List<String> kSeltenheiten = [
  'haeufig',
  'selten',
  'episch',
  'einzigartig',
];

enum PackArt { normal, selten, episch }

/// Karten je Pack.
const int kPackGroesse = 5;

/// Zufälliger, einfacher Startbesitz: 7 verschiedene Evil-Karten und
/// [ressourcen] häufige Ressourcenkarten (Duplikate möglich, je Karte höchstens
/// ihr Deck-Limit) — genug für ein gültiges Deck.
Sammlung startSammlung(
  List<Karte> alle,
  SeedableRng rng, {
  int ressourcen = 36,
}) {
  final sammlung = <String, int>{};
  final evil = alle.where((k) => k.kategorie == Kategorie.evil).toList();
  final (evilGemischt, r1) = mische(evil, rng);
  for (final k in evilGemischt.take(kEvilAnzahlImDeck)) {
    sammlung[k.id] = 1;
  }
  final haeufig =
      alle.where((k) => _istRessource(k) && k.seltenheit == 'haeufig').toList();
  var r = r1;
  var gezogen = 0;
  while (gezogen < ressourcen) {
    final (i, rn) = r.naechsteZahl(haeufig.length);
    r = rn;
    final k = haeufig[i];
    if ((sammlung[k.id] ?? 0) >= k.anzahlImDeckMax) continue;
    sammlung[k.id] = (sammlung[k.id] ?? 0) + 1;
    gezogen++;
  }
  return sammlung;
}

/// Packs, die der [siegNummer]-te Sieg (1-basiert) bringt: immer ein
/// normales, jeder 10. zusätzlich ein seltenes, jeder 100. ein episches.
List<PackArt> packsFuerSieg(int siegNummer) => [
  PackArt.normal,
  if (siegNummer % 10 == 0) PackArt.selten,
  if (siegNummer % 100 == 0) PackArt.episch,
];

/// Gewichte für die Seltenheit je Platz im Pack: `[häufig, selten, episch,
/// einzigartig]` in Prozent.
const Map<PackArt, List<List<int>>> kPackPlaetze = {
  PackArt.normal: [
    [100, 0, 0, 0],
    [100, 0, 0, 0],
    [100, 0, 0, 0],
    [0, 100, 0, 0],
    [60, 28, 10, 2],
  ],
  PackArt.selten: [
    [100, 0, 0, 0],
    [100, 0, 0, 0],
    [0, 100, 0, 0],
    [0, 100, 0, 0],
    [0, 60, 32, 8],
  ],
  PackArt.episch: [
    [100, 0, 0, 0],
    [0, 100, 0, 0],
    [0, 100, 0, 0],
    [0, 0, 100, 0],
    [0, 0, 70, 30],
  ],
};

/// Anteil Evil-Karten auf häufigen Plätzen (Prozent) — damit man mit der
/// Zeit mehr verschiedene Evil-Karten zur Auswahl hat.
const int kEvilAnteilHaeufig = 15;

/// Öffnet ein Pack: [kPackGroesse] Karten nach [kPackPlaetze].
(List<Karte>, SeedableRng) oeffnePack(
  PackArt art,
  List<Karte> alle,
  SeedableRng rng,
) {
  final nachStufe = {
    for (final s in kSeltenheiten)
      s: alle.where((k) => _istRessource(k) && k.seltenheit == s).toList(),
  };
  final evil = alle.where((k) => k.kategorie == Kategorie.evil).toList();
  var r = rng;
  final karten = <Karte>[];
  for (final gewichte in kPackPlaetze[art]!) {
    final (wurf, r1) = r.naechsteZahl(100);
    r = r1;
    var summe = 0;
    var stufe = kSeltenheiten.first;
    for (var i = 0; i < gewichte.length; i++) {
      summe += gewichte[i];
      if (wurf < summe) {
        stufe = kSeltenheiten[i];
        break;
      }
    }
    var pool = nachStufe[stufe]!;
    if (stufe == 'haeufig') {
      final (evilWurf, r2) = r.naechsteZahl(100);
      r = r2;
      if (evilWurf < kEvilAnteilHaeufig && evil.isNotEmpty) pool = evil;
    }
    final (i, r3) = r.naechsteZahl(pool.length);
    r = r3;
    karten.add(pool[i]);
  }
  return (karten, r);
}

/// Fügt Karten hinzu — doppelte bleiben erhalten (wie bei echten Karten).
Sammlung mitKarten(Sammlung sammlung, Iterable<Karte> karten) {
  final neu = Map<String, int>.of(sammlung);
  for (final k in karten) {
    neu[k.id] = (neu[k.id] ?? 0) + 1;
  }
  return neu;
}

/// Verstößt [deck] gegen den Besitz? Liefert die Karten, von denen das Deck
/// mehr enthält, als man besitzt.
List<({Karte karte, int imDeck, int besessen})> fehlendeKarten(
  List<Karte> deck,
  Sammlung sammlung,
) {
  final anzahl = <String, int>{};
  final nachId = <String, Karte>{};
  for (final k in deck) {
    anzahl[k.id] = (anzahl[k.id] ?? 0) + 1;
    nachId[k.id] = k;
  }
  return [
    for (final e in anzahl.entries)
      if (e.value > (sammlung[e.key] ?? 0))
        (
          karte: nachId[e.key]!,
          imDeck: e.value,
          besessen: sammlung[e.key] ?? 0,
        ),
  ];
}

/// Baut aus dem Besitz ein gültiges Deck: die 7 Evil-Karten mit der höchsten
/// Seltenheit, dann die stärksten Ressourcen (Seltenheit, dann Wertsumme).
/// `null`, wenn der Besitz nicht reicht.
List<Karte>? deckAusSammlung(Sammlung sammlung, List<Karte> alle) {
  final besessen = [
    for (final k in alle)
      for (var n = 0; n < (sammlung[k.id] ?? 0) && n < k.anzahlImDeckMax; n++)
        k,
  ];
  int rang(Karte k) =>
      kSeltenheiten.indexOf(k.seltenheit) * 100 + _wertsumme(k);
  final evil =
      {
          for (final k in besessen.where((k) => k.kategorie == Kategorie.evil))
            k.id: k,
        }.values.toList()
        ..sort((a, b) => rang(b).compareTo(rang(a)));
  final res =
      besessen.where(_istRessource).toList()
        ..sort((a, b) => rang(b).compareTo(rang(a)));
  if (evil.length < kEvilAnzahlImDeck ||
      res.length < kDeckGroesse - kEvilAnzahlImDeck) {
    return null;
  }
  final deck = [
    ...res.take(kDeckGroesse - kEvilAnzahlImDeck),
    ...evil.take(kEvilAnzahlImDeck),
  ];
  return pruefeDeck(deck).isEmpty ? deck : null;
}

/// Gegnerdeck für Partien mit eigener Sammlung: dieselbe Mischung aus
/// Seltenheiten wie [spielerDeck], sonst zufällig — damit ein Anfänger mit
/// häufigen Karten nicht gegen ein Deck voller epischer Karten antritt.
List<Karte> passendesGegnerDeck(
  List<Karte> spielerDeck,
  List<Karte> alle,
  SeedableRng rng,
) {
  var r = rng;
  final deck = <Karte>[];
  final anzahl = <String, int>{};
  bool passt(Karte k) => (anzahl[k.id] ?? 0) < k.anzahlImDeckMax;
  for (final vorbild in spielerDeck) {
    final evilGesucht = vorbild.kategorie == Kategorie.evil;
    var pool =
        alle
            .where(
              (k) =>
                  (evilGesucht
                      ? k.kategorie == Kategorie.evil
                      : _istRessource(k)) &&
                  (evilGesucht || k.seltenheit == vorbild.seltenheit) &&
                  passt(k),
            )
            .toList();
    if (pool.isEmpty) {
      pool =
          alle
              .where(
                (k) =>
                    (evilGesucht
                        ? k.kategorie == Kategorie.evil
                        : _istRessource(k)) &&
                    passt(k),
              )
              .toList();
    }
    final (i, rn) = r.naechsteZahl(pool.length);
    r = rn;
    deck.add(pool[i]);
    anzahl[pool[i].id] = (anzahl[pool[i].id] ?? 0) + 1;
  }
  return deck;
}

bool _istRessource(Karte k) =>
    k.kategorie != Kategorie.evil && k.kategorie != Kategorie.start;

int _wertsumme(Karte k) =>
    k.slots.fold(0, (s, x) => s + (x is Farbig ? x.wert : 0));
