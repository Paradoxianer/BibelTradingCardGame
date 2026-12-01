# Roadmap — BibelTradingCardGame

## Stand (2026-12-01)

**Phase 1b ist im Code abgeschlossen — es fehlen Playtests mit Menschen.**
Die spielbare Version 1.0 (docs/PLAN_SPIELBARE_VERSION.md, M1–M6) und die
Spieldesign-Überprüfung (docs/SPIELDESIGN.md, V1–V6) sind umgesetzt und
auf GitHub Pages zum Testen veröffentlicht.

| Phase | Inhalt | Status |
|---|---|---|
| 0 | Repo-Umbau auf Flutter | ✅ |
| 1 | Engine + Hotseat | ✅ |
| 1b | Simulation, Balance, spielbare Version, Spieldesign | ✅ im Code · ⏳ Playtests |
| 2 | Online & Besitz | offen (Sammlung/Packs schon als reine Engine-Logik vorbereitet) |
| 3 | Shop, Druck, Artwork | offen |

Vorhanden: 187 Karten (Deutsch/Englisch, Menge 1939 / World English Bible,
Lernsatz je Karte), Seltenheit = Stärke, 88 Karten mit Fähigkeit aus dem
Vers, 7 Sofort-Reaktionen, Lern-Moment, Sieg bei 75, drei Bot-Stufen,
Startdecks, Deckbau-Coverflow, eigene Sammlung mit Booster-Packs,
Web + Android (iOS-Gerüst).

Nächste Schritte, in dieser Reihenfolge:

1. **Playtests** mit Menschen, besonders Kindern (docs/PLAYTEST.md) — trägt
   der Spaß, bleiben die Lernsätze hängen?
2. **Android-Release:** Signierschlüssel, Store-Eintrag,
   Datenschutzerklärung (braucht den Projektinhaber).
3. **Artwork** statt Platzhalterbild — größte Lücke vor Druck und
   öffentlichem Start.
4. **Phase 2:** Multiplayer-Server, Tausch doppelter Karten.

## Phase 0 — Repo-Umbau (Qt archivieren, Flutter aufsetzen)

Das bestehende Repository bleibt erhalten (Historie, Issues, Name). Der
Qt-Prototyp wird archiviert, nicht gelöscht:

```bash
git tag qt-prototype                      # Stand für immer auffindbar
mkdir legacy
git mv *.cpp *.h *.ui *.pro legacy/
git mv ArtWork legacy/ArtWork
git commit -m "Qt-Prototyp nach legacy/ archiviert (Tag: qt-prototype)"

# Struktur anlegen
mkdir -p docs data/sets assets engine tools
# docs/*.md + CLAUDE.md einchecken
flutter create app --platforms web,android
cd engine && dart create -t package .    # bzw. pubspec manuell, Name: btcg_engine
```

README.md neu schreiben (Projektziel, Verweis auf docs/, Hinweis auf legacy/).

**Definition of Done:** Repo gebaut (`flutter build web` in app/ läuft),
Doku eingecheckt, Qt unter legacy/ unangetastet. ✅

## Phase 1 — Engine + Hotseat-Prototyp ✅

1. **Datenmodell + Parser** für `data/sets/*.json` (KARTEN_SPEZIFIKATION §5).
2. **Engine-Kern:** GameState, Commands, Phasenablauf, Wertungsalgorithmus,
   Siegprüfung — testgetrieben gegen REGELWERK.md. Offene D-Entscheidungen
   werden als Konfigurationsflags implementiert, wo billig (mind. D1, D5-Option),
   damit die Simulation Varianten vergleichen kann.
3. **Kartendaten importieren:** `Bibelsammelkartenspiel_final.json`
   (106 Karten) bereinigen und ins Zielformat überführen
   (KARTEN_SPEZIFIKATION §5–6). Datenfehler vorher beheben: fehlender `name`
   in R_Glauben, zwei `#NUM!`-Werte in R_Gottesdienst. `strongness`/`rare`
   nicht übernehmen. Fehlende Kategorien `tun` und `lehre` redaktionell
   nachziehen.
4. **UI-Prototyp Loch-Mechanik** (wichtigster UI-Baustein, früh bauen):
   Stapel-Widget mit Durchschein-Darstellung und Lege-Animation.
5. **Hotseat-Spiel:** kompletter Spielfluss für 2 Spieler an einem Gerät,
   Wertungs-Aufschlüsselung sichtbar.

**Definition of Done:** Eine vollständige 2-Spieler-Partie auf dem Handy/Browser
spielbar; alle Regelwerk-Tests grün. ✅

## Phase 1b — Simulation & Feinjustierung (✅ bis auf Playtests)

