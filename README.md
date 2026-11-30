# BibelTradingCardGame

Ein Kartenspiel, bei dem man biblische Kernwahrheiten kennenlernt — für
Familien, Jugendgruppen und alle ab etwa 8 Jahren. Deutsch und Englisch.

**Spielen im Browser:** <https://paradoxianer.github.io/BibelTradingCardGame/>

## Für Spielerinnen und Spieler

**Ziel:** Bring deine Heiligkeit von 30 auf 100. Wer es zuerst schafft,
gewinnt.

**So geht ein Zug:**

1. Leg eine Karte aus deiner Hand auf eines deiner drei Felder.
2. Wenn du willst (ab Runde 2): Leg eine Evil-Karte auf ein Feld deines
   Gegners.
3. Beende den Zug — deine Felder werden gewertet, du ziehst auf 5 Karten
   nach.

**Das Besondere — die Löcher:** Jede Karte hat sechs Symbole. Bunte Werte
zählen nur, wenn man sie durch ein Loch einer Karte darüber sieht; schwarze
Werte (das Böse) zählen immer, solange sie sichtbar sind. Böses wird nicht
weggeworfen, sondern mit Gutem überbaut — „Überwinde das Böse mit Gutem“
(Römer 12,21).

**Zum Einstieg:** „Erste Partie mit Tipps“ auf dem Startbildschirm. Die
Tipps erscheinen genau dann, wenn eine Regel zum ersten Mal wichtig wird.
Im Spiel öffnet „?“ die Regeln auf einen Blick. Zum Sofort-Losspielen gibt
es drei Startdecks; eigene Decks baust du unter „Eigenes Deck bearbeiten“.

**Spielarten:** gegen den Computer (leicht, mittel, schwer) oder zu zweit an
einem Gerät.

**Bibeltexte:** Menge-Bibel 1939 (Deutsch) und World English Bible
(Englisch), beide gemeinfrei. Jede Karte trägt außerdem einen kurzen
Lernsatz in eigenen Worten.

### Datenschutz

- Kein Konto, keine Anmeldung, keine Werbung, keine Statistik- oder
  Tracking-Dienste.
- Spielstand, Decks, Sprache und gesehene Tipps werden **nur auf deinem
  Gerät** gespeichert (im Browser bzw. in der App). Nichts davon wird
  übertragen. Löschen: Browserdaten der Seite löschen bzw. App-Daten löschen.
- Die Webversion wird von GitHub Pages ausgeliefert; dabei verarbeitet
  GitHub technisch notwendige Verbindungsdaten (z. B. IP-Adresse).
- Für Schriftzeichen, die die App nicht selbst mitbringt, lädt die
  Webversion Schriftdateien von Google (`fonts.gstatic.com`); dabei wird
  die IP-Adresse an Google übertragen.

## Für Entwickler

### Dokumentation

Source of Truth für Regeln, Kartenformat, Architektur und Fahrplan liegt in
[`docs/`](docs/):

- [`docs/REGELWERK.md`](docs/REGELWERK.md) — Spielregeln
- [`docs/KARTEN_SPEZIFIKATION.md`](docs/KARTEN_SPEZIFIKATION.md) — Kartengeometrie, ID-Schema, JSON-Format
- [`docs/EFFEKTE.md`](docs/EFFEKTE.md) — Effekt-Vokabular
- [`docs/ARCHITEKTUR.md`](docs/ARCHITEKTUR.md) — Repo-Layout, Engine-Design
- [`docs/ROADMAP.md`](docs/ROADMAP.md) — Phasenplan
- [`docs/PLAN_SPIELBARE_VERSION.md`](docs/PLAN_SPIELBARE_VERSION.md) — Weg zur Version 1.0
- [`docs/PLAYTEST.md`](docs/PLAYTEST.md) — Playtest-Leitfaden

### Struktur

```
engine/   reines Dart-Package (btcg_engine)   → cd engine && dart test
app/      Flutter-App (Web/Android, Hotseat)  → cd app && flutter run -d chrome
tools/    sheet_import, simulator, bibeltext  → dart run <tool>
data/     Kartensets (JSON)
legacy/   archivierter Qt-Prototyp (Tag: qt-prototype) — nur als Referenz
```

Siehe `CLAUDE.md` für Arbeitsprinzipien.
