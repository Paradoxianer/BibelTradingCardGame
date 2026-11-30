# Plan — Version 1.0: einfach, intuitiv, gut spielbar

> Stand 2026-11-29. Ziel: eine Version, die eine Familie, eine Jugendgruppe
> oder ein Kind allein **ohne Erklärung von außen** starten, verstehen und
> gern zu Ende spielen kann — im Browser und auf Android, solo gegen den
> Computer oder zu zweit am Gerät. Online, Besitz, Shop und Druck (Phase 2/3)
> sind bewusst **nicht** Teil dieser Version.

## Ausgangslage

Vorhanden und tragfähig:

- Engine mit allen Regeln D1–D10, Tests, Simulator, 4 Bot-Stile
- Hotseat und Solo gegen Bot, Spielstand-Persistenz, Übergabe-Screen
- Ablege-Vorschau mit Punkten, hervorgehobene Zielfelder
- Onboarding mit echten Karten-Widgets, Deckbau mit mehreren Decks

Was einer guten 1.0 fehlt:

| Lücke | Warum es zählt |
|---|---|
| Nur 86 Karten, `gebet` trägt 60–78 % der Punkte, `tun`/`lehre` leer | Spiel fühlt sich gleichförmig an, Lernziel nur halb erfüllt |
| Bibeltexte aus gemischten, teils geschützten Übersetzungen | Kein Veröffentlichen möglich |
| Keine Mehrsprachigkeit (alle Texte hart im Code) | Verstößt gegen CLAUDE.md Prinzip 7; nachträglich teurer |
| Lernkurve: Loch-Mechanik und Evil-Ablauf sind ungewohnt | Größtes Risiko für „versteh ich nicht, leg ich weg" |
| Kein Playtest mit echten Menschen (#7) | Simulation misst Balance, nicht Spaß |

## Meilensteine

Reihenfolge nach Abhängigkeit. Jeder Meilenstein ist ein eigener Branch
(gestapelt), mit `dart analyze` + Tests vor jedem Commit.

### M1 — Kartenset vollständig und ausbalanciert (#2)

Claude entscheidet die Inhalte selbst (CLAUDE.md 3a).

1. Bibeltexte aus dem SWORD-Modul `GerMenge` (Menge 1939, gemeinfrei) per
   kleinem Tool in `tools/` ziehen statt abtippen — fehlerfrei und
   wiederholbar.
2. Die 81 Kandidaten aus `KARTEN_KANDIDATEN.md` in Batches à ~20 eintragen
   (`lehre`, `tun`, dann `glauben`, `gottesdienst`): Name, Stelle, Menge-Text,
   Lernsatz, Slot-Werte nach Person-Schwerpunkt.
3. Neues Kartenfeld **`lernsatz`** (der kindgerechte Satz) — als
   Spezifikationsänderung in KARTEN_SPEZIFIKATION §5 + Parser + Anzeige auf
   der Großansicht der Karte.
4. Bestehende 86 Karten auf Menge 1939 umstellen; doppelte `gebet`-Themen
   zusammenlegen, falls der Simulator es nahelegt.
5. Nach jedem Batch Simulator: Ziel keine Kategorie/Person > 35 % des
   Punktebeitrags, Partiedauer 15–25 Züge, Startspieler 48–52 %.
6. 2–3 weitere lochfreie Karten gezielt mitgestalten (EStart-Zudecken,
   REGELWERK §7 D7).

**Stand 2026-11-30: erledigt.** 187 Karten, alle mit Menge-Text und
Lernsatz, 3 neue lochfreie Karten, Simulator-Ergebnis in
SIMULATION_PHASE1B.md (Abschnitt M1).

**Fertig, wenn:** ~165 Karten, alle mit Menge-Text und Lernsatz, Simulator
grün, Ergebnis in `SIMULATION_PHASE1B.md` nachgetragen.

### M2 — Mehrsprachigkeit als Fundament

Früh, weil jeder spätere UI-Text sonst doppelt angefasst wird.

1. Flutter `gen-l10n` mit ARB-Dateien (`app_de.arb` als Quelle,
   `app_en.arb`), alle UI-Strings aus `app/lib/ui/` herausziehen.
2. Kartendaten sprachfähig machen: übersetzbare Felder (`name`,
   `bible_text`, `lernsatz`, Bibelstellen-Buchname) je Sprache;
   Slot-Werte bleiben sprachunabhängig. Format in KARTEN_SPEZIFIKATION
   festlegen (Vorschlag: `i18n: { "en": { … } }` pro Karte, Deutsch als
   Fallback).
3. Englisch mit gemeinfreier Übersetzung (World English Bible oder KJV),
   Sprachwahl folgt der Systemsprache, umschaltbar in den Einstellungen.

**Stand 2026-11-30: erledigt.** `gen-l10n` mit `app_de.arb`/`app_en.arb`,
Sprachwahl im Startbildschirm (Gerätesprache, Deutsch, English; wird
gespeichert), Engine-Meldungen als Codes (`RegelVerstossGrund`,
`DeckFehler`), alle 187 Karten auf Englisch (WEB). Tests: ARB-Vollständigkeit,
Karten-Vollständigkeit je Sprache, englischer Startbildschirm.

**Fertig, wenn:** App komplett auf Englisch spielbar, kein hartkodierter
UI-Text mehr, Test prüft, dass jede Karte in jeder Sprache vollständig ist.

### M3 — Verstehen ohne Erklärung

Der wichtigste Meilenstein für „intuitiv".

1. **Geführte erste Partie** statt (bzw. nach) Text-Onboarding: festes Deck,
   fester Seed, der Bot spielt mit; Hinweise erscheinen genau dann, wenn eine
   Regel das erste Mal greift (erstes Loch, erste Evil-Karte, erste
   Sofort-Reaktion). Jederzeit überspringbar.
2. **Wertung zum Anfassen:** nach jeder Wertung kurz pro Feld zeigen, welche
   Spalten wie viel gebracht haben (grün +, rot −), statt nur der Summe.
3. **Jeder Zug hat einen klaren nächsten Schritt:** eine Zeile oben sagt, was
   jetzt zu tun ist („Lege eine Karte auf eines deiner Felder", „Du darfst
   eine Evil-Karte verschenken — oder überspringen"). Unmögliche Aktionen
   sind ausgegraut statt still verweigert.
4. **Sofort-Reaktion** als deutlicher, kurzer Dialog mit „Reagieren /
   Nicht reagieren", nicht als Nebenzustand.
5. ~~Ablegen zurücknehmen~~ — **verworfen (2026-11-30):** die Punkte-Vorschau
   zeigt die Wirkung schon vor dem Legen (beim Ziehen und beim Antippen);
   ein Zurücknehmen wäre zusätzlicher Zustand, der im späteren
   Online-Multiplayer stört.
6. **Regel-Spickzettel** über ein „?" im Spiel: eine Seite, Bilder statt
   Fließtext.
7. Barrierefreiheit: Mindest-Tippflächen, Kontraste, Slot-Symbole nicht nur
   über Farbe unterscheidbar.

**Stand 2026-11-30: umgesetzt** (Prüfung mit Erstspielern folgt in M5).
„Erste Partie mit Tipps“ (leichter Computer, fester Seed) und Tipps, die
beim ersten Greifen einer Regel einmal erscheinen (`app/lib/ui/hinweise.dart`);
Zeile „Was jetzt?“ oben; Zug des Gegners und eigene Wertung je Spalte
(grün/rot); Punkte-Vorschau „vorher → nachher“ auch beim bloßen Antippen
einer Karte; Sofort-Reaktion mit „Reagieren mit …“/„Nicht reagieren“;
„Zug beenden“ als klarer Abschluss; „?“ öffnet den Regel-Spickzettel;
Einführung nur beim ersten Start; Screenreader-Beschriftung der Karten.
Slot-Symbole sind ohne Farbe unterscheidbar (Ziffer, Minus mit Dreiecken,
feste Spalte je Person) — dafür war nichts zu ändern.

**Fertig, wenn:** ein Erstspieler die geführte Partie ohne Hilfe beendet und
danach eine freie Partie gegen den Bot gewinnen *kann*.

### M4 — Spielgefühl

1. **Startdecks** zum Sofort-Losspielen (z. B. „Gebet", „Glauben & Tun",
   „Gemeinde") — der Deckbau bleibt für Fortgeschrittene.
2. **Bot-Schwierigkeit** in der UI: Leicht (Zufall), Mittel (Defensiv),
   Schwer (Greedy/Anführer) — die Bots gibt es schon.
3. Animationen: Karte fliegt aufs Feld, Löcher „leuchten" kurz auf, wenn
   darunter Punkte sichtbar werden; Heiligkeit zählt sichtbar hoch.
4. Siegbildschirm mit Partie-Rückblick und den Lernsätzen der gespielten
   Karten („Das hast du heute gelernt").
5. Optional: dezente Sounds, abschaltbar.

**Stand 2026-11-30: umgesetzt.** Drei Startdecks (`data/sets/base_startdecks.json`,
erzeugt mit `tools/simulator/bin/startdecks.dart`: je 10 Kandidaten, 200
Partien gegen Zufallsdecks, gewählt der nächste an 50 % — Gebet 50,5 %,
Glauben & Tun 51,5 %, Gemeinde 50,0 %), Deckwahl und Schwierigkeit
(Leicht = Zufall, Mittel = Defensiv, Schwer = Greedy) auf dem Startbildschirm,
Animationen (Karte erscheint auf dem Stapel, Feld leuchtet bei Punktänderung,
Heiligkeit zählt), Siegbildschirm mit Rückblick und „Das hast du heute
gelernt“. Sounds (optional) bewusst weggelassen — erst wenn Playtests sie
wünschen.

### M5 — Playtests und Feinschliff (#7)

1. Web-Build auf GitHub Pages als Testversion.
2. 3 Runden Playtests (Kinder 8–12, Jugendliche, Erwachsene), kurzer
   Beobachtungsbogen: Wo stocken sie? Was fragen sie? Wie lange dauert eine
   Partie? Würden sie nochmal spielen?
3. Jede Runde: die 3 größten Stolpersteine beheben, dann nächste Runde.

**Stand 2026-11-30: vorbereitet, Playtests offen.** Testversion wird bei jedem
Merge nach `master` auf GitHub Pages gebaut (Workflow bestand schon); neu:
CI-Workflow für alle Pakete bei jedem Pull Request, Test gegen
auseinanderlaufende Kartendaten-Kopien, Leitfaden und Beobachtungsbogen in
`docs/PLAYTEST.md`. Die drei Runden mit echten Menschen kann nur das Team
durchführen.

### M6 — Release 1.0

1. REGELWERK auf v1.0 heben (alle Zahlen final).
2. Web (GitHub Pages) + Android-Build (Play Store intern/offen).
3. README für Spieler (nicht nur Entwickler), Datenschutzhinweis (lokal,
   keine Datenerhebung).

**Stand 2026-11-30: vorbereitet.** REGELWERK auf v1.0 (Release-Kandidat)
mit Zahlentabelle §7a; README für Spieler mit Datenschutzhinweis; Web-Build
liefert CanvasKit selbst aus (kein Google-CDN). Android: Gradle/AGP/Kotlin
auf die Mindestversionen der aktuellen Flutter-Version gehoben, App-Name
gesetzt. **Bleibt beim Team:** Playtests (M5) abwarten und Zahlen
bestätigen; Release-Signaturschlüssel anlegen (derzeit Debug-Signatur);
Play-Store-Eintrag (Konto, Datenschutzerklärung als URL, Screenshots);
optional Schriftdatei mitliefern, damit die Webversion keine Schriften von
Google lädt.

## Bewusst nicht in 1.0

Online-Multiplayer, Konten, Kartenbesitz/Tausch, Shop/Booster, Druck,
echtes Artwork (#14 — Platzhalter bleiben, sofern Playtests nicht zeigen,
dass es den Spielspaß blockiert), weitere Effekte über EFFEKTE.md hinaus.

## Reihenfolge auf einen Blick

```
M1 Karten ──┐
            ├─► M3 Verstehen ─► M4 Spielgefühl ─► M5 Playtests ─► M6 Release
M2 i18n  ───┘
```

M1 und M2 können parallel laufen; M3 baut auf beiden auf, weil Tutorial-
und Hinweistexte direkt mehrsprachig und mit den finalen Karten entstehen.
