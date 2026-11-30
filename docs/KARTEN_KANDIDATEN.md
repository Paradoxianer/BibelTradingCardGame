# Kartenkandidaten — tun, lehre, glauben, gottesdienst (#2)

> **Ziel der Karten:** Kinder und Erwachsene sollen beim Spielen biblische
> Kernwahrheiten lernen. Jede Karte trägt deshalb eine zentrale Aussage der
> Bibel zu ihrer Kategorie — mit einem kurzen **Lernsatz** in eigenen Worten,
> den auch ein Kind versteht. Der eigentliche Bibeltext (`bible_text`) ist
> hier bewusst nicht ausformuliert: die Übersetzung ist Redaktionsarbeit
> (siehe Hinweis zum Urheberrecht unten).
>
> **Arbeitsliste** — Claude übernimmt sie in `base.json` und passt sie bei
> Bedarf selbst an (CLAUDE.md 3a).
> Die Stellen sind so gewählt, dass sie konfessionsübergreifend (Ev.
> Landeskirche, Freikirchen, Pfingstgemeinden, katholisch) als zentral gelten;
> wo Konfessionen unterschiedlich lehren (Taufe, Abendmahl), ist der Lernsatz
> bewusst so formuliert, dass er für alle stimmt.
>
> Stand 2026-10-14. Ersetzt die thematische Kandidatenliste vom 2026-08-12.
> **Umgesetzt 2026-11-30** (M1) — maßgeblich ist jetzt `data/sets/base.json`;
> einzelne Stellen und Personen-Schwerpunkte wurden beim Eintragen angepasst
> (SIMULATION_PHASE1B.md, Abschnitt M1).

## Bestand und Ziel

| Kategorie | heute | Vorschläge | danach |
|---|---|---|---|
| gebet | 66 | — | 66 |
| glauben | 13 | 13 | 26 |
| gottesdienst | 7 | 18 | 25 |
| tun | 0 | 25 | 25 |
| lehre | 0 | 25 | 25 |
| **gesamt (ohne Evil/Start)** | **86** | **81** | **167** |

Bereits vorhandene Bibelstellen sind ausgeschlossen (z. B. Johannes 3,14,
Römer 12,2, Jakobus 1,27, Psalm 150). `gebet` deckt das Thema Gebet schon
breit ab und bekommt keine neuen Karten.

**Spalte „Person":** Schwerpunkt für die Slot-Werte (V = Vater, S = Sohn,
G = Heiliger Geist). Sohn ist im Bestand am schwächsten vertreten (25 % der
Wertsumme, Vater 43 %) — deshalb viele S-Karten. IDs nach Kategorie
(`LE20xx`, `TU20xx`; glauben/gottesdienst setzen ihre Blöcke fort), siehe
KARTEN_SPEZIFIKATION §4 — eine Person-ID passt nicht zu Karten mit mehreren
Personen.

---

## lehre — Was die Bibel über Gott und uns sagt

*Lernziel:* die Grundwahrheiten des christlichen Glaubens, in der Reihenfolge
einer kleinen Glaubenslehre — von der Schöpfung bis zur neuen Welt.