1. `tools/simulator/` (ARCHITEKTUR §4) + einfacher Greedy-Bot.
2. Massensimulation; Metriken gegen Zielwerte (Baseline bereits gemessen,
   siehe REGELWERK §7):
   - Partiedauer — ✅ seit SPIELDESIGN V3 (Sieg bei 75, Nachzieher +3):
     12–16 eigene Züge, 21–29 Züge gesamt
   - Startspieler-Winrate 48–52 % — **erledigt:** die naive Prototyp-Baseline
     von 56 % war zu pessimistisch; die vollständige Bot-Simulation liegt bei
     51–52,7 % (n=1000, mehrere Seeds), knapp im/am Zielkorridor.
     D5-Zusatzoption gegengetestet: ändert die Winrate nicht messbar
     (±0,5 Punkte, im Rauschen) → **nicht übernommen**, siehe
     docs/SIMULATION_PHASE1B.md und REGELWERK §7.
   - keine Kategorie/Person > ~35 % des Gesamtpunktebeitrags — ✅ Personen
     31–36 %, gebet 27–30 % (SIMULATION_PHASE1B.md)
   - prüfen, ob `erneuerung` die Evil-Handverstopfung wirklich löst (D6) —
     **gemessen:** echte Blockade kommt praktisch nie vor (≤ 0,1 % der
     Bauphasen), auch ohne Ventil; `erneuerung` lindert nur die teilweise
     Verstopfung zurückhaltender Spieler um 15–22 %, ohne die Partie zu
     verlängern. Siehe docs/SIMULATION_PHASE1B.md, Nachtrag 2026-10-08
   - `umordnung` gesondert bewerten (schwer abschätzbarer Effekt)
3. Regelvarianten (D1, D5, D6) im A/B-Vergleich → **Entscheidungen fixieren,
   REGELWERK auf v1.0 heben.** ✅ (REGELWERK v1.0-Kandidat)
4. Kartenwerte nachjustieren, volles Basis-Set — ✅ 187 Karten, gepflegt
   direkt in `data/sets/base.json` (Bibeltexte per `tools/bibeltext`).
5. ⏳ **Playtests mit echten Menschen** (Gemeinde/Jugendgruppe, Kinder) —
   Simulation findet Ungleichgewichte, aber nicht Spielspaß. Leitfaden:
   docs/PLAYTEST.md.

**Simulationsbericht (Bot-Massensimulation über mehrere Bot-Stile):
[docs/SIMULATION_PHASE1B.md](SIMULATION_PHASE1B.md).** Auffälligster Befund:
`gebet` trägt 60–78 % der Wertungspunkte bei (Zielwert < 35 %) — direkte
Folge der Kartenzahl-Schieflage (66 gebet vs. 13/7/0/0). Daraus folgte die
Aufgabe (✅ erledigt in M1: tun/lehre befüllt, gebet 27–30 %):

- **Kategorien `tun`/`lehre` befüllen, alle Kategorien auf eine ähnliche
  Kartenzahl bringen**, priorisiert nach den wichtigsten Lehrversen der
  Bibel. Claude wählt Verse, Texte und Zielzahlen selbst (CLAUDE.md 3a) und
  belegt die Balance per Simulator — Umsetzung siehe
  [docs/PLAN_SPIELBARE_VERSION.md](PLAN_SPIELBARE_VERSION.md), Meilenstein 1.

## Phase 2 — Online & Besitz

- Server mit autoritativer Engine, Matchmaking „Gäste spielen sofort"
  (automatische Gast-ID, Namen vergeben), Konten via Google OAuth.
- Kartentausch nur für registrierte Konten.
- Physische Karten claimen: QR (Exemplar-ID) + TAN, Besitz-Datenbank
  (bewusst zentral, keine Blockchain — s. KARTEN_SPEZIFIKATION §4).
- Fortschritt/Level (Erfahrungspunkte-Idee aus dem Spreadsheet) — Design dann.
- Sammlung und Booster sind lokal schon da (docs/SAMMLUNG.md); der Server
  übernimmt dieselben Engine-Funktionen (`sammlung.dart`).

## Phase 3 — Shop, Booster und physischer Druck

### Shop-Leitplanken (verbindlich, vor der Umsetzung festgelegt)

1. Seltenere Karten sind stärker (KARTEN_SPEZIFIKATION §7, Entscheidung 2026-11-30); Sammeln lohnt sich spielerisch. Ein gut abgestimmtes Deck aus häufigen Karten muss trotzdem gewinnen können.
2. Voraussetzung im Datenmodell: Feld `seltenheit`
   (KARTEN_SPEZIFIKATION §7) — muss vor dem ersten Set-Release gepflegt sein.

### Druck

- Druckvorlagen-Generator aus `data/sets/` + Artwork (Slots rastergenau,
  Stanz-Toleranzen), Kleinauflage als Proof of Concept.
- Echtes Artwork ersetzt `Placeholder.png` (aktuell bei allen 187 Karten).
- QR/TAN-Aufdruck je Exemplar, Abgleich mit Besitz-System aus Phase 2.

## Bewusst NICHT im Scope (bis mindestens Phase 2)

- Kein Blockchain/NFT
- Keine KI-Gegner über simple Bots hinaus (Greedy/Zufall/Defensiv/Anführer
  aus `engine/bots/` sind genau diese Grenze — als Solo-Gegner in der App
  verdrahtet, keine weitere KI geplant)
- Keine Effekt-Engine „auf Vorrat" — Effekte erst, wenn konkrete Karten sie
  brauchen (seit SPIELDESIGN V1 nutzen 88 Karten die Effekte)

**iOS ist seit 2026-08-05 im Scope** (ursprünglich hier ausgeschlossen bis
Phase 2 — auf expliziten Wunsch vorgezogen). Projektgerüst
(`app/ios/`) ist angelegt; Build/Test brauchen Xcode auf macOS und sind auf
einer reinen Linux-Entwicklungsumgebung nicht möglich (siehe
ARCHITEKTUR.md §3).
