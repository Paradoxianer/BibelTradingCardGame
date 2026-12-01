# Kartenstärke — Marginal-Contribution-Analyse

> Erzeugt mit `tools/simulator/bin/kartenstaerke.dart` gegen `data/sets/base.json` (187 Karten). 200 gepaarte Stichproben je Karte, GreedyBot beidseits, Startseed 1.

**Methodik:** Für jede Ressourcenkarte wird ein zufälliges Deck ohne sie gebaut ("ohne"), plus eine Variante mit ihr auf einem zufälligen Ressourcenslot statt einer anderen Karte ("mit") — sonst identisch. Beide Varianten spielen mit demselben Folge-Seed gegen dasselbe feste Referenzdeck (gepaarter Vergleich, reduziert Rauschen). `deltaHeiligkeit`/`deltaWinrate` = Schnitt(mit) − Schnitt(ohne) über alle Stichproben.

**Wichtige Einschränkung — nicht wirklich "wasserdicht":** Das ist eine Näherung mit einer bestimmten Bot-Heuristik (GreedyBot), einem festen Referenzdeck und begrenzter Stichprobenzahl. Kartenstärke in diesem Spiel ist zudem strukturell kontextabhängig (Loch-Ketten, siehe SIMULATION_PHASE1B.md „Slot-Spezialisierung") — eine Karte ist nur so viel wert, wie das Deck sie auch sichtbar macht. Für absolute Präzision bräuchte es eine erschöpfende Analyse aller Deck-Kombinationen, was praktisch nicht machbar ist. Als *relativer* Vergleich zwischen Karten ist es trotzdem aussagekräftiger als reines Rohwert-Aufsummieren.

**Seltenheit = Stärke (KARTEN_SPEZIFIKATION §7):** Diese Zahlen prüfen, dass seltenere Karten im Mittel stärker sind und keine Karte innerhalb ihrer Stufe aus dem Rahmen fällt.

`vermutlich signifikant` ist eine grobe Heuristik (Mittelwert > 2 Standardfehler von 0), kein echter statistischer Test — bei kleinen Stichproben sind auch als "signifikant" markierte Werte mit Vorsicht zu lesen.

## Ranking (stärkste zuerst)

| Karte | Kategorie | Δ Heiligkeit | Streuung (σ) | Δ Winrate | vermutlich signifikant |
|---|---|---:|---:|---:|---:|
| BASE-GD1211 (Jesus wird getauft) | gottesdienst | +3.34 | 8.66 | +10.0% | ja |
| BASE-RG1106 (Glauben versetzt Berge) | glauben | +3.21 | 7.62 | +6.0% | ja |
| BASE-LE2016 (Gestorben und auferstanden) | lehre | +3.12 | 7.42 | +11.5% | ja |
| BASE-LE2020 (Stärker als der Tod) | lehre | +3.08 | 8.04 | +9.0% | ja |
| BASE-LE2017 (Aus Gnade gerettet) | lehre | +2.88 | 7.36 | +7.5% | ja |
| BASE-LE2025 (Alles wird neu) | lehre | +2.75 | 6.62 | +8.5% | ja |
| BASE-LE2015 (Für uns verwundet) | lehre | +2.73 | 6.37 | +6.5% | ja |
| BASE-LE2005 (Gott ist Liebe) | lehre | +2.46 | 6.44 | +8.5% | ja |
| BASE-LE2022 (Der Beistand) | lehre | +2.25 | 9.28 | +5.5% | ja |
| BASE-LE2018 (Gott vergibt) | lehre | +2.13 | 8.41 | +4.5% | ja |
| BASE-RG1121 (David und Goliat) | glauben | +2.10 | 6.13 | +6.0% | ja |
| BASE-LE2004 (Vater, Sohn und Geist) | lehre | +2.06 | 6.09 | +5.5% | ja |
| BASE-TU2004 (Siebzigmal siebenmal) | tun | +2.01 | 6.23 | +6.5% | ja |
| BASE-TU2020 (Böses mit Gutem überwinden) | tun | +1.94 | 5.50 | +3.5% | ja |
| BASE-RG1126 (Alles zum Guten) | glauben | +1.92 | 7.12 | +5.5% | ja |
| BASE-RG0143 (Petrus betet für Tabita) | gebet | +1.83 | 6.62 | +6.5% | ja |
| BASE-GD1207 (Die erste Gemeinde) | gottesdienst | +1.81 | 6.22 | +4.5% | ja |
| BASE-RG0150 (Das Vaterunser) | gebet | +1.77 | 6.32 | +3.0% | ja |
| BASE-LE2012 (Alle brauchen Gnade) | lehre | +1.77 | 6.02 | +5.5% | ja |
| BASE-RG0120 (Gebet in Not) | gebet | +1.72 | 8.95 | +4.0% | ja |
| BASE-RG0119 (Gesetz und Gebet) | gebet | +1.68 | 6.36 | +3.0% | ja |
| BASE-RG0133 (Immer beten) | gebet | +1.67 | 5.90 | +5.5% | ja |
| BASE-LE2013 (So sehr geliebt) | lehre | +1.67 | 6.88 | +3.0% | ja |
| BASE-LE2007 (Nichts trennt uns) | lehre | +1.65 | 9.08 | +1.5% | ja |
| BASE-TU2001 (Die Goldene Regel) | tun | +1.59 | 6.12 | +5.5% | ja |
| BASE-TU2021 (Die Schöpfung bewahren) | tun | +1.56 | 7.09 | +0.5% | ja |
| BASE-RG0166 (Bete Gott an) | gebet | +1.52 | 6.61 | +2.0% | ja |
| BASE-RG0142 (Gebet um Heiligen Geist) | gebet | +1.41 | 5.91 | +3.0% | ja |
| BASE-LE2014 (Der Retter ist geboren) | lehre | +1.29 | 5.21 | +5.5% | ja |
| BASE-RG1105 (Glaube wie ein Senfkorn) | glauben | +1.26 | 4.73 | +1.0% | ja |
| BASE-LE2009 (Die Zehn Gebote) | lehre | +1.19 | 5.72 | +5.5% | ja |
| BASE-GD1221 (Singt Gott) | gottesdienst | +1.16 | 6.43 | +3.0% | ja |
| BASE-GD1218 (Das ganze Leben) | gottesdienst | +1.15 | 5.50 | +4.0% | ja |
| BASE-LE2010 (Licht auf dem Weg) | lehre | +1.08 | 6.94 | +0.5% | ja |
| BASE-TU2005 (Feinde lieben) | tun | +1.07 | 8.01 | +3.5% | nein |
| BASE-RG1116 (Der gute Hirte) | glauben | +1.07 | 6.40 | +2.0% | ja |
| BASE-RG0137 (Jesus betet für Dich) | gebet | +1.05 | 7.68 | +4.5% | nein |
| BASE-RG0125 (Ehre, die Gott zusteht) | gebet | +1.03 | 6.72 | +2.5% | ja |
| BASE-TU2018 (Gastfreundschaft) | tun | +1.01 | 5.92 | +5.0% | ja |
| BASE-RG0140 (Gebet um Entscheidung) | gebet | +0.99 | 5.90 | +3.0% | ja |
| BASE-LE2023 (Frucht des Geistes) | lehre | +0.98 | 5.27 | +2.5% | ja |
| BASE-TU2023 (Gute Worte) | tun | +0.96 | 5.35 | +2.0% | ja |
| BASE-TU2022 (Gutes nicht zurückhalten) | tun | +0.95 | 6.64 | +3.5% | ja |
| BASE-LE2002 (Nach Gottes Bild) | lehre | +0.90 | 4.89 | +2.5% | ja |
| BASE-RG1125 (Bekennen und glauben) | glauben | +0.89 | 5.39 | +3.0% | ja |
| BASE-TU2012 (Eltern ehren) | tun | +0.78 | 4.53 | +1.5% | ja |
| BASE-GD1215 (Der Ruhetag) | gottesdienst | +0.78 | 8.13 | +0.0% | nein |
| BASE-RG0159 (Gebet für die Regierung) | gebet | +0.76 | 5.11 | +1.0% | ja |
| BASE-RG1123 (Petrus auf dem Wasser) | glauben | +0.71 | 8.97 | -0.5% | nein |
| BASE-LE2019 (Der Weg zum Vater) | lehre | +0.63 | 6.67 | +5.0% | nein |
| BASE-RG0151 (Sprachengebet) | gebet | +0.62 | 5.80 | +1.5% | nein |
| BASE-LE2003 (Der eine Gott) | lehre | +0.58 | 5.94 | +0.0% | nein |
| BASE-RG0144 (Vision beim Gebet) | gebet | +0.58 | 6.45 | -0.5% | nein |
| BASE-GD1206 (Gott loben) | gottesdienst | +0.58 | 4.92 | -0.5% | nein |
| BASE-LE2011 (Gottes Wort) | lehre | +0.49 | 7.01 | +3.0% | nein |
| BASE-GD1224 (Schön, wenn wir eins sind) | gottesdienst | +0.47 | 6.64 | +1.5% | nein |
| BASE-GD1209 (Mitten unter ihnen) | gottesdienst | +0.45 | 5.85 | +2.0% | nein |
| BASE-GD0102 (Prophetisches Reden) | gottesdienst | +0.43 | 3.68 | -1.5% | nein |
| BASE-TU2006 (Frieden stiften) | tun | +0.43 | 7.67 | -2.0% | nein |
| BASE-LE2021 (Jesus kommt wieder) | lehre | +0.43 | 6.59 | -0.5% | nein |
| BASE-RG1113 (Glauben bringt Ewiges Leben) | glauben | +0.41 | 6.02 | -1.5% | nein |
| BASE-RG1108 (Habt Glauben) | glauben | +0.36 | 6.08 | +0.0% | nein |
| BASE-TU2002 (Der barmherzige Samariter) | tun | +0.35 | 7.71 | +2.0% | nein |
| BASE-RG0114 (Reue) | gebet | +0.34 | 5.36 | -0.5% | nein |
| BASE-TU2015 (Glaube, der hilft) | tun | +0.24 | 5.18 | -2.0% | nein |
| BASE-RG0164 (Gebet eines Gerechten) | gebet | +0.24 | 5.94 | +1.5% | nein |
| BASE-RG0115 (Demütiges Gebet) | gebet | +0.23 | 5.49 | +0.0% | nein |
| BASE-RG0162 (Kraft durch Gebet) | gebet | +0.20 | 6.93 | +0.0% | nein |
| BASE-RG0141 (Gebet der Geistlichen Leiter) | gebet | +0.18 | 6.59 | +0.0% | nein |
| BASE-RG1118 (Die Vögel des Himmels) | glauben | +0.17 | 6.21 | -1.0% | nein |
| BASE-RG1103 (Durch Glaube Vergebung) | glauben | +0.15 | 5.48 | -3.0% | nein |
| BASE-RG0148 (Der Geist betet für uns) | gebet | +0.15 | 8.31 | -1.5% | nein |
| BASE-RG1117 (Sorgen abgeben) | glauben | +0.14 | 5.47 | -1.5% | nein |
| BASE-TU2008 (Die Füße waschen) | tun | +0.13 | 5.05 | -1.0% | nein |
| BASE-RG0108 (Zu Gott schreien) | gebet | +0.12 | 5.48 | +0.5% | nein |
| BASE-RG0145 (Aussendung mit Gebet) | gebet | +0.10 | 7.21 | -0.5% | nein |
| BASE-GD1210 (Ein Leib, viele Glieder) | gottesdienst | +0.10 | 6.03 | -2.0% | nein |
| BASE-RG1119 (Sei mutig) | glauben | +0.09 | 6.67 | -1.0% | nein |
| BASE-LE2008 (Das wichtigste Gebot) | lehre | +0.07 | 6.41 | -0.5% | nein |
| BASE-RG1115 (Von ganzem Herzen vertrauen) | glauben | +0.02 | 5.36 | +0.0% | nein |
| BASE-RG1107 (Kleinglaube) | glauben | +0.02 | 5.85 | +0.5% | nein |
| BASE-GD1204 (Ein reines Herz) | gottesdienst | -0.03 | 7.01 | -2.5% | nein |
| BASE-RG1109 (Dem Glauben folgen Zeichen) | glauben | -0.03 | 6.87 | -1.5% | nein |
| BASE-TU2024 (Mitfreuen, mitweinen) | tun | -0.03 | 8.36 | +0.0% | nein |
| BASE-RG0138 (Jesus betet für Einheit) | gebet | -0.10 | 5.58 | +0.5% | nein |
| BASE-RG0154 (Gebet für Wachstum) | gebet | -0.10 | 5.07 | -1.5% | nein |
| BASE-RG1102 (Glauben durch Sehen) | glauben | -0.15 | 5.40 | +1.0% | nein |
| BASE-TU2003 (Dem Geringsten) | tun | -0.16 | 5.46 | -1.0% | nein |
| BASE-RG1122 (Daniel bei den Löwen) | glauben | -0.17 | 5.77 | +0.0% | nein |
| BASE-TU2011 (Haus auf dem Fels) | tun | -0.22 | 5.10 | -1.5% | nein |
| BASE-RG0156 (Gebet um Verstehen) | gebet | -0.23 | 6.39 | -2.5% | nein |
| BASE-RG0139 (Anhaltendes Gebet) | gebet | -0.29 | 5.82 | -5.0% | nein |
| BASE-RG0126 (Gebet voll Freude) | gebet | -0.30 | 5.23 | -2.0% | nein |
| BASE-LE2024 (Gaben des Geistes) | lehre | -0.33 | 4.82 | -1.0% | nein |
| BASE-RG0106 (Götzen nicht anbeten) | gebet | -0.37 | 5.44 | -2.5% | nein |
| BASE-GD1220 (Freude am Haus Gottes) | gottesdienst | -0.41 | 6.69 | +2.0% | nein |
| BASE-RG0165 (Gebet in Kraft des Heiligen Geistes) | gebet | -0.46 | 6.29 | -1.0% | nein |
| BASE-GD1223 (Mit Gaben dienen) | gottesdienst | -0.47 | 6.28 | -2.5% | nein |
| BASE-GD1217 (Gottes Wort erklärt) | gottesdienst | -0.47 | 6.57 | -4.0% | nein |
| BASE-GD1212 (Das Abendmahl) | gottesdienst | -0.47 | 5.44 | -0.5% | nein |
| BASE-RG0127 (Gebet gibt Kraft) | gebet | -0.48 | 5.52 | -0.5% | nein |
| BASE-TU2010 (Auch an andere denken) | tun | -0.53 | 4.93 | -1.5% | nein |
| BASE-LE2006 (Gottes Treue) | lehre | -0.56 | 7.28 | +0.5% | nein |
| BASE-TU2017 (Fröhlich geben) | tun | -0.56 | 4.67 | -2.0% | nein |
| BASE-RG0132 (Gott mit Gebet und Fasten dienen) | gebet | -0.57 | 6.20 | -3.0% | nein |
| BASE-GD1202 (Waisen besuchen) | gottesdienst | -0.58 | 5.59 | -1.5% | nein |
| BASE-GD1214 (Alle Völker loben Gott) | gottesdienst | -0.60 | 6.22 | -1.0% | nein |
| BASE-TU2007 (Dienen wie Jesus) | tun | -0.61 | 5.44 | -3.5% | nein |
| BASE-TU2009 (Einer trage des anderen Last) | tun | -0.63 | 4.62 | -1.0% | nein |
| BASE-GD1219 (Gott ist an diesem Ort) | gottesdienst | -0.63 | 6.71 | -1.5% | nein |
| BASE-RG0135 (Keine Versuchung) | gebet | -0.63 | 4.76 | -3.5% | nein |
| BASE-RG0105 (Gott allein) | gebet | -0.63 | 6.32 | -2.0% | nein |
| BASE-GD1213 (Jesus im Gottesdienst) | gottesdienst | -0.66 | 5.17 | +0.5% | nein |
| BASE-RG0160 (Gebet der Witwen) | gebet | -0.70 | 4.27 | -1.5% | ja |
| BASE-TU2013 (Die Wahrheit sagen) | tun | -0.70 | 5.44 | -0.5% | nein |
| BASE-GD1222 (In Geist und Wahrheit) | gottesdienst | -0.73 | 4.92 | -3.5% | ja |
| BASE-RG0129 (Gott will erhören) | gebet | -0.74 | 5.86 | -3.5% | nein |
| BASE-TU2016 (Was Gott sich wünscht) | tun | -0.76 | 5.65 | -1.5% | nein |
| BASE-RG0116 (Gemeinsam fasten und beten) | gebet | -0.76 | 3.86 | +1.5% | ja |
| BASE-GD1216 (Kommt, lasst uns anbeten) | gottesdienst | -0.76 | 7.70 | +1.5% | nein |
| BASE-RG0157 (Gebet - Ausdauer, Dankbarkeit, Wachsamkeit) | gebet | -0.78 | 5.22 | +0.0% | ja |
| BASE-RG1120 (Abraham zieht los) | glauben | -0.84 | 3.59 | -2.5% | ja |
| BASE-TU2025 (Dankbar sein) | tun | -0.84 | 5.36 | -2.5% | ja |
| BASE-RG0124 (Unaufhörliches Gebet) | gebet | -0.84 | 4.88 | -1.5% | ja |
| BASE-GD1208 (Einander ermutigen) | gottesdienst | -0.88 | 5.75 | -1.0% | ja |
| BASE-RG0152 (Gebet in Sprachen und mit Verstand) | gebet | -0.89 | 6.51 | +0.0% | nein |
| BASE-TU2014 (Hören und tun) | tun | -0.90 | 4.74 | -3.5% | ja |
| BASE-RG0123 (Ausdauerndes Gebet) | gebet | -0.92 | 5.56 | -3.5% | ja |
| BASE-RG0104 (Gebet im Verborgenen) | gebet | -0.92 | 5.61 | -2.0% | ja |
| BASE-RG0155 (Der Geist betet zum Vater) | gebet | -0.93 | 5.64 | -4.0% | ja |
| BASE-GD1205 (Erneuertes Denken) | gottesdienst | -0.95 | 5.94 | -3.0% | ja |
| BASE-RG0113 (Not vor Gott bringen) | gebet | -0.96 | 4.48 | -5.0% | ja |
| BASE-RG0134 (Beten ohne Nachlass) | gebet | -0.99 | 5.99 | -0.5% | ja |
| BASE-RG1114 (Was Glaube ist) | glauben | -1.04 | 5.91 | -3.0% | ja |
| BASE-RG0136 (Anbetung voller Freude) | gebet | -1.08 | 5.31 | -1.5% | ja |
| BASE-RG0130 (Wachen und beten) | gebet | -1.09 | 5.17 | -2.5% | ja |
| BASE-RG0161 (Gebet bei Tag und Nacht) | gebet | -1.11 | 4.40 | -1.5% | ja |
| BASE-RG0111 (Herr über alles) | gebet | -1.13 | 6.24 | -5.0% | ja |
| BASE-LE2001 (Gott schafft alles) | lehre | -1.14 | 4.96 | -2.5% | ja |
| BASE-RG1101 (Gerecht durch Glauben) | glauben | -1.14 | 5.10 | -3.5% | ja |
| BASE-RG0149 (Dein Gebet für andere) | gebet | -1.15 | 5.89 | -0.5% | ja |
| BASE-RG0107 (Gebet nicht auslassen) | gebet | -1.15 | 6.06 | -2.5% | ja |
| BASE-TU2019 (Licht der Welt) | tun | -1.19 | 5.96 | -1.5% | ja |
| BASE-RG1110 (Gebet: Glauben stärken) | glauben | -1.20 | 6.51 | -7.5% | ja |
| BASE-GD1201 (Gott dienen) | gottesdienst | -1.20 | 5.10 | -3.5% | ja |
| BASE-RG0131 (Gebet und vergeben) | gebet | -1.22 | 5.30 | -5.0% | ja |
| BASE-RG0121 (Gott in Heiligkeit) | gebet | -1.23 | 4.12 | -2.0% | ja |
| BASE-RG0117 (Weinendes Gebet) | gebet | -1.23 | 4.16 | -2.5% | ja |
| BASE-RG0153 (Gebet weil Du gesegnet bist) | gebet | -1.25 | 6.15 | -2.5% | ja |
| BASE-RG1112 (Macht Gottes Kinder) | glauben | -1.29 | 5.77 | -2.5% | ja |
| BASE-RG0103 (Ungeheucheltes Gebet) | gebet | -1.30 | 6.15 | -4.5% | ja |
| BASE-RG0110 (Gott antwortet) | gebet | -1.31 | 5.66 | -2.0% | ja |
| BASE-RG0128 (Wohlüberlegtes Gebet) | gebet | -1.41 | 5.39 | -3.0% | ja |
| BASE-RG1124 (Glauben ohne Sehen) | glauben | -1.41 | 6.81 | -2.0% | ja |
| BASE-RG0163 (Gebet um Heilung) | gebet | -1.44 | 4.09 | -3.5% | ja |
| BASE-RG0158 (Gebet in der Gemeinde) | gebet | -1.45 | 5.66 | -1.0% | ja |
| BASE-RG0102 (Gott erhört Gebet) | gebet | -1.47 | 5.00 | -5.5% | ja |
| BASE-RG0109 (Gott die Ehre geben) | gebet | -1.57 | 6.42 | -4.5% | ja |
| BASE-GD1203 (Gott sorgt für Schwache) | gottesdienst | -1.61 | 4.76 | -5.0% | ja |
| BASE-RG1111 (Glauben wie ein Senfkorn) | glauben | -1.65 | 5.60 | -5.0% | ja |
| BASE-RG0101 (Gebetsunterstützung) | gebet | -1.67 | 5.85 | -4.0% | ja |
| BASE-RG1104 (Dem Glauben entsprechend) | glauben | -1.75 | 5.23 | -5.5% | ja |
| BASE-RG0147 (Gebet und Vision) | gebet | -1.82 | 6.42 | -5.5% | ja |
| BASE-RG0122 (Befreiung von Ängsten) | gebet | -2.00 | 6.89 | -7.0% | ja |
| BASE-RG0146 (Gebet als Zeugnis) | gebet | -2.07 | 6.07 | -5.0% | ja |
| BASE-RG0112 (Gebet nach Sünde) | gebet | -2.08 | 5.54 | -5.5% | ja |
| BASE-RG0118 (Hände erhoben) | gebet | -2.35 | 6.87 | -4.5% | ja |