| # | Kartenname | Bibelstelle | Was man lernt | Person |
|---|---|---|---|---|
| L1 | Gott schafft alles | 1. Mose 1,1 | Gott hat Himmel und Erde gemacht — alles beginnt bei ihm. | V |
| L2 | Nach Gottes Bild | 1. Mose 1,27 | Jeder Mensch ist nach Gottes Bild geschaffen und unendlich wertvoll. | V |
| L3 | Der eine Gott | 5. Mose 6,4–5 | Es gibt nur einen Gott — ihn sollen wir von ganzem Herzen lieben. | V |
| L4 | Vater, Sohn und Geist | Matthäus 28,19 | Gott ist einer und begegnet uns als Vater, Sohn und Heiliger Geist. | V S G |
| L5 | Gott ist Liebe | 1. Johannes 4,8 | Liebe ist Gottes innerstes Wesen. | V |
| L6 | Gottes Treue | Klagelieder 3,22–23 | Gottes Güte ist jeden Morgen neu — er gibt uns nie auf. | V |
| L7 | Nichts trennt uns | Römer 8,38–39 | Nichts auf der Welt kann uns von Gottes Liebe trennen. | V |
| L8 | Das wichtigste Gebot | Matthäus 22,37–40 | Gott lieben und den Nächsten wie dich selbst — das ist das Wichtigste. | V |
| L9 | Die Zehn Gebote | 2. Mose 20,1–17 | Gottes Gebote sind gute Regeln für ein Leben mit Gott und den Menschen. | V |
| L10 | Licht auf dem Weg | Psalm 119,105 | Gottes Wort zeigt den Weg wie eine Lampe im Dunkeln. | V |
| L11 | Gottes Wort | 2. Timotheus 3,16 | Die Bibel ist von Gott eingegeben und lehrt uns, gut zu leben. | G |
| L12 | Alle brauchen Gnade | Römer 3,23–24 | Alle Menschen tun Unrecht — und Gott schenkt ihnen durch Jesus Gerechtigkeit. | S |
| L13 | So sehr geliebt | Johannes 3,16 | Gott liebt die Welt so sehr, dass er seinen Sohn gab; wer glaubt, hat ewiges Leben. | S |
| L14 | Der Retter ist geboren | Lukas 2,11 | Gott wurde Mensch: Jesus, der Retter, ist geboren. | S |
| L15 | Für uns verwundet | Jesaja 53,5 | Jesus trug unsere Schuld, damit wir Frieden mit Gott haben. | S |
| L16 | Gestorben und auferstanden | 1. Korinther 15,3–4 | Jesus starb für unsere Sünden, wurde begraben und ist auferstanden. | S |
| L17 | Aus Gnade gerettet | Epheser 2,8–9 | Gerettet werden ist ein Geschenk Gottes — man kann es sich nicht verdienen. | S |
| L18 | Gott vergibt | 1. Johannes 1,9 | Wenn wir unsere Schuld bekennen, vergibt Gott uns. | S |
| L19 | Der Weg zum Vater | Johannes 14,6 | Jesus ist der Weg, die Wahrheit und das Leben. | S |
| L20 | Stärker als der Tod | Johannes 11,25 | Jesus ist die Auferstehung; wer an ihn glaubt, wird leben. | S |
| L21 | Jesus kommt wieder | Apostelgeschichte 1,11 | Jesus ist zum Vater gegangen und wird wiederkommen. | S |
| L22 | Der Beistand | Johannes 14,26 | Der Heilige Geist hilft uns, Jesus zu verstehen, und erinnert uns an sein Wort. | G |
| L23 | Frucht des Geistes | Galater 5,22–23 | Der Geist lässt in uns Liebe, Freude, Frieden, Geduld und Freundlichkeit wachsen. | G |
| L24 | Gaben des Geistes | 1. Korinther 12,4–7 | Jeder bekommt vom Heiligen Geist Gaben, um anderen zu helfen. ¹ | G |
| L25 | Alles wird neu | Offenbarung 21,4 | Bei Gott wird es kein Leid, keine Tränen und keinen Tod mehr geben. | V |

## tun — Glauben im Alltag leben

*Lernziel:* wie man ganz praktisch nach Gottes Willen lebt — zu Hause, mit
Freunden, mit Fremden und mit der Schöpfung.

