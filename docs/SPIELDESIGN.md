# Spieldesign-Überprüfung — fesselnd spielen, Wahrheiten verstehen

> Stand 2026-11-30. Anlass: Rückmeldung nach dem ersten Durchspielen —
> „zu wenig Aktion“, „Kampfstärke soll zum Bibelvers passen“, „Spalten-
> Strategie macht Seltenheit egal“, „alles in den md-Dateien grundlegend
> hinterfragen“. Dieses Dokument ist ein **Vorschlag zur Entscheidung**;
> was angenommen wird, wandert danach ins REGELWERK.

## 1. Ziel

Ein Spiel, das man **nochmal spielen will** und nach dem man **einen Satz
aus der Bibel besser versteht** als vorher. Beides muss aus derselben
Spielhandlung kommen — nicht Spiel hier, Bibeltext dort.

## 2. Diagnose — was heute nicht trägt

| # | Befund | Beleg |
|---|---|---|
| D1 | **Die Kernentscheidung ist dünn.** Je Zug: eine von ~5 Karten auf eines von 3 Feldern. Die Vorschau zeigt das Ergebnis — der Zug wird zur Rechenaufgabe mit einer besten Lösung, ohne Spannung. | Greedy-Bot (nimmt einfach das beste Vorschau-Ergebnis) ist der stärkste Bot. |
| D2 | **Nichts Unerwartetes.** Das Effektsystem (EFFEKTE.md, 8 Typen) ist fertig, aber **keine einzige Karte** nutzt es. Sofort-Reaktionen sind geregelt, aber keine Karte ist `sofort`. Einzige Interaktion: Evil legen. | `base.json`: `effekt: null` bei allen 187 Karten |
| D3 | **Der Bibelvers ist Dekoration.** Ob eine Karte stark ist, hängt nur an Zahlen und Lochpositionen — nicht daran, was der Vers sagt. Man kann gewinnen, ohne einen Vers je zu lesen. | Lernforschung: Inhalt wirkt, wenn er *in* die Spielmechanik eingebaut ist („intrinsic integration“, Habgood & Ainsworth 2011; bestätigt in einer neueren Übersichtsarbeit zu Lernhilfen in Spielen, [Rahimi et al.](https://www.cs.cmu.edu/afs/cs.cmu.edu/Web/People/bmclaren/pubs/RahimiEtAl-MaximizeLearningAndFun-ISLS26.pdf)) |
| D4 | **Spalten-Strategie.** Ein Deck, dessen Karten Löcher und Werte in denselben Spalten haben (z. B. nur die linken drei), stapelt Punkte sehr effizient — auch aus häufigen Karten. Das ist echte Tiefe beim Deckbau, macht aber Seltenheit und Vers fast egal, wenn Stärke *nur* aus Zahlen kommt. | Wertung §6: Punkte = Loch über Wert in derselben Spalte |
| D5 | **Seltenheit = Stärke ist jetzt umgesetzt, aber nur als größere Zahlen** (Wertsumme 2/3/6/8). Mächtig, aber langweilig: eine einzigartige Karte *fühlt* sich nicht anders an, sie zählt nur mehr. | KARTEN_SPEZIFIKATION §7 |
| D6 | **Zu lang, und Vorsprung rollt.** Die Auslage wird jede Runde erneut gewertet (Motor) — wer vorne liegt, baut den Vorsprung aus. Es gibt keinen Weg zurück außer Evil. Partien dauern im Simulator 38 Bot-Züge (Ziel 15–25). | SIMULATION_PHASE1B.md |
| D7 | **Lesbarkeit.** Was gerade zählt, war kaum zu sehen. | behoben: Ring + Plakette je zählender Spalte |

## 3. Leitlinien aus der Spielforschung

1. **Bedeutsame Entscheidungen** (Sid Meier: ein Spiel ist eine Folge
   interessanter Entscheidungen): Jeder Zug braucht mindestens zwei
   Optionen, die beide gut sind — aus verschiedenen Gründen (jetzt Punkte
   vs. später Wirkung vs. Schutz).
2. **Überraschung mit Gegenspiel:** Unerwartetes macht Spaß, wenn man es
   ahnen und sich darauf einstellen kann. Darum: Sofort-Karten sind auf der
   Rückseite erkennbar (wie die Löcher, REGELWERK D9) — man weiß, *dass*
   etwas kommen kann, nicht *was*.
3. **Kompetenz, Autonomie, Verbundenheit** (Selbstbestimmungstheorie, auf
   Spiele übertragen von Ryan, Rigby & Przybylski 2006): spürbar besser
   werden (Deckbau-Strategien entdecken), eigene Wege wählen, gemeinsam
   spielen.
4. **Inhalt = Mechanik** (D3): Was ein Vers *sagt*, ist, was die Karte
   *tut*. Wer die Karte gut spielt, hat den Vers verstanden.
5. **Aufholen ermöglichen, ohne Führung zu bestrafen:** Aufholmechaniken
   halten Zurückliegende im Spiel; sie dürfen den Führenden nicht
   entwerten.
6. **Kurz für Kinder:** 15–20 Minuten je Partie, 12–16 eigene Züge.

## 4. Vorschläge

### V1 — Wort-Kraft: Fähigkeiten aus dem Vers (Kern des Umbaus)

Seltenheit bestimmt **die Kraft der Fähigkeit**, die Fähigkeit kommt **aus
dem Vers**:

| Stufe | Werte | Fähigkeit |
|---|---|---|
| häufig | einfache Werte | keine — solide Bausteine |
| selten | einfache Werte | kleine Fähigkeit (z. B. 1 Karte ziehen) |
| episch | gute Werte | starke Fähigkeit oder Sofort-Reaktion |
| einzigartig | gute Werte | spielverändernde Fähigkeit, max. 1× im Deck |

Damit wird D3 und D5 gelöst und D4 entschärft: Fähigkeiten hängen nicht an
Spalten — ein Spalten-Deck aus häufigen Karten bleibt eine gute Strategie,
aber Fähigkeiten sind ein zweiter, gleichwertiger Weg zum Sieg.

Beispiele (vorhandene Effekttypen aus EFFEKTE.md, *neu* markiert):

| Karte | Vers sagt | Karte tut |
|---|---|---|
| Böses mit Gutem überwinden (Röm 12,21) | Böses mit Gutem beantworten | `umkehrung`: schwarze Werte darunter zählen **+1** statt −1 |
| Siebzigmal siebenmal (Mt 18,22) | Vergebung hört nicht auf | *neu* `vergebung`: eine Evil-Karte von einem eigenen Feld entfernen |
| Gott vergibt (1 Joh 1,9) | Bekennen — Gott vergibt | **Sofort:** Evil-Angriff abwehren (`schutz`) |
| Daniel bei den Löwen (Dan 6,23) | Gott schützt | `schutz` auf diesem Feld |
| David und Goliat (1 Sam 17,45) | Der Kleine siegt mit Gott | *neu* `aufholen`: liegst du zurück, +3 je Wertung |
| Die Vögel des Himmels (Mt 6,26) | Gott versorgt | `zuwendung`: 1 Karte ziehen |
| Das Vaterunser (Mt 6,9) | So beten wir | `suche`: eine Gebetskarte aus dem Deck nehmen |
| Gaben des Geistes (1 Kor 12,4) | Gaben für andere | `gebietserweiterung`: ein 4. Feld |
| Mitten unter ihnen (Mt 18,20) | Jesus ist da, wo wir zusammen sind | `globale_aura`: +1 je Wertung |
| So sehr geliebt (Joh 3,16) | Gott gibt alles | *neu*: „Alle sind Sünder“ zählt nicht mehr — auf allen eigenen Feldern |
| Gestorben und auferstanden (1 Kor 15,3) | Tod besiegt | *neu*: eine verdeckte Karte eines Stapels nach oben holen (Auferstehung) |

**Lern-Moment:** Löst eine Fähigkeit aus, erscheint ihr Lernsatz groß für
zwei Sekunden („Wenn wir unsere Schuld bekennen, vergibt Gott uns.“).
Gelernt wird im Moment der Wirkung, nicht beim Lesen der Karte.

### V2 — Sofort-Karten für echte Überraschungen

~10 % der Karten (Schutz-, Vergebungs-, Rettungsverse) werden `sofort`. Sie
sind auf der Rückseite mit einem kleinen Schild erkennbar (D9-Logik): Der
Angreifer *sieht*, dass der Gegner sich wehren könnte, und muss abwägen.

### V3 — Kürzere Partien

Per Simulator-Reihe die Kombination aus Start-Heiligkeit, Siegschwelle und
Handgröße suchen, die 12–16 eigene Züge ergibt (Vorschlag zum Testen:
Sieg bei 75 statt 100). Dann Playtest in Minuten.

### V4 — Aufholen: „Gnade“ (gemessen: als Regel wirkungslos → über `aufholen`-Karten gelöst, REGELWERK §7a)

Liegt ein Spieler ≥ 20 Heiligkeit zurück, zieht er eine Karte mehr. Thema:
Gnade gilt gerade dem, der zurückliegt. Führende verlieren nichts.

### V5 — Spalten-Strategie sichtbar machen statt verbieten (umgesetzt)

**Gemessen** (`tools/simulator/bin/spaltendeck.dart`, 400 Partien gegen
Zufallsdecks): nur häufige Karten auf V1/V2/S1 abgestimmt → **25 %**
Siegquote; nur seltene Karten, gleich abgestimmt → **59 %**. Die
Abstimmung bringt also echte Stärke, ersetzt aber keine guten Karten — keine
Gefahr für das Spiel. Umgesetzt: Spalten-Profil im Deckbau (Löcher hell,
Werte kräftig je Spalte).

Sie ist gute Tiefe (Kompetenz, Leitlinie 3). Deshalb: im Deckbau ein
kleines **Spalten-Profil** des Decks (wie viele Löcher/Werte je Spalte) —
Spieler entdecken die Strategie selbst. Im Simulator ein **Spalten-Bot**,
der prüft, dass sie nicht alles andere schlägt.

### V6 — Sammlung und Booster (umgesetzt, docs/SAMMLUNG.md)

Zufälliger einfacher Start-Kartensatz, Packs nach Siegen gegen den Computer
(jeder Sieg: normales Pack, jeder 10.: seltenes, jeder 100.: episches),
doppelte Karten bleiben. Logik deterministisch in der Engine, damit sie
später der Server ausführen kann.

## 5. Was die übrigen Dokumente betrifft

| Dokument | Hinterfragt | Vorschlag |
|---|---|---|
| REGELWERK §1 | Sieg 100 / Start 30 | per V3 neu messen |
| REGELWERK §5 | 1 Karte je Zug | bleibt — Fähigkeiten bringen die Tiefe |
| REGELWERK D4 | Sofort-Karten | jetzt wirklich mit Karten füllen (V2) |
| REGELWERK D5 | kein Evil in Runde 1 | bleibt (Schonzeit fürs Lernen) |
| EFFEKTE.md | 8 Typen, ungenutzt | nutzen; 3–4 neue Typen (`vergebung`, `aufholen`, …) |
| ROADMAP „keine Effekt-Engine auf Vorrat“ | | erledigt sich: Effekte kommen mit konkreten Karten |
| KARTEN_SPEZIFIKATION §7 | Seltenheit = nur Zahlen | Seltenheit = Kraft der Fähigkeit (V1) |

## 6. Reihenfolge

1. V3 messen (schnell, beeinflusst alle Zahlen)
2. V1 + V2: Fähigkeiten für die ~36 seltensten Karten, Sofort-Karten,
   Lern-Moment — mit Simulator-Prüfung je Effekt
3. V4, V5
4. V6 Sammlung und Booster
