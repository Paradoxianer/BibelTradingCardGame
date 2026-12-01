// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitel => 'BibelTradingCardGame';

  @override
  String get sprache => 'Sprache';

  @override
  String get spracheSystem => 'Wie das Gerät';

  @override
  String spielerName(int nummer) {
    return 'Spieler $nummer';
  }

  @override
  String get computerName => 'Computer';

  @override
  String get abbrechen => 'Abbrechen';

  @override
  String get zurueck => 'Zurück';

  @override
  String get weiter => 'Weiter';

  @override
  String get ueberspringen => 'Überspringen';

  @override
  String get neuesSpiel => 'Neues Spiel';

  @override
  String get startHilfe => 'Wie spielt man?';

  @override
  String startLadefehler(Object fehler) {
    return 'Fehler beim Laden der Kartendaten: $fehler';
  }

  @override
  String startKartenGeladen(int anzahl, Object set) {
    return '$anzahl Karten geladen (Set $set)';
  }

  @override
  String get startFortsetzen => 'Spiel fortsetzen';

  @override
  String get startHotseat => 'Neues Hotseat-Spiel (2 Spieler)';

  @override
  String get startGegenComputer => 'Gegen den Computer spielen';

  @override
  String get startDeckBearbeiten => 'Eigenes Deck bearbeiten';

  @override
  String siegGewinnt(Object name) {
    return '$name gewinnt!';
  }

  @override
  String siegHeiligkeit(int wert) {
    return 'Heiligkeit: $wert';
  }

  @override
  String siegZeile(Object name, int wert) {
    return '$name: $wert Heiligkeit';
  }

  @override
  String uebergabeWertung(Object punkte) {
    return 'Wertung: $punkte Heiligkeit';
  }

  @override
  String uebergabeGlobal(Object punkte) {
    return 'Globale Effekte: $punkte';
  }

  @override
  String uebergabeGeraet(Object name) {
    return 'Gerät an $name geben';
  }

  @override
  String uebergabeWeiter(Object name) {
    return 'Weiter, ich bin $name';
  }

  @override
  String get phaseBauen => 'Bauen';

  @override
  String get phaseEvil => 'Evil spielen (optional)';

  @override
  String get phaseReaktion => 'Reaktion auf Evil';

  @override
  String get bauenUeberspringen => 'Bauen überspringen';

  @override
  String get bauenUeberspringenFrage => 'Bauen überspringen?';

  @override
  String get bauenUeberspringenText =>
      'Du legst diese Runde keine Karte an. Die Auslage bleibt, wie sie ist — und bringt entsprechend weniger Heiligkeit.';

  @override
  String reaktionTitel(Object name) {
    return 'Evil-Angriff auf $name! Reaktion mit Sofort-Karte möglich.';
  }

  @override
  String get regelSonstiges => 'Dieser Zug ist nicht erlaubt.';

  @override
  String get regelFalschePhase => 'Das geht in diesem Schritt nicht.';

  @override
  String get regelEvilErsteRunde =>
      'In der ersten Runde darf noch niemand Evil spielen.';

  @override
  String get regelEvilAufSichSelbst =>
      'Evil kannst du nicht auf dich selbst spielen.';

  @override
  String get regelEvilBereitsErhalten =>
      'Dieser Spieler hat diese Runde schon eine Evil-Karte bekommen.';

  @override
  String get regelGebietserweiterung =>
      'Jeder darf sein Gebiet nur einmal erweitern.';

  @override
  String get regelNurSofort =>
      'Nur Sofort-Karten können als Reaktion gespielt werden.';

  @override
  String handAnzahl(int anzahl) {
    return 'Hand $anzahl';
  }

  @override
  String get stapelLeer => 'leer';

  @override
  String get deckLeer => 'Deck leer';

  @override
  String imDeck(int anzahl) {
    return '$anzahl im Deck';
  }

  @override
  String get keineHandkarten => 'keine Handkarten';

  @override
  String get neuesDeck => 'Neues Deck';

  @override
  String get neuesDeckMenu => 'Neues Deck…';

  @override
  String deckNameVorschlag(int nummer) {
    return 'Deck $nummer';
  }

  @override
  String get anlegen => 'Anlegen';

  @override
  String get deckUmbenennen => 'Deck umbenennen';

  @override
  String get umbenennen => 'Umbenennen';

  @override
  String get deckLoeschen => 'Deck löschen';

  @override
  String get deckLoeschenFrage => 'Deck löschen?';

  @override
  String deckLoeschenText(Object name) {
    return '„$name\" wird endgültig gelöscht.';
  }

  @override
  String get loeschen => 'Löschen';

  @override
  String get deckWechseln => 'Deck wechseln';

  @override
  String get deckGespeichert => 'Deck gespeichert.';

  @override
  String get ausDemDeckNehmen => 'Aus dem Deck nehmen';

  @override
  String get insDeckLegen => 'Ins Deck legen';

  @override
  String get maximumErreicht => 'Maximum erreicht';

  @override
  String get deinDeck => 'Dein Deck';

  @override
  String get deckLeerTitel => 'Noch keine Karten im Deck.';

  @override
  String get deckLeerHinweis => 'Zieh Karten von unten nach oben hierher.';

  @override
  String get ausDeckEntfernen => 'Aus dem Deck entfernen';

  @override
  String get alleKarten => 'Alle Karten';

  @override
  String get loslassenEntfernen =>
      'Loslassen, um die Karte aus dem Deck zu nehmen';

  @override
  String get keineKartenKategorie => 'Keine Karten in dieser Kategorie.';

  @override
  String get zumDeckHinzufuegen => 'Zum Deck hinzufügen';

  @override
  String get leeren => 'Leeren';

  @override
  String get zufaelligFuellen => 'Zufällig füllen';

  @override
  String get speichern => 'Speichern';

  @override
  String deckStatus(int gesamt, int deckGroesse, int evil, int evilAnzahl) {
    return '$gesamt/$deckGroesse Karten · $evil/$evilAnzahl Evil';
  }

  @override
  String get deckGueltig => 'Deck ist gültig.';

  @override
  String get filterAlle => 'Alle';

  @override
  String get sortieren => 'Sortieren';

  @override
  String get sortKategorie => 'Kategorie';

  @override
  String get sortSeltenheit => 'Nach Seltenheit';

  @override
  String sortSlot(Object person, int nummer) {
    return 'Nach $person $nummer';
  }

  @override
  String get personVater => 'Vater';

  @override
  String get personSohn => 'Sohn';

  @override
  String get personGeist => 'Heiliger Geist';

  @override
  String get kategorieGebet => 'Gebet';

  @override
  String get kategorieGlauben => 'Glauben';

  @override
  String get kategorieTun => 'Tun';

  @override
  String get kategorieLehre => 'Lehre';

  @override
  String get kategorieGottesdienst => 'Gottesdienst';

  @override
  String get kategorieEvil => 'Evil';

  @override
  String get kategorieStart => 'Start';

  @override
  String get deckFehlerStartkarte =>
      'Die Startkarte gehört nicht ins Deck, sie liegt automatisch aus.';

  @override
  String deckFehlerEvilAnzahl(int ist, int soll) {
    return '$ist von genau $soll Evil-Karten.';
  }

  @override
  String get deckFehlerEvilDoppelt =>
      'Evil-Karten müssen alle unterschiedlich sein.';

  @override
  String deckFehlerZuOft(Object name, int anzahl, int max) {
    return '„$name\" $anzahl× im Deck, erlaubt sind höchstens $max.';
  }

  @override
  String deckFehlerGroesse(int ist, int soll) {
    return '$ist von genau $soll Karten.';
  }

  @override
  String get losGehts => 'Los geht\'s';

  @override
  String get onbWillkommenTitel => 'Willkommen bei BibelTradingCardGame';

  @override
  String get onbZiel =>
      'Ziel: Bringe deine Heiligkeit von 30 auf 75.\nSie kann nie unter 0 fallen.';

  @override
  String get onbMotto => '„Überwinde das Böse mit Gutem.\" (Röm 12,21)';

  @override
  String get onbKartenTitel => 'Jede Karte zeigt 6 Symbole';

  @override
  String get onbKartenText =>
      'Zwei Symbole je Person: Vater, Sohn, Heiliger Geist.';

  @override
  String get onbBunt => 'Bunt (0-2)';

  @override
  String get onbBuntText => 'Stärke —\nzählt nur\ndurch ein Loch';

  @override
  String get onbSchwarz => 'Schwarz';

  @override
  String get onbSchwarzText => 'Schwäche —\nzählt immer,\nsobald sichtbar';

  @override
  String get onbLoch => 'Loch';

  @override
  String get onbLochText => 'zeigt die\nKarte darunter';

  @override
  String get onbKernTitel => 'Das Kernprinzip';

  @override
  String get onbKernText =>
      'Schwarz zählt SOFORT. Bunte Werte zählen NICHT auf der\nobersten Karte — erst wenn später eine Karte mit Loch\nsie freilegt.';

  @override
  String get onbVorher => 'Vorher';

  @override
  String get onbNachher => 'Nachher';

  @override
  String get onbVorherPunkte => '−1 Punkt sichtbar';

  @override
  String get onbNachherPunkte => '+2 −1 = +1 Punkt sichtbar';

  @override
  String get onbKernFuss =>
      'Die zweite Karte hat Löcher genau an den Stellen der ersten —\njetzt zählt der bunte Wert (+2), und der schwarze (−1) zählt\nimmer noch. Böses wird nicht zerstört, sondern überbaut.';

  @override
  String get onbZugTitel => 'Ein Zug in 4 Schritten';

  @override
  String get onbSchrittBauen => 'Bauen';

  @override
  String get onbSchrittBauenText =>
      'Eine Handkarte offen auf eines deiner Felder legen (optional).';

  @override
  String get onbSchrittEvil => 'Evil spielen';

  @override
  String get onbSchrittEvilText =>
      'Optional eine Evil-Karte gegen einen Mitspieler — nicht in Runde 1, nicht gegen jemanden, der diese Runde schon Evil bekam.';

  @override
  String get onbSchrittWertung => 'Wertung';

  @override
  String get onbSchrittWertungText =>
      'Läuft automatisch: alle deine Felder werden gewertet.';

  @override
  String get onbSchrittNachziehen => 'Nachziehen';

  @override
  String get onbSchrittNachziehenText =>
      'Du füllst deine Hand automatisch auf 5 Karten auf.';

  @override
  String get onbBereitTitel => 'Bereit?';

  @override
  String get onbBereitText =>
      'Am Anfang liegt bei jedem die Karte „Alle sind Sünder\" unbedeckt auf Feld 1 — sie kostet 6 Heiligkeit pro Zug, bis sie überbaut wird.';

  @override
  String get onbBereitFuss =>
      'Diese Erklärung findest du jederzeit wieder über den\nHilfe-Button auf dem Startbildschirm.';

  @override
  String get verstanden => 'Verstanden';

  @override
  String get zugBeenden => 'Zug beenden';

  @override
  String get jetztBauen =>
      'Wähle eine Karte aus deiner Hand und lege sie auf eines deiner Felder.';

  @override
  String jetztFeldWaehlen(Object name) {
    return 'Tippe auf eines deiner Felder, um „$name\" dorthin zu legen.';
  }

  @override
  String get jetztEvil =>
      'Du darfst eine Evil-Karte auf ein Feld deines Gegners legen — oder den Zug beenden.';

  @override
  String jetztEvilZiel(Object name) {
    return 'Tippe auf ein Feld deines Gegners, um „$name\" dorthin zu legen.';
  }

  @override
  String get jetztBeenden => 'Fertig gelegt? Dann beende den Zug.';

  @override
  String jetztReaktion(Object name) {
    return '$name wird angegriffen. Mit einer Sofort-Karte kannst du dich wehren.';
  }

  @override
  String reagierenMit(Object name) {
    return 'Reagieren mit „$name\"';
  }

  @override
  String get nichtReagieren => 'Nicht reagieren';

  @override
  String gegnerZugTitel(Object name) {
    return '$name war dran:';
  }

  @override
  String gegnerLegte(Object karte, int feld) {
    return 'legte „$karte\" auf Feld $feld';
  }

  @override
  String gegnerEvil(Object karte, int feld) {
    return 'legte Evil „$karte\" auf dein Feld $feld';
  }

  @override
  String gegnerWertung(Object punkte) {
    return 'Wertung $punkte';
  }

  @override
  String deineWertung(Object punkte) {
    return 'Deine letzte Wertung: $punkte';
  }

  @override
  String feldKurz(int nummer) {
    return 'Feld $nummer';
  }

  @override
  String get personKurzVater => 'V';

  @override
  String get personKurzSohn => 'S';

  @override
  String get personKurzGeist => 'G';

  @override
  String get keinePunkte => 'nichts sichtbar';

  @override
  String get spickzettel => 'Regeln auf einen Blick';

  @override
  String get spickZiel => 'Ziel: 75 Heiligkeit. Du startest mit 30.';

  @override
  String get spickZug =>
      'Dein Zug: 1. Eine Karte auf ein eigenes Feld legen. 2. Wenn du willst: eine Evil-Karte beim Gegner ablegen (ab Runde 2). 3. Zug beenden — deine Felder werden gewertet, du ziehst auf 5 Karten nach.';

  @override
  String get spickBunt => 'Bunt zählt nur, wenn du es durch ein Loch siehst.';

  @override
  String get spickSchwarz => 'Schwarz zählt immer, solange es sichtbar ist.';

  @override
  String get spickLoch => 'Ein Loch lässt die Karte darunter durchscheinen.';

  @override
  String get spickEvil =>
      'Gegen Evil hilft: eine Karte darüberlegen, die an dieser Stelle kein Loch hat.';

  @override
  String get hinweisErsterZug =>
      'Lege eine Karte aus deiner Hand auf eines deiner Felder — ziehen oder antippen. Auf Feld 1 liegt „Alle sind Sünder\": Sie kostet dich jeden Zug Heiligkeit, bis du sie zudeckst.';

  @override
  String get hinweisZugBeenden =>
      'Gut gelegt! Unter jedem Feld siehst du, was es gerade bringt. Beende jetzt den Zug.';

  @override
  String get hinweisWertung =>
      'Nach jedem Zug werden deine Felder gewertet. Oben steht, woher die Punkte kamen: Grün ist Plus, Rot ist Minus.';

  @override
  String get hinweisLoch =>
      'Durch ein Loch zählt jetzt ein bunter Wert der Karte darunter. So sammelst du Heiligkeit: Löcher über bunte Werte legen!';

  @override
  String get hinweisEvilMoeglich =>
      'Du hast eine Evil-Karte. Leg sie auf ein Feld deines Gegners — sie kostet ihn Punkte, solange sie sichtbar ist. Oder beende einfach den Zug.';

  @override
  String get hinweisEvilErhalten =>
      'Auf einem deiner Felder liegt jetzt Evil. Leg eine Karte darüber, die an diesen Stellen kein Loch hat — dann ist das Böse zugedeckt.';

  @override
  String get hinweisSofort =>
      'Du wirst angegriffen! Eine Sofort-Karte kann den Angriff abwehren — du darfst sie jetzt spielen.';

  @override
  String get startErstePartie => 'Erste Partie mit Tipps';

  @override
  String get startErstePartieText =>
      'Gegen einen leichten Computer — Tipps erscheinen genau dann, wenn du sie brauchst.';

  @override
  String get startSchwierigkeit => 'Schwierigkeit';

  @override
  String get stufeLeicht => 'Leicht';

  @override
  String get stufeMittel => 'Mittel';

  @override
  String get stufeSchwer => 'Schwer';

  @override
  String get startDeckWahl => 'Dein Deck';

  @override
  String get deckZufaellig => 'Zufälliges Deck';

  @override
  String get deckZufaelligText =>
      'Jede Partie ein neu gemischtes Deck aus allen Karten.';

  @override
  String deckEigenText(int anzahl) {
    return 'Dein selbst gebautes Deck ($anzahl Karten).';
  }

  @override
  String get deckGruppeStart => 'Startdecks';

  @override
  String get deckGruppeEigen => 'Eigene Decks';

  @override
  String get siegGelerntTitel => 'Das hast du heute gelernt';

  @override
  String siegRunden(int anzahl) {
    return '$anzahl Runden gespielt';
  }

  @override
  String siegVerloren(Object name) {
    return 'Diesmal hat $name gewonnen — beim nächsten Mal klappt es!';
  }

  @override
  String get phaseAbschliessen => 'Zug abschließen';

  @override
  String get faehigkeitVergebung =>
      'Vergebung: Evil auf diesem Feld verschwindet.';

  @override
  String faehigkeitSegen(int wert) {
    return 'Segen: +$wert bei jeder deiner Wertungen, solange die Karte oben liegt.';
  }

  @override
  String faehigkeitAufholen(int wert) {
    return 'Aufholen: +$wert je Wertung, solange du zurückliegst.';
  }

  @override
  String get faehigkeitBefreiung =>
      'Befreiung: +2 je Wertung, und „Alle sind Sünder\" zählt +1 statt −1.';

  @override
  String get faehigkeitUmkehrung =>
      'Böses wird gut: schwarze Werte unter den Löchern zählen +1.';

  @override
  String faehigkeitSchutzFeld(int anzahl) {
    return 'Schutz: wehrt $anzahl× Evil auf diesem Feld ab.';
  }

  @override
  String faehigkeitSchutzSpieler(int anzahl) {
    return 'Schutz: wehrt $anzahl× Evil auf allen deinen Feldern ab.';
  }

  @override
  String faehigkeitKarten(int anzahl) {
    return 'Ziehe sofort $anzahl Karte(n).';
  }

  @override
  String faehigkeitHeiligkeit(int anzahl) {
    return 'Sofort +$anzahl Heiligkeit.';
  }

  @override
  String get faehigkeitGebiet => 'Neues Land: du bekommst ein 4. Feld.';

  @override
  String faehigkeitAura(int wert) {
    return 'Für alle: $wert je Wertung, solange die Karte oben liegt.';
  }

  @override
  String get faehigkeitSonst => 'Besondere Fähigkeit.';

  @override
  String get sofortHinweis =>
      'Sofort-Reaktion: spielbar, wenn du angegriffen wirst.';

  @override
  String get lernMomentAbgewehrt => 'Angriff abgewehrt!';

  @override
  String get spaltenProfil =>
      'Spalten-Profil: hell = Löcher, kräftig = Werte. Punkte gibt es, wo Löcher über Werten derselben Spalte liegen.';

  @override
  String sammlungZeile(int anzahl, int arten) {
    return 'Deine Sammlung: $anzahl Karten, $arten verschiedene';
  }

  @override
  String packsOeffnen(int anzahl) {
    return 'Packs öffnen ($anzahl)';
  }

  @override
  String get packNormal => 'Pack';

  @override
  String get packSelten => 'Seltenes Pack';

  @override
  String get packEpisch => 'Episches Pack';

  @override
  String get siegBelohnung => 'Belohnung';

  @override
  String packOeffnenTitel(Object pack) {
    return '$pack öffnen';
  }

  @override
  String get packTippen => 'Tippe, um die nächste Karte aufzudecken';

  @override
  String get packNaechstes => 'Nächstes Pack';

  @override
  String get packFertig => 'Fertig';

  @override
  String get karteNeu => 'Neu!';

  @override
  String get seltenheitHaeufig => 'häufig';

  @override
  String get seltenheitSelten => 'selten';

  @override
  String get seltenheitEpisch => 'episch';

  @override
  String get seltenheitEinzigartig => 'einzigartig';

  @override
  String get deckMeineKarten => 'Meine Karten';

  @override
  String get deckFreiesSpiel =>
      'Freies Spiel — zählt nicht für deine Sammlung.';

  @override
  String get deckSammlungSpiel => 'Siege gegen den Computer bringen Packs.';

  @override
  String siegNaechstesSelten(int anzahl) {
    return 'Noch $anzahl Siege bis zum seltenen Pack.';
  }
}