| # | Kartenname | Bibelstelle | Was man lernt | Person |
|---|---|---|---|---|
| T1 | Die Goldene Regel | Matthäus 7,12 | Behandle andere so, wie du behandelt werden möchtest. | S |
| T2 | Der barmherzige Samariter | Lukas 10,33–37 | Mein Nächster ist jeder, der Hilfe braucht — auch ein Fremder. | S |
| T3 | Dem Geringsten | Matthäus 25,35–40 | Was wir Bedürftigen Gutes tun, tun wir für Jesus. | S |
| T4 | Siebzigmal siebenmal | Matthäus 18,21–22 | Vergeben hört nicht auf zu zählen. | S |
| T5 | Feinde lieben | Matthäus 5,44 | Liebe auch die, die dich nicht mögen, und bete für sie. | S |
| T6 | Frieden stiften | Matthäus 5,9 | Wer Streit schlichtet und Frieden bringt, ist ein Kind Gottes. | S |
| T7 | Dienen wie Jesus | Markus 10,43–45 | Wer groß sein will, soll anderen dienen — wie Jesus. | S |
| T8 | Die Füße waschen | Johannes 13,14–15 | Jesus zeigt: Sei dir nicht zu fein, anderen zu helfen. | S |
| T9 | Einer trage des anderen Last | Galater 6,2 | Helft einander, Schweres zu tragen. | S |
| T10 | Auch an andere denken | Philipper 2,3–4 | Denk nicht nur an dich, sondern auch an die anderen. | S |
| T11 | Haus auf dem Fels | Matthäus 7,24 | Wer Jesu Worte tut, baut sein Leben auf festen Grund. | S |
| T12 | Eltern ehren | 2. Mose 20,12 | Ehre deinen Vater und deine Mutter. | V |
| T13 | Die Wahrheit sagen | Epheser 4,25 | Lüge nicht, sondern sag die Wahrheit. | V |
| T14 | Hören und tun | Jakobus 1,22 | Gottes Wort nicht nur hören, sondern auch tun. | V |
| T15 | Glaube, der hilft | Jakobus 2,15–17 | Echter Glaube zeigt sich darin, dass man praktisch hilft. | V |
| T16 | Was Gott sich wünscht | Micha 6,8 | Gerecht handeln, barmherzig sein, demütig mit Gott gehen. | V |
| T17 | Fröhlich geben | 2. Korinther 9,7 | Gott freut sich über jeden, der gern teilt. | V |
| T18 | Gastfreundschaft | Hebräer 13,2 | Nimm Fremde freundlich auf. | V |
| T19 | Licht der Welt | Matthäus 5,16 | Lass dein gutes Tun leuchten, damit andere Gott sehen. | V |
| T20 | Böses mit Gutem überwinden | Römer 12,21 | Antworte auf Böses nicht mit Bösem, sondern mit Gutem. ² | V |
| T21 | Die Schöpfung bewahren | 1. Mose 2,15 | Gott hat uns die Erde anvertraut, damit wir sie pflegen. | V |
| T22 | Gutes nicht zurückhalten | Sprüche 3,27 | Wenn du helfen kannst, dann tu es. | V |
| T23 | Gute Worte | Epheser 4,29 | Sag Worte, die andere aufbauen und nicht verletzen. | G |
| T24 | Mitfreuen, mitweinen | Römer 12,15 | Freu dich mit den Fröhlichen und weine mit den Traurigen. | G |
| T25 | Dankbar sein | 1. Thessalonicher 5,18 | Danke Gott in allen Dingen. | G |

## glauben — Gott vertrauen (Ergänzung)

*Lernziel:* was Glauben bedeutet und wie Menschen in der Bibel Gott vertraut
haben — oft als Geschichte, die man Kindern erzählen kann. Der Bestand hat
bereits viele Karten zu Senfkorn und Bergeversetzen; hier fehlen vor allem
Vertrauen in Angst und Sorge und die großen Glaubensgeschichten.

