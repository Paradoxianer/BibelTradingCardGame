# Sammlung und Booster-Packs

> Stand 2026-11-30 (SPIELDESIGN V6). Source of Truth für Kartenbesitz.
> Regeln: `engine/lib/rules/sammlung.dart` (reine Funktionen, seedbarer
> Zufall). Speicher lokal: `app/lib/data/sammlung_repository.dart` — im
> Multiplayer ersetzt ein Server genau diese Klasse und führt dieselbe
> Engine-Logik aus; die App zeigt nur das Ergebnis.

## 1. Start

Beim ersten Start bekommt jeder einen **zufälligen, einfachen Kartensatz**:

- 7 verschiedene Evil-Karten
- 36 häufige Ressourcenkarten (Duplikate möglich, je Karte höchstens ihr
  Deck-Limit)

Daraus baut die App sofort ein spielbares Deck („Meine Karten“). Es
ersetzt alle früheren eigenen Decks (keine Rückwärtskompatibilität nötig —
bisher gab es nur Testpartien).

## 2. Besitz

- Man besitzt Karten mit Anzahl. **Doppelte Karten bleiben** (wie bei
  echten Karten); Tauschen ist für später vorgesehen.
- Alle eigenen Decks greifen auf denselben Besitz zu. Ein Deck darf eine
  Karte höchstens so oft enthalten, wie man sie besitzt — und höchstens ihr
  Deck-Limit (einzigartig: 1).
- Startdecks und das Zufallsdeck bleiben fürs **freie Spiel** verfügbar —
  das zählt nicht für die Sammlung.

## 3. Belohnung

Nur **Siege gegen den Computer mit einem eigenen Deck** zählen:

| Sieg | Packs |
|---|---|
| jeder | 1 Pack |
| jeder 10. | zusätzlich 1 seltenes Pack |
| jeder 100. | zusätzlich 1 episches Pack |

Hotseat-Siege zählen nicht (sonst könnte man gegen sich selbst sammeln).

**Fairer Gegner:** In zählenden Partien bekommt der Computer ein Deck mit
derselben Seltenheits-Mischung wie das eigene Deck (sonst gewinnt ein
Anfänger mit häufigen Karten fast nie — gemessen 25 % gegen Zufallsdecks,
SPIELDESIGN V5). Gemessen mit `tools/simulator/bin/sammlung.dart`
(Greedy-Spieler mit Startdeck, 400 Partien): gegen Leicht 98 %, Mittel
83 %, Schwer 34 %.

## 4. Packs (5 Karten)

Seltenheit je Platz in Prozent (häufig / selten / episch / einzigartig):

| Platz | Pack | Seltenes Pack | Episches Pack |
|---|---|---|---|
| 1 | 100/0/0/0 | 100/0/0/0 | 100/0/0/0 |
| 2 | 100/0/0/0 | 100/0/0/0 | 0/100/0/0 |
| 3 | 100/0/0/0 | 0/100/0/0 | 0/100/0/0 |
| 4 | 0/100/0/0 | 0/100/0/0 | 0/0/100/0 |
| 5 | 60/28/10/2 | 0/60/32/8 | 0/0/70/30 |

Auf häufigen Plätzen ist mit 15 % eine Evil-Karte dabei — so wächst mit der
Zeit auch die Auswahl an Evil-Karten.

## 5. Offen für später

- Tauschen doppelter Karten (je nach Seltenheit)
- Multiplayer: Besitz und Packs auf dem Server (gleiche Engine-Funktionen)
