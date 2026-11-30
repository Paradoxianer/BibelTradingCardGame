# Kartenstärke — Marginal-Contribution-Analyse

> Erzeugt mit `tools/simulator/bin/kartenstaerke.dart` gegen `data/sets/base.json` (187 Karten). 200 gepaarte Stichproben je Karte, GreedyBot beidseits, Startseed 1.

**Methodik:** Für jede Ressourcenkarte wird ein zufälliges Deck ohne sie gebaut ("ohne"), plus eine Variante mit ihr auf einem zufälligen Ressourcenslot statt einer anderen Karte ("mit") — sonst identisch. Beide Varianten spielen mit demselben Folge-Seed gegen dasselbe feste Referenzdeck (gepaarter Vergleich, reduziert Rauschen). `deltaHeiligkeit`/`deltaWinrate` = Schnitt(mit) − Schnitt(ohne) über alle Stichproben.

**Wichtige Einschränkung — nicht wirklich "wasserdicht":** Das ist eine Näherung mit einer bestimmten Bot-Heuristik (GreedyBot), einem festen Referenzdeck und begrenzter Stichprobenzahl. Kartenstärke in diesem Spiel ist zudem strukturell kontextabhängig (Loch-Ketten, siehe SIMULATION_PHASE1B.md „Slot-Spezialisierung") — eine Karte ist nur so viel wert, wie das Deck sie auch sichtbar macht. Für absolute Präzision bräuchte es eine erschöpfende Analyse aller Deck-Kombinationen, was praktisch nicht machbar ist. Als *relativer* Vergleich zwischen Karten ist es trotzdem aussagekräftiger als reines Rohwert-Aufsummieren.

**Seltenheit = Stärke (KARTEN_SPEZIFIKATION §7):** Diese Zahlen prüfen, dass seltenere Karten im Mittel stärker sind und keine Karte innerhalb ihrer Stufe aus dem Rahmen fällt.

`vermutlich signifikant` ist eine grobe Heuristik (Mittelwert > 2 Standardfehler von 0), kein echter statistischer Test — bei kleinen Stichproben sind auch als "signifikant" markierte Werte mit Vorsicht zu lesen.

## Ranking (stärkste zuerst)

| Karte | Kategorie | Δ Heiligkeit | Streuung (σ) | Δ Winrate | vermutlich signifikant |
|---|---|---:|---:|---:|---:|
| BASE-LE2025 (Alles wird neu) | lehre | +4.01 | 9.92 | +8.0% | ja |
| BASE-LE2008 (Das wichtigste Gebot) | lehre | +3.77 | 9.28 | +9.5% | ja |
| BASE-LE2014 (Der Retter ist geboren) | lehre | +3.53 | 8.32 | +11.0% | ja |
| BASE-LE2020 (Stärker als der Tod) | lehre | +3.38 | 10.86 | +7.0% | ja |
| BASE-LE2005 (Gott ist Liebe) | lehre | +3.37 | 9.86 | +4.0% | ja |
| BASE-TU2002 (Der barmherzige Samariter) | tun | +3.32 | 7.44 | +6.0% | ja |
| BASE-RG1116 (Der gute Hirte) | glauben | +3.23 | 8.42 | +2.5% | ja |
| BASE-GD1219 (Gott ist an diesem Ort) | gottesdienst | +3.12 | 8.04 | +5.5% | ja |
| BASE-LE2018 (Gott vergibt) | lehre | +3.05 | 8.29 | +6.0% | ja |
| BASE-GD1211 (Jesus wird getauft) | gottesdienst | +3.05 | 9.51 | +4.5% | ja |
| BASE-LE2016 (Gestorben und auferstanden) | lehre | +2.92 | 9.23 | +8.5% | ja |
| BASE-LE2022 (Der Beistand) | lehre | +2.85 | 6.74 | +7.5% | ja |
| BASE-TU2022 (Gutes nicht zurückhalten) | tun | +2.79 | 7.80 | +3.0% | ja |
| BASE-LE2013 (So sehr geliebt) | lehre | +2.73 | 9.21 | +3.5% | ja |
| BASE-LE2019 (Der Weg zum Vater) | lehre | +2.50 | 8.60 | +7.5% | ja |
| BASE-TU2020 (Böses mit Gutem überwinden) | tun | +2.42 | 9.61 | +4.0% | ja |
| BASE-GD1204 (Ein reines Herz) | gottesdienst | +2.35 | 8.65 | +7.0% | ja |
| BASE-GD1207 (Die erste Gemeinde) | gottesdienst | +2.07 | 7.19 | +6.5% | ja |
| BASE-GD1209 (Mitten unter ihnen) | gottesdienst | +1.92 | 8.20 | +2.0% | ja |
| BASE-RG1125 (Bekennen und glauben) | glauben | +1.86 | 6.83 | +1.5% | ja |
| BASE-RG1118 (Die Vögel des Himmels) | glauben | +1.83 | 7.59 | +2.0% | ja |
| BASE-LE2004 (Vater, Sohn und Geist) | lehre | +1.80 | 7.71 | +3.0% | ja |
| BASE-RG0115 (Demütiges Gebet) | gebet | +1.77 | 6.29 | +3.5% | ja |
| BASE-LE2012 (Alle brauchen Gnade) | lehre | +1.71 | 7.71 | +2.0% | ja |
| BASE-LE2009 (Die Zehn Gebote) | lehre | +1.69 | 8.15 | +3.5% | ja |
| BASE-RG1123 (Petrus auf dem Wasser) | glauben | +1.67 | 6.84 | +2.5% | ja |
| BASE-RG0151 (Sprachengebet) | gebet | +1.61 | 7.58 | +5.0% | ja |
| BASE-TU2008 (Die Füße waschen) | tun | +1.53 | 5.79 | +1.5% | ja |
| BASE-RG0119 (Gesetz und Gebet) | gebet | +1.50 | 6.98 | +3.5% | ja |
| BASE-LE2017 (Aus Gnade gerettet) | lehre | +1.49 | 8.05 | +4.5% | ja |
| BASE-TU2015 (Glaube, der hilft) | tun | +1.48 | 6.88 | +4.0% | ja |
| BASE-LE2015 (Für uns verwundet) | lehre | +1.40 | 8.29 | +2.0% | ja |
| BASE-RG0166 (Bete Gott an) | gebet | +1.36 | 6.47 | +0.0% | ja |
| BASE-RG1108 (Habt Glauben) | glauben | +1.23 | 8.55 | +0.5% | ja |
| BASE-LE2007 (Nichts trennt uns) | lehre | +1.22 | 8.01 | +1.5% | ja |
| BASE-LE2010 (Licht auf dem Weg) | lehre | +1.20 | 7.33 | +2.0% | ja |
| BASE-LE2002 (Nach Gottes Bild) | lehre | +1.15 | 8.09 | +1.5% | ja |
| BASE-LE2023 (Frucht des Geistes) | lehre | +1.04 | 7.65 | +0.5% | nein |
| BASE-RG0137 (Jesus betet für Dich) | gebet | +1.01 | 7.13 | +1.0% | ja |
| BASE-RG0140 (Gebet um Entscheidung) | gebet | +1.00 | 8.72 | +2.0% | nein |
| BASE-LE2003 (Der eine Gott) | lehre | +0.99 | 6.85 | +5.5% | ja |
| BASE-RG1109 (Dem Glauben folgen Zeichen) | glauben | +0.99 | 7.19 | +2.0% | nein |
| BASE-TU2003 (Dem Geringsten) | tun | +0.97 | 6.54 | +2.5% | ja |
| BASE-RG1114 (Was Glaube ist) | glauben | +0.95 | 7.72 | -0.5% | nein |
| BASE-RG1126 (Alles zum Guten) | glauben | +0.92 | 6.57 | +3.0% | nein |
| BASE-RG0159 (Gebet für die Regierung) | gebet | +0.83 | 7.42 | -1.5% | nein |
| BASE-TU2023 (Gute Worte) | tun | +0.78 | 7.09 | +3.0% | nein |
| BASE-RG0158 (Gebet in der Gemeinde) | gebet | +0.74 | 6.25 | +1.0% | nein |
| BASE-RG0153 (Gebet weil Du gesegnet bist) | gebet | +0.74 | 7.01 | +2.5% | nein |
| BASE-RG0133 (Immer beten) | gebet | +0.68 | 6.20 | +4.0% | nein |
| BASE-LE2001 (Gott schafft alles) | lehre | +0.64 | 6.54 | +4.0% | nein |
| BASE-TU2001 (Die Goldene Regel) | tun | +0.60 | 8.56 | +2.5% | nein |
| BASE-TU2025 (Dankbar sein) | tun | +0.58 | 7.09 | +0.0% | nein |
| BASE-RG0107 (Gebet nicht auslassen) | gebet | +0.52 | 6.55 | +1.5% | nein |
| BASE-RG0125 (Ehre, die Gott zusteht) | gebet | +0.51 | 7.76 | +0.0% | nein |
| BASE-TU2021 (Die Schöpfung bewahren) | tun | +0.44 | 8.88 | +0.5% | nein |
| BASE-RG0114 (Reue) | gebet | +0.41 | 7.38 | +0.0% | nein |
| BASE-RG0165 (Gebet in Kraft des Heiligen Geistes) | gebet | +0.38 | 6.33 | +2.0% | nein |
| BASE-RG0160 (Gebet der Witwen) | gebet | +0.36 | 8.38 | -0.5% | nein |
| BASE-GD0102 (Prophetisches Reden) | gottesdienst | +0.35 | 6.84 | -2.0% | nein |
| BASE-RG1117 (Sorgen abgeben) | glauben | +0.33 | 7.37 | -0.5% | nein |
| BASE-RG0154 (Gebet für Wachstum) | gebet | +0.32 | 6.99 | -2.0% | nein |
| BASE-RG0144 (Vision beim Gebet) | gebet | +0.31 | 7.72 | -1.5% | nein |
| BASE-RG0141 (Gebet der Geistlichen Leiter) | gebet | +0.30 | 6.92 | +1.5% | nein |
| BASE-GD1222 (In Geist und Wahrheit) | gottesdienst | +0.26 | 7.52 | -0.5% | nein |
| BASE-RG0162 (Kraft durch Gebet) | gebet | +0.26 | 8.28 | +0.5% | nein |
| BASE-GD1206 (Gott loben) | gottesdienst | +0.23 | 6.57 | -1.0% | nein |
| BASE-RG0113 (Not vor Gott bringen) | gebet | +0.23 | 6.38 | +3.0% | nein |
| BASE-GD1224 (Schön, wenn wir eins sind) | gottesdienst | +0.23 | 7.36 | -1.0% | nein |
| BASE-RG0108 (Zu Gott schreien) | gebet | +0.21 | 7.70 | -0.5% | nein |
| BASE-LE2011 (Gottes Wort) | lehre | +0.16 | 7.35 | +1.5% | nein |
| BASE-GD1218 (Das ganze Leben) | gottesdienst | +0.07 | 8.29 | -1.0% | nein |
| BASE-RG0142 (Gebet um Heiligen Geist) | gebet | +0.04 | 8.00 | +1.0% | nein |
| BASE-GD1215 (Der Ruhetag) | gottesdienst | +0.02 | 8.46 | -2.5% | nein |
| BASE-GD1221 (Singt Gott) | gottesdienst | -0.02 | 7.08 | -0.5% | nein |
| BASE-LE2006 (Gottes Treue) | lehre | -0.03 | 8.57 | +0.0% | nein |
| BASE-RG1105 (Glaube wie ein Senfkorn) | glauben | -0.04 | 7.04 | +0.5% | nein |
| BASE-RG1119 (Sei mutig) | glauben | -0.04 | 7.20 | -1.5% | nein |
| BASE-RG0105 (Gott allein) | gebet | -0.05 | 7.98 | -2.0% | nein |
| BASE-RG0120 (Gebet in Not) | gebet | -0.07 | 8.58 | +1.5% | nein |
| BASE-TU2012 (Eltern ehren) | tun | -0.07 | 6.68 | +0.0% | nein |
| BASE-RG1121 (David und Goliat) | glauben | -0.07 | 5.78 | +0.0% | nein |
| BASE-TU2017 (Fröhlich geben) | tun | -0.12 | 7.24 | +2.0% | nein |
| BASE-TU2024 (Mitfreuen, mitweinen) | tun | -0.16 | 6.87 | -2.0% | nein |
| BASE-RG1122 (Daniel bei den Löwen) | glauben | -0.21 | 6.81 | -1.0% | nein |
| BASE-RG0150 (Das Vaterunser) | gebet | -0.22 | 6.92 | -1.5% | nein |
| BASE-RG0127 (Gebet gibt Kraft) | gebet | -0.23 | 7.50 | +0.5% | nein |
| BASE-LE2021 (Jesus kommt wieder) | lehre | -0.24 | 7.36 | -0.5% | nein |
| BASE-RG0104 (Gebet im Verborgenen) | gebet | -0.27 | 7.21 | -2.0% | nein |
| BASE-TU2013 (Die Wahrheit sagen) | tun | -0.28 | 7.25 | +0.5% | nein |
| BASE-TU2018 (Gastfreundschaft) | tun | -0.28 | 7.15 | -2.0% | nein |
| BASE-RG1106 (Glauben versetzt Berge) | glauben | -0.30 | 8.43 | -2.5% | nein |
| BASE-GD1217 (Gottes Wort erklärt) | gottesdienst | -0.34 | 7.20 | -2.5% | nein |
| BASE-RG1102 (Glauben durch Sehen) | glauben | -0.36 | 6.80 | +0.0% | nein |
| BASE-RG0148 (Der Geist betet für uns) | gebet | -0.36 | 6.74 | +1.0% | nein |
| BASE-RG1113 (Glauben bringt Ewiges Leben) | glauben | -0.40 | 7.22 | +1.0% | nein |
| BASE-RG0163 (Gebet um Heilung) | gebet | -0.41 | 6.70 | -2.5% | nein |
| BASE-RG1107 (Kleinglaube) | glauben | -0.44 | 7.45 | -0.5% | nein |
| BASE-RG0164 (Gebet eines Gerechten) | gebet | -0.48 | 6.93 | +1.5% | nein |
| BASE-RG1124 (Glauben ohne Sehen) | glauben | -0.49 | 6.88 | +1.5% | nein |
| BASE-TU2004 (Siebzigmal siebenmal) | tun | -0.51 | 7.74 | -4.0% | nein |
| BASE-RG0138 (Jesus betet für Einheit) | gebet | -0.51 | 6.59 | +1.5% | nein |
| BASE-TU2009 (Einer trage des anderen Last) | tun | -0.52 | 5.99 | +1.0% | nein |
| BASE-GD1205 (Erneuertes Denken) | gottesdienst | -0.57 | 6.56 | -2.0% | nein |
| BASE-TU2005 (Feinde lieben) | tun | -0.57 | 6.49 | -4.0% | nein |
| BASE-GD1201 (Gott dienen) | gottesdienst | -0.57 | 6.56 | -2.5% | nein |
| BASE-GD1220 (Freude am Haus Gottes) | gottesdienst | -0.58 | 7.38 | -2.0% | nein |
| BASE-TU2006 (Frieden stiften) | tun | -0.59 | 7.15 | -3.5% | nein |
| BASE-GD1208 (Einander ermutigen) | gottesdienst | -0.63 | 7.12 | +1.0% | nein |
| BASE-RG1103 (Durch Glaube Vergebung) | glauben | -0.63 | 8.38 | -1.0% | nein |
| BASE-RG1120 (Abraham zieht los) | glauben | -0.65 | 5.85 | -1.0% | nein |
| BASE-RG0132 (Gott mit Gebet und Fasten dienen) | gebet | -0.70 | 7.49 | -2.0% | nein |
| BASE-RG0143 (Petrus betet für Tabita) | gebet | -0.70 | 8.66 | +1.0% | nein |
| BASE-LE2024 (Gaben des Geistes) | lehre | -0.74 | 8.00 | +2.5% | nein |
| BASE-RG0106 (Götzen nicht anbeten) | gebet | -0.74 | 7.20 | +0.0% | nein |
| BASE-RG0157 (Gebet - Ausdauer, Dankbarkeit, Wachsamkeit) | gebet | -0.80 | 8.21 | +0.0% | nein |
| BASE-RG0145 (Aussendung mit Gebet) | gebet | -0.82 | 6.98 | +1.0% | nein |
| BASE-RG0134 (Beten ohne Nachlass) | gebet | -0.83 | 6.68 | -1.0% | nein |
| BASE-GD1223 (Mit Gaben dienen) | gottesdienst | -0.85 | 6.83 | -1.0% | nein |
| BASE-GD1210 (Ein Leib, viele Glieder) | gottesdienst | -0.90 | 5.98 | -2.0% | ja |
| BASE-GD1216 (Kommt, lasst uns anbeten) | gottesdienst | -0.91 | 7.88 | +0.5% | nein |
| BASE-TU2011 (Haus auf dem Fels) | tun | -0.94 | 8.75 | -2.0% | nein |
| BASE-TU2007 (Dienen wie Jesus) | tun | -0.94 | 7.65 | +1.5% | nein |
| BASE-RG0152 (Gebet in Sprachen und mit Verstand) | gebet | -0.94 | 6.65 | -0.5% | nein |
| BASE-RG0161 (Gebet bei Tag und Nacht) | gebet | -0.94 | 7.78 | -2.0% | nein |
| BASE-RG0155 (Der Geist betet zum Vater) | gebet | -0.97 | 6.29 | -3.5% | ja |
| BASE-RG0116 (Gemeinsam fasten und beten) | gebet | -1.01 | 6.02 | -3.5% | ja |
| BASE-RG1111 (Glauben wie ein Senfkorn) | glauben | -1.05 | 8.23 | -0.5% | nein |
| BASE-TU2014 (Hören und tun) | tun | -1.05 | 5.96 | +0.0% | ja |
| BASE-GD1202 (Waisen besuchen) | gottesdienst | -1.11 | 6.79 | -2.0% | ja |
| BASE-TU2016 (Was Gott sich wünscht) | tun | -1.13 | 6.64 | -1.5% | ja |
| BASE-TU2019 (Licht der Welt) | tun | -1.16 | 5.61 | -3.5% | ja |
| BASE-GD1214 (Alle Völker loben Gott) | gottesdienst | -1.18 | 7.21 | -3.5% | ja |
| BASE-RG0156 (Gebet um Verstehen) | gebet | -1.21 | 5.91 | -1.5% | ja |
| BASE-RG0131 (Gebet und vergeben) | gebet | -1.25 | 7.36 | -2.5% | ja |
| BASE-GD1212 (Das Abendmahl) | gottesdienst | -1.26 | 7.44 | -3.0% | ja |
| BASE-TU2010 (Auch an andere denken) | tun | -1.26 | 7.01 | -6.0% | ja |
| BASE-RG0126 (Gebet voll Freude) | gebet | -1.28 | 6.26 | +0.0% | ja |
| BASE-RG1104 (Dem Glauben entsprechend) | glauben | -1.35 | 6.80 | -4.0% | ja |
| BASE-GD1213 (Jesus im Gottesdienst) | gottesdienst | -1.39 | 6.75 | -2.0% | ja |
| BASE-RG0135 (Keine Versuchung) | gebet | -1.39 | 6.41 | -4.0% | ja |
| BASE-RG0129 (Gott will erhören) | gebet | -1.45 | 7.30 | -0.5% | ja |
| BASE-RG0101 (Gebetsunterstützung) | gebet | -1.47 | 7.13 | -0.5% | ja |
| BASE-RG1112 (Macht Gottes Kinder) | glauben | -1.48 | 6.89 | -2.0% | ja |
| BASE-RG0110 (Gott antwortet) | gebet | -1.50 | 7.59 | -2.0% | ja |
| BASE-RG0124 (Unaufhörliches Gebet) | gebet | -1.55 | 6.89 | -4.5% | ja |
| BASE-RG0149 (Dein Gebet für andere) | gebet | -1.55 | 6.21 | -3.0% | ja |
| BASE-RG0128 (Wohlüberlegtes Gebet) | gebet | -1.61 | 5.61 | -1.0% | ja |
| BASE-RG1115 (Von ganzem Herzen vertrauen) | glauben | -1.61 | 6.98 | -1.5% | ja |
| BASE-RG0103 (Ungeheucheltes Gebet) | gebet | -1.62 | 6.18 | -4.0% | ja |
| BASE-RG0122 (Befreiung von Ängsten) | gebet | -1.67 | 6.06 | -2.5% | ja |
| BASE-RG0111 (Herr über alles) | gebet | -1.73 | 7.82 | -5.5% | ja |
| BASE-RG0121 (Gott in Heiligkeit) | gebet | -1.82 | 6.70 | -0.5% | ja |
| BASE-RG0139 (Anhaltendes Gebet) | gebet | -1.85 | 6.90 | -1.5% | ja |
| BASE-RG0146 (Gebet als Zeugnis) | gebet | -1.88 | 6.98 | +0.0% | ja |
| BASE-RG0130 (Wachen und beten) | gebet | -1.88 | 6.30 | -1.0% | ja |
| BASE-RG1101 (Gerecht durch Glauben) | glauben | -1.90 | 7.67 | -3.5% | ja |
| BASE-RG0123 (Ausdauerndes Gebet) | gebet | -1.93 | 6.89 | -5.5% | ja |
| BASE-RG0109 (Gott die Ehre geben) | gebet | -2.08 | 7.57 | -3.0% | ja |
| BASE-RG0118 (Hände erhoben) | gebet | -2.15 | 7.73 | -3.0% | ja |
| BASE-GD1203 (Gott sorgt für Schwache) | gottesdienst | -2.18 | 8.45 | -3.0% | ja |
| BASE-RG0136 (Anbetung voller Freude) | gebet | -2.27 | 6.59 | -5.5% | ja |
| BASE-RG0147 (Gebet und Vision) | gebet | -2.32 | 8.00 | -4.0% | ja |
| BASE-RG0102 (Gott erhört Gebet) | gebet | -2.40 | 7.92 | -3.5% | ja |
| BASE-RG1110 (Gebet: Glauben stärken) | glauben | -2.43 | 6.89 | -2.5% | ja |
| BASE-RG0117 (Weinendes Gebet) | gebet | -3.06 | 7.64 | -3.0% | ja |
| BASE-RG0112 (Gebet nach Sünde) | gebet | -3.17 | 7.92 | -4.0% | ja |