| # | Kartenname | Bibelstelle | Was man lernt | Person |
|---|---|---|---|---|
| G1 | Was Glaube ist | Hebräer 11,1 | Glauben heißt, Gott zu vertrauen, auch wenn man ihn nicht sieht. | G |
| G2 | Von ganzem Herzen vertrauen | Sprüche 3,5–6 | Vertraue Gott mehr als deinem eigenen Verstand — er führt dich. | V |
| G3 | Der gute Hirte | Psalm 23,1–4 | Gott sorgt für mich wie ein Hirte für seine Schafe, auch im dunklen Tal. | V |
| G4 | Sorgen abgeben | 1. Petrus 5,7 | Du darfst alle Sorgen bei Gott abladen; er kümmert sich um dich. | V |
| G5 | Die Vögel des Himmels | Matthäus 6,26 | Gott versorgt die Vögel — und dich noch viel mehr. | S |
| G6 | Sei mutig | Josua 1,9 | Hab keine Angst — Gott ist bei dir, wohin du auch gehst. | V |
| G7 | Abraham zieht los | Hebräer 11,8 | Abraham vertraute Gott und ging los, ohne das Ziel zu kennen. | V |
| G8 | David und Goliat | 1. Samuel 17,45 | Mit Gott ist auch der Kleine stärker als ein Riese. | V |
| G9 | Daniel bei den Löwen | Daniel 6,23 ³ | Daniel hielt an Gott fest, und Gott beschützte ihn. | V |
| G10 | Petrus auf dem Wasser | Matthäus 14,29–31 | Schau auf Jesus, nicht auf die Wellen; er hält dich, wenn du zweifelst. | S |
| G11 | Glauben ohne Sehen | Johannes 20,29 | Glücklich ist, wer glaubt, auch ohne zu sehen. | S |
| G12 | Bekennen und glauben | Römer 10,9 | Wer Jesus als Herrn bekennt und an seine Auferstehung glaubt, wird gerettet. | S |
| G13 | Alles zum Guten | Römer 8,28 | Gott kann auch aus Schwerem Gutes machen für die, die ihn lieben. | G |

## gottesdienst — Gemeinsam Gott ehren (Ergänzung)

*Lernziel:* was im Gottesdienst und in der Gemeinde geschieht und warum —
Lob, Gottes Wort, Taufe, Abendmahl, Ruhetag, Gemeinschaft.

| # | Kartenname | Bibelstelle | Was man lernt | Person |
|---|---|---|---|---|
| D1 | Die erste Gemeinde | Apostelgeschichte 2,42 | Die ersten Christen hörten Gottes Wort, teilten, aßen zusammen und beteten. | G |
| D2 | Einander ermutigen | Hebräer 10,24–25 | Trefft euch weiter und macht einander Mut. | G |
| D3 | Mitten unter ihnen | Matthäus 18,20 | Wo Menschen in Jesu Namen zusammenkommen, ist er mitten unter ihnen. | S |
| D4 | Ein Leib, viele Glieder | 1. Korinther 12,27 | Alle Christen gehören zusammen wie die Teile eines Körpers. | G |
| D5 | Jesus wird getauft | Matthäus 3,16–17 | Bei Jesu Taufe sagt Gott: Das ist mein geliebter Sohn. | S |
| D6 | Das Abendmahl | Lukas 22,19–20 | Jesus teilt Brot und Wein und sagt: Tut dies zu meinem Gedächtnis. | S |
| D7 | Jesus im Gottesdienst | Lukas 4,16 | Auch Jesus ging regelmäßig zum Gottesdienst und las aus der Schrift. | S |
| D8 | Alle Völker loben Gott | Offenbarung 7,9–10 | Menschen aus allen Ländern und Sprachen loben Gott gemeinsam. | S |
| D9 | Der Ruhetag | 2. Mose 20,8–10 | Ein Tag in der Woche gehört Gott und der Ruhe. | V |
| D10 | Kommt, lasst uns anbeten | Psalm 95,6 | Wir beten Gott an, weil er uns gemacht hat. | V |
| D11 | Gottes Wort erklärt | Nehemia 8,8 | Im Gottesdienst wird Gottes Wort vorgelesen und erklärt. | V |
| D12 | Das ganze Leben | Römer 12,1 | Dein ganzes Leben kann ein Dienst für Gott sein. | V |
| D13 | Gott ist an diesem Ort | 1. Mose 28,16–17 | Gott ist da — auch wo wir es nicht erwarten. | V |
| D14 | Freude am Haus Gottes | Psalm 122,1 | Ich freue mich, wenn wir zusammen zu Gott gehen. | V |
| D15 | Singt Gott | Kolosser 3,16 | Singt Gott mit Liedern und Psalmen von Herzen. | G |
| D16 | In Geist und Wahrheit | Johannes 4,23–24 | Gott sucht Menschen, die ihn ehrlich und von Herzen anbeten. | G |
| D17 | Mit Gaben dienen | 1. Petrus 4,10 | Jeder hat Gaben bekommen, um damit anderen zu dienen. ¹ | G |
| D18 | Schön, wenn wir eins sind | Psalm 133,1 | Wie schön ist es, wenn Geschwister friedlich zusammenleben. | G |

