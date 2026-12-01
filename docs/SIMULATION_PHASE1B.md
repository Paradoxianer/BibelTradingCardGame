# Simulationsbericht — Phase 1b (Bot-Massensimulation)

> Stand: 2026-08-05. Erzeugt mit `tools/simulator` gegen `data/sets/base.json`
> (106 Karten, Set BASE). Ergänzt die Baseline-Messung in REGELWERK.md §7 um
> mehr Bot-Stile und dient als Diskussionsgrundlage für Phase 1b — **kein
> Ersatz für die dort vorgesehenen Playtests mit echten Menschen** und keine
> Freigabe einer D-Entscheidung.

## Methodik

- **Engine:** `btcg_engine`, deterministisch, seedbar. Jede Partie: 300
  Durchläufe, Startseed 1, Schrittweite 10 zwischen Partien.
- **Decks:** je Partie zufällig aus dem vollen Kartenpool gebaut (28
  Ressourcen + 7 unterschiedliche Evil, REGELWERK §2), unabhängig pro Spieler.
- **Reaktion-Phase:** kein Bot reagiert aktiv (im Bestand hat keine Karte
  `sofort: true` — siehe „Bekannte Grenzen" unten).
- **Abbruchsicherung:** Partien, die nach 20.000 Commands nicht enden,
  zählen als „abgebrochen", nicht als Fehler. In allen Läufen unten: 0
  Abbrüche.

## Bot-Übersicht (`engine/lib/bots/`)

| Bot | Bauen | Evil |
|---|---|---|
| `ZufallsBot` | zufällige Handkarte auf zufälliges Feld (oder zufällig passen) | zufällige Evil-Karte auf zufälliges legales Ziel (oder passen) |
| `GreedyBot` | Karte/Feld mit bestem Sofort-Wertungs-Preview, auch bei Gleichstand/Verschlechterung (siehe Erkenntnis 1) | Ziel, das den größten Schaden anrichtet |
| `DefensivBot` | wie Greedy | passt immer — außer die Hand ist komplett mit Evil verstopft (Notausgang, siehe Erkenntnis 2) |
| `AnfuehrerBot` | wie Greedy | greift immer den Spieler mit der höchsten Heiligkeit an (Kingmaking-Test, D8) — **bei 2 Spielern identisch zu Greedy**, Unterschied zeigt sich erst bei 3+ Spielern |

## Ergebnisse (mit Evil, sofern nicht anders vermerkt)

| Paarung | Variante | Partiedauer (Median) | Startspieler-Winrate | Tiefpunkt Heiligkeit | Dominanz Kategorie | Dominanz Person |
|---|---|---:|---:|---:|---|---|
| Greedy vs. Greedy | Basis | 31 | 52,7% | 0 | gebet 63,5% | Vater 45,2% |
| Greedy vs. Greedy | ohne Evil | 21 | 61,0% | 27 | gebet 78,3% | Vater 44,5% |
| Greedy vs. Greedy | D5 (Startspieler 4 Karten) | 31 | 53,7% | 0 | gebet 63,4% | Vater 45,0% |
| Zufall vs. Zufall | Basis | 72 | 47,0% | 0 | evil 49,3% | Sohn 51,7%* |
| Zufall vs. Zufall | ohne Evil | 46 | 52,0% | 0 | gebet 63,5% | Vater 58,7% |
| Greedy vs. Zufall | Basis | 28 | 50,0% | 0 | gebet 42,5% | Vater 54,1% |
| Defensiv vs. Defensiv | Basis | 23 | 59,0% | 22 | gebet 75,5% | Vater 45,0% |
| Defensiv vs. Greedy | Basis | 23 | 51,0% | 0 | gebet 67,2% | Vater 45,5% |
| Defensiv vs. Greedy | ohne Evil | 21 | 61,0% | 27 | gebet 78,3% | Vater 44,5% |
| Anführer vs. Greedy | Basis | 31 | 52,7% | 0 | gebet 63,5% | Vater 45,2% |
| Anführer vs. Defensiv | Basis | 24 | 50,0% | 0 | gebet 66,4% | Vater 45,3% |
| Anführer vs. Anführer | Basis | 31 | 52,7% | 0 | gebet 63,5% | Vater 45,2% |

*„Dominanz Person" bei Zufall vs. Zufall ist mit Vorsicht zu lesen: die
Summen sind hier überwiegend negativ (Evil dominiert), „Anteil" meint den
Anteil am Betrag, nicht am Nutzen.

**Zielwerte (ROADMAP Phase 1b / REGELWERK §7):** Partiedauer 15–25 Züge,
Startspieler-Winrate 48–52%, Tiefpunkt nie 0, Dominanz je Kategorie/Person
< 35%.

## Zwei nicht-triviale Erkenntnisse

**1. Ein rein auf die aktuelle Wertung schauender Bot hortet Karten für
immer.** REGELWERK §6 belohnt bewusst erst *künftige* Züge ("bunter Wert auf
der obersten Karte zählt NICHT"). Ein Bot, der nur bei echter Verbesserung
baut, findet an einem lokalen Optimum nie eine — die Hand wird nie leer, D2
greift nie, die Partie endet nicht. `GreedyBot` baut deshalb auch bei
Gleichstand oder Verschlechterung, wenn nichts Besseres existiert.

**2. Reine Pazifisten würden ihre eigenen Evil-Karten nie wieder los.**
REGELWERK kennt kein Ablegen — eine gezogene eigene Evil-Karte verlässt die
Hand nur durchs Ausspielen. Ein Bot, der Evil kategorisch verweigert, verstopft
irgendwann alle 5 Handplätze mit unspielbaren Evil-Karten und blockiert damit
auch das Nachziehen der übrigen (spielbaren) Kartenarten. `DefensivBot` hat
deshalb einen Notausgang: Evil nur, wenn die Hand komplett damit verstopft
ist. Das ist ein Befund über die Regeln selbst, kein Bot-Artefakt — für
Menschen dürfte das kaum auffallen (niemand spielt buchstäblich für immer
passiv), ist aber relevant für D6 (Evil-Handverstopfung) und die
`erneuerung`-Effektkarte als Ventil.

## Bewertung gegen die Zielwerte

- **Startspieler-Winrate liegt mit Evil bereits nahe am Zielkorridor**
  (52,7% Greedy/Greedy, 50,0% Greedy/Zufall) — knapp über der oberen Grenze,
  aber deutlich näher als die 56% aus der ursprünglichen Baseline.
  **D5 ändert praktisch nichts** (53,7% statt 52,7%, im Rauschen bei n=300).
- **Partiedauer liegt bei Greedy-Bots durchgängig über dem Zielkorridor**
  (31 statt 15–25 Züge). Das ist am ehesten ein Artefakt der eigenen
  Bot-Heuristik (andere Spielweise als die ursprüngliche Baseline), nicht
  notwendigerweise ein Regelproblem.
- **Kategorie-Dominanz ist der auffälligste Befund:** `gebet` trägt in jeder
  Variante 60–78% der Punkte — weit über 35%. Deckt sich mit der
  Kartenverteilung (66 von 106 Karten sind `gebet`) und dürfte sich mit den
  fehlenden Kategorien `tun`/`lehre` entschärfen, sobald die existieren.
- **Tiefpunkt 0 wird mit Evil erreicht, ohne Evil nie** — das Nulldrücken
  hängt an Evil bzw. an aggressiver Spielweise, nicht an EStart allein.
- **AnfuehrerBot zeigt bei 2 Spielern keinen Unterschied zu GreedyBot**
  (Kingmaking-Verhalten braucht 3+ Spieler — am Engine-Test bestätigt,
  in der aktuellen 2-Spieler-CLI aber nicht sichtbar).
- **Slot-Spezialisierung ist mindestens für eine Person (Sohn) eine stark
  dominante Strategie** (71,7% Winrate) — siehe eigener Abschnitt unten.
  Das ist neben der Kategorie-Dominanz der zweite konkrete
  Balancing-Hinweis aus dieser Runde.

## Spieldynamik (Greedy vs. Greedy, Basis, n=300)

Zusätzliche Metriken zur Frage „ist es abwechslungsreich/spannend genug":

| Metrik | Wert |
|---|---|
| Führungswechsel je Partie (Median) | 3,0 |
| Schwankung der Wertung je Zug (Std.-Abw.) | 4,66 |
| Genutzte Kartenvielfalt | 98,1% (104/106 Karten mind. 1× gespielt) |
| Meistgespielte Karten | fast ausschließlich Evil-Karten (E1208: 161×, E1215/E1211/E1219: je 156×, E1201: 153×) |

**Lesart:** Die Kartenvielfalt ist hoch — die Bots nutzen praktisch das ganze
Set, kein Zeichen für "totes Gewicht" im Kartenpool. Die Führung wechselt im
Schnitt 3× pro Partie, also nicht spannungslos-statisch, aber auch kein
Ping-Pong. Auffällig: Die *häufigsten* Einzelkarten sind fast alle Evil —
das folgt daraus, dass **jedes** Deck alle 7 seiner Evil-Karten fast
zwangsläufig einsetzt (GreedyBot spielt Evil immer, wenn legal), während
sich die 28 Ressourcenplätze über 86 mögliche Ressourcenkarten verteilen.
Kein Hinweis auf eine einzelne "Pflichtkarte" unter den Ressourcenkarten.

## Slot-Spezialisierung: lohnt sich ein Deck auf eine Person zuschneiden?

Nutzer-Hypothese: gezieltes Deckbuilding auf eine Person (z. B. Vater/V1+V2)
könnte einen Vorteil verschaffen — zumal Vater in der normalen Simulation
bereits ~45% der Punkte trägt. Getestet mit `bin/spezialisierung.dart`:
Ressourcenkarten werden nach Rohwert für die Zielperson sortiert und
priorisiert ins Deck genommen (statt zufällig), Evil bleibt unverändert;
GreedyBot auf beiden Seiten, 300 Partien je Person gegen ein normales
Zufallsdeck.

| Spezialisiert auf | Winrate Spezialist | Ø Heiligkeit Spezialist | Ø Heiligkeit Normal |
|---|---:|---:|---:|
| Vater | **36,0%** | 78,2 | 92,4 |
| Sohn | **71,7%** | 95,9 | 75,4 |
| Heiliger Geist | 51,3% | 86,1 | 85,7 |

**Überraschung: Die Hypothese trifft zu, aber nicht so wie erwartet.**
Sohn-Spezialisierung ist eine deutlich dominante Strategie (71,7% statt
50%), Vater-Spezialisierung dagegen **schadet** (36,0% — schlechter als
Zufall!), obwohl Vater in normalem Spiel am meisten zur Wertung beiträgt.

Wahrscheinliche Erklärung (nicht abschließend bewiesen): Die Sortierung
optimiert nur auf *rohen Slot-Wert*, nicht auf *Löcher*. Da bunte Werte auf
der obersten Karte nie zählen (REGELWERK §6), ist eine Karte nur dann etwas
wert, wenn später eine andere Karte mit Loch an derselben Position draufkommt.
Karten mit hohem Vater-Rohwert sind im Bestand tendenziell genau die Karten
*ohne* Loch an V1/V2 — die Sortierung wählt also bevorzugt Karten, deren
eigener Vater-Wert kaum je sichtbar wird, und verdrängt dabei die
Loch-Karten, die diesen Wert überhaupt freilegen könnten. Ob das bei Sohn
zufällig andersrum ist oder ob da ein echter Unterschied im Kartendesign
steckt, wäre mit `tools/simulator/bin/spezialisierung.dart` (Kartenliste je
Deck ausgeben) weiter nachzuvollziehen.

**Einordnung:** Das ist ein echter, reproduzierbarer Befund mit der
aktuellen Bot-Heuristik und den aktuellen 106 Karten — aber die
Deckbau-Heuristik hier ist bewusst naiv (nur Rohwert, keine Loch-Rücksicht).
Eine raffiniertere Spezialisierung (die auch Löcher einpreist) könnte andere
Ergebnisse liefern. Für die Balance-Diskussion heißt das trotzdem: **Es gibt
mindestens eine Person (Sohn), bei der simples "stärkste Karten zuerst"
schon einen großen Vorteil bringt** — das ist ein Datenpunkt, dem die
Kartenwerte-Feinjustierung (ROADMAP Phase 1b Schritt 4) Beachtung schenken
sollte.

## Nachtrag 2026-08-13 — D5 mit größerer Stichprobe bestätigt

Zur Entscheidung D5 (REGELWERK §7) zusätzlich Greedy vs. Greedy mit n=1000
statt 300 und drei verschiedenen Seeds gegengetestet, um „im Rauschen bei
n=300" (oben) fester zu belegen:

| Seed | Ohne D5 | Mit D5 | Differenz |
|---|---:|---:|---:|
| 1 | 51,2% | 51,6% | +0,4 |
| 7 | 52,5% | 52,1% | −0,4 |
| 99 | 51,8% | 51,9% | +0,1 |

Differenz wechselt das Vorzeichen zwischen den Seeds und bleibt überall
unter 0,5 Punkten — kein systematischer Effekt. Alle sechs Läufe liegen
zudem bereits im oder knapp am Zielkorridor (48–52%), deutlich unter der
ursprünglichen 56%-Prototyp-Baseline aus REGELWERK §7. **Entscheidung: D5
wird nicht übernommen** — der Flag bleibt im Code (`RegelConfig.
startspielerZiehtNurVier`, per CLI: `--startspieler-vier`) für spätere
Nachmessungen (z. B. sobald `tun`/`lehre` befüllt sind), Standard bleibt aus.

## Nachtrag 2026-10-08 — D6: Evil-Handverstopfung und `erneuerung` (#4)

**Frage:** Reicht es, dass Evil-Handverstopfung keine eigene Sonderregel hat
und `erneuerung` (EFFEKTE §2.7) als Ventil dient (REGELWERK D6)?

**Problem vorab:** Im Basis-Set trägt keine der 106 Karten einen Effekt, also
auch keine `erneuerung`. Das Ventil existiert in den Daten gar nicht. Der
Simulator hat deshalb die Testoption `--erneuerung N` bekommen: N zufällige
Ressourcenkarten je Deck erhalten den Effekt `erneuerung` (menge 2), Slots
und Kategorie bleiben gleich. Die echten Kartendaten bleiben unangetastet.
`GreedyBot` (und damit auch `DefensivBot` beim Bauen) mischt beim Bauen
einer solchen Karte die Evil-Karten seiner Hand zurück. Vorher gab er keine
Auswahl mit, sodass die Karte nichts getauscht hätte.

**Messgrößen** (zu Beginn jeder Bauphase des aktiven Spielers):
Ø Evil-Karten in der Hand (Hand max. 5) und Anteil der Bauphasen, in denen
die Hand *nur* aus Evil besteht (nichts baubar).

n=500 je Zeile, Seed 42:

| Paarung | erneuerung je Deck | Ø Evil in Hand | reine Evil-Hand | Partien betroffen | Partiedauer (Median) |
|---|---|---|---|---|---|
| Greedy vs. Greedy | 0 | 0,41 | 0,0 % | 0/500 | 31 |
| Greedy vs. Greedy | 2 | 0,41 | 0,0 % | 0/500 | 31 |
| Defensiv vs. Defensiv | 0 | 2,02 | 0,1 % | 10/500 | 23 |
| Defensiv vs. Defensiv | 1 | 1,88 | 0,1 % | 7/500 | 23 |
| Defensiv vs. Defensiv | 2 | 1,71 | 0,1 % | 6/500 | 22 |
| Defensiv vs. Greedy | 0 | 1,25 | 0,0 % | 4/500 | 23,5 |
| Defensiv vs. Greedy | 2 | 1,08 | 0,1 % | 6/500 | 23 |

Gegenprobe Defensiv vs. Defensiv, Seed 7: 1,93 → 1,63 (2 Kopien) → 1,50
(3 Kopien). Reine Evil-Hände 6 → 2 → 1 von 500 Partien.

**Befund:**

1. **Echte Blockade (nichts baubar) kommt praktisch nicht vor**, selbst
   nicht ohne Ventil: höchstens 0,1 % der Bauphasen, und nur bei einem Bot,
   der Evil bewusst zurückhält. Wer Evil spielt, wird es los. Pro Runde darf
   man genau eine Evil-Karte auf den Gegner legen, das genügt bei 7 Evil-
   Karten in 35.
2. **Teilweise Verstopfung gibt es — aber nur bei Zurückhaltung.** Ein
   Spieler, der Evil nur notgedrungen spielt, trägt im Schnitt rund 2 von 5
   Handplätzen mit Evil herum. Das ist eine selbst gewählte Einschränkung
   (weniger Bauoptionen), keine Regel-Sackgasse.
3. **`erneuerung` lindert genau diese teilweise Verstopfung, aber mäßig:**
   −15 % Evil in der Hand bei 2 Kopien, −22 % bei 3. Bei aggressiver
   Spielweise wirkungslos (Evil ist dort ohnehin nach einem Zug weg).
4. **Die befürchtete Partieverlängerung (EFFEKTE §2.7, Wechselwirkung mit D2)
   tritt nicht auf:** Median unverändert bzw. 1 Zug kürzer. Startspieler-
   Winrate bleibt im Rauschen.

**Einordnung für D6:** "Keine eigene Sonderregel" reicht nach dieser
Messung. Sie reicht sogar ohne `erneuerung`-Karten im Set. `erneuerung` ist
ein sinnvolles, ungefährliches Komfort-Ventil für zurückhaltende Spieler,
aber keine Notwendigkeit. Grenzen: nur 2 Spieler, nur Bots. Ob Menschen
Evil öfter zurückhalten als `DefensivBot`, zeigen erst Playtests (#7).

## Bekannte Grenzen

- **Keine Effektkarten im Bestand** (alle 106 Karten: `effekt: null`) — die
  Effekt-Resolver der Engine sind getestet, aber diese Simulation sagt
  nichts über `umkehrung`, `schutz`, `suche` usw. aus, weil keine Karte sie
  trägt. Ausnahme: `erneuerung` wurde für D6 per Testoption künstlich
  eingemischt (siehe Nachtrag 2026-10-08).
- **Keine `sofort`-Karten im Bestand** — die Reaktion-Phase kommt in dieser
  Simulation nie zum Einsatz.
- Bot-Heuristiken sind Näherungen, keine optimalen Spieler — absolute Zahlen
  (bes. Partiedauer) sind zwischen unterschiedlichen Bot-Designs nicht
  direkt vergleichbar.
- `seltenheit`/`anzahlImDeckMax` im importierten Kartenset sind selbst
  Platzhalter (siehe Commit „sheet_import-Pipeline") — die Deckzusammen-
  setzung dieser Simulation trägt diese Unschärfe mit.

## Reproduktion

```bash
cd tools/simulator
dart run bin/simulator.dart --spiele 300 --seed 1 --bot1 greedy --bot2 greedy
dart run bin/simulator.dart --spiele 300 --seed 1 --bot1 greedy --bot2 greedy --ohne-evil
dart run bin/simulator.dart --spiele 300 --seed 1 --bot1 greedy --bot2 greedy --startspieler-vier
dart run bin/simulator.dart --spiele 500 --bot1 defensiv --bot2 defensiv --erneuerung 2  # D6
# --bot1/--bot2: greedy | zufall | defensiv | anfuehrer

dart run bin/spezialisierung.dart --spiele 300 --seed 1
```

## M1 — Kartenset erweitern (Stand 2026-11-30)

Messung jeweils `dart run bin/simulator.dart --seed 1` (300 Partien,
Greedy vs. Greedy, Evil an) und Stichproben mit anderen Bot-Paarungen.

### Batch 1: 25 `lehre`-Karten (LE2001–LE2025)

Slot-Werte am Bestand ausgerichtet (Ø 2,3 Löcher, Ø Wertsumme 3,0): je Karte
2 Löcher (L4 „Vater, Sohn und Geist" 3), Wertsumme 3, die `2` bei der
Schwerpunkt-Person aus KARTEN_KANDIDATEN. Seltenheit 8 häufig / 8 selten /
6 episch / 3 einzigartig (Stand damals; seit 2026-11-30 gilt Seltenheit = Stärke, siehe Abschnitt „Seltenheit“).

| Messung | vorher (86 Karten) | nachher (111) |
|---|---:|---:|
| Partiedauer Median (Greedy/Greedy) | 31 | 33 |
| Partiedauer Median (Defensiv/Greedy) | 23 | 25 |
| Startspieler-Winrate (Greedy/Greedy) | 52,7 % | 52,0 % |
| Anteil `gebet` | 63,5 % | **48,6 %** |
| Anteil `lehre` | — | 18,9 % |
| Person Vater / Sohn / Geist | 45 / 23 / 32 % | 42 / 29 / 29 % |

`lehre` stellt 22,5 % der Ressourcenkarten und trägt 18,9 % bei — pro Karte
etwa so stark wie `gebet` (59,5 % Karten → 48,6 %). Die Karten sind also
nicht übermächtig. Ziel < 35 % je Kategorie/Person ist noch nicht erreicht;
die `tun`-Karten (überwiegend Sohn) folgen als nächster Batch.

### Batch 2–4: `tun`, `glauben`, `gottesdienst` + Umstellung des Bestands

- 56 weitere Karten (TU2001–TU2025, RG1114–RG1126, GD1207–GD1224), drei
  davon bewusst lochfrei (TU2021, RG1116, GD1215 — EStart zudecken, D7).
- Alle 187 Karten: Text Menge 1939 (`tools/bibeltext`), Lernsatz.
- Bestand bereinigt: fehlerhafte Stellen (`2. Matthäus`, `Offbenbarung`,
  Abkürzungen), Tippfehler in Namen, dreifach Jakobus 1,27 → zwei neue
  Stellen (5. Mose 10,18; Psalm 24,3–4), Parallele 2. Sam 22,7 / Ps 18,7 →
  Ps 50,15, Hesekiel 5,13 (Zorngericht) → 1. Kor 14,3, 1. Kor 11,13
  (Kopfbedeckung, konfessionell strittig) → Vaterunser Mt 6,9–10,
  E1215 doppelt Mk 11,25 → Mt 6,15.
- Personen-Ausgleich: bei 16 `gebet`-Karten wurden die Slot-Paare Vater↔Sohn
  bzw. Vater↔Geist getauscht (Löcher wandern mit, Kartenstärke bleibt).
  Wertsumme danach V 163 / S 168 / G 163.

| Messung (Seed 1, 300 Partien) | Greedy/Greedy | Defensiv/Greedy | Anführer/Defensiv |
|---|---:|---:|---:|
| Partiedauer Median | 33 | 25 | 25 |
| Startspieler-Winrate | 51,7 % | 50,7 % | 51,7 % |
| größte Kategorie (`gebet`) | 32,4 % | 35,2 % | 33,5 % |
| größte Person | Sohn 33,7 % | Vater 36,7 % | Vater 35,3 % |
| genutzte Kartenvielfalt | 99 % | 99,5 % | 99,5 % |

Kategorie-/Personenziel (< 35 %) ist in der Hauptpaarung erreicht, in den
defensiven Paarungen bis auf 1–2 Prozentpunkte. Offen bleibt die
**Partiedauer** bei Greedy/Greedy (33 statt 15–25 Züge) — das ist kein
Karteneffekt (vorher 31), sondern eine Eigenschaft der Regel/Bots und wird
in M5 mit echten Playtests bewertet.

### Seltenheit = Stärke (2026-11-30)

Entscheidung: seltenere Karten sind stärker (KARTEN_SPEZIFIKATION §7). Vorher
war die Seltenheit ohne Zusammenhang mit der Stärke (Mittel ΔHeiligkeit je
Stufe zwischen −0,08 und +0,16). Neu: Stufen nach biblischer Zentralität
(einzigartig 10, episch 26) bzw. gemessener Stärke (selten 50, häufig 81),
Slot-Werte je Stufe fest (Wertsumme 2/3/6/8, je 2 Löcher), Schwerpunkt-
Person der neuen Karten beibehalten, bei `gebet` reihum verteilt; danach
die beiden Spalten je Person so getauscht, dass Löcher × Werte je Person
ausgeglichen sind.

| Stufe | ΔHeiligkeit | ΔWinrate |
|---|---:|---:|
| häufig | −0,65 | −1,1 % |
| selten | +0,17 | −0,1 % |
| episch | +0,92 | +1,9 % |
| einzigartig | +2,74 | +6,0 % |

Greedy/Greedy (1000 Partien, Seed 7): Startspieler 53,9 %, Partiedauer
Median 38 Bot-Züge. Personen (Seed 1): V 35,8 / G 34,3 / S 29,9 %.
**Offen:** Partiedauer weiter zu lang — Teil der Spieldesign-Überprüfung
(docs/SPIELDESIGN.md).

### Wort-Kraft (SPIELDESIGN V1/V2, 2026-11-30)

88 Karten tragen eine Fähigkeit aus ihrem Vers (EFFEKTE.md), 7 sind
Sofort-Reaktionen. Werte episch/einzigartig auf Summe 4/5 gesenkt — die
Stärke kommt aus der Fähigkeit. Greedy-Bot rechnet Sofort-Effekte
(Vergebung, Zuwendung) mit und wehrt mit Sofort-Schutz ab.

| Stufe | ΔWinrate je Karte |
|---|---:|
| häufig | −1,9 % |
| selten | −0,3 % |
| episch | +3,6 % |
| einzigartig | +5,8 % |

Fähigkeiten im Mittel: Vergebung +6,0 %, Umkehrung +5,2 %, Aufholen
+4,8 %, Segen +3,8 %, Schutz +2,0 %, Zuwendung +1,0 %; Johannes 3,16
(Befreiung) +3,0 %. Gebietserweiterung (−1,0 %) wird vom Greedy-Bot
unterschätzt.

Sieg 75 / Nachzieher +3, 1000 Partien, Seed 3: Dauer 21–29 Züge,
Startspieler 48,6–51,3 %, Personen 31–36 %, `gebet` 27–30 %.
Startdecks neu: Gebet 51,0 %, Glauben & Tun 47,5 %, Gemeinde 49,5 %.