---

## Hinweise

¹ **Kategorie „Gaben“:** Du hattest eine eigene Kategorie für das Wirken des
Heiligen Geistes angekündigt. L22–L24 und D17 wären dafür die natürlichen
Kandidaten. Eine neue Kategorie ist eine Regeländerung (Kategorie-Enum,
Kategorie-Farbe, Deckbau-Filter) und läuft deshalb erst übers Regelwerk.

² **Spielmotto:** Römer 12,21 ist das Leitmotiv des ganzen Spiels
(REGELWERK §1) — eine Karte damit verbindet Mechanik und Botschaft.

³ **Versnummerierung:** Daniel 6 ist in manchen Übersetzungen um einen Vers
verschoben (6,22 statt 6,23). Beim Eintragen mit der gewählten Übersetzung
abgleichen.

**Urheberrecht beim Bibeltext:** Neuere Übersetzungen (z. B. Lutherbibel
2017, Elberfelder 2006, Hoffnung für alle) sind urheberrechtlich geschützt;
für ein veröffentlichtes Spiel braucht es dafür eine Lizenz. Gemeinfrei sind
z. B. Luther 1912 und Elberfelder 1905 — sprachlich aber alt für Kinder.
Alternative: Bibeltext in eigenen Worten nacherzählen und die Stelle angeben.

**Entscheidung (2026-10-15): vorerst Menge-Bibel.** Gemeinfrei ist nur die
Fassung von **1939** (letzter von Hermann Menge selbst bearbeiteter Text,
† 1939). Die späteren Revisionen der Deutschen Bibelgesellschaft (1994, 2020)
sind geschützt und dürfen nicht verwendet werden. Verlässliche maschinenlesbare
Quelle: SWORD-Modul `GerMenge` (CrossWire, Lizenz Public Domain). Die
bestehenden Karten in `base.json` stammen aus gemischten Übersetzungen (u. a.
NGÜ, erkennbar an ´…`-Markierungen) und müssen vor einer Veröffentlichung
ebenfalls auf Menge 1939 umgestellt werden.

**Kategorie-Balance:** Nach diesen 81 Karten wäre `gebet` mit 66 von 167
Karten (40 %) immer noch die größte Kategorie. Ob das unter den Zielwert von
35 % des Punktebeitrags reicht, zeigt erst der Simulator nach dem Eintragen.
Falls nicht, wären Optionen: weitere Karten in den anderen Kategorien oder
bei `gebet` doppelte Themen zusammenlegen (z. B. zweimal „Gebet um Heilung“,
zweimal 1. Timotheus 2,1).

## Weiteres Vorgehen

1. Claude trifft die Auswahl selbst (CLAUDE.md 3a); eigene Wünsche können
   jederzeit ergänzt werden. Übersetzung: Menge 1939 (s. o.).
2. Ich trage die Karten in Batches in `data/sets/base.json` ein — Slot-Werte
   nach Person-Schwerpunkt und Personen-Bilanz.
3. Nach jedem Batch Simulator-Check (`kategorieAnteile`, `personAnteile`)
   gegen den Zielwert < 35 %.
