// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitel => 'BibelTradingCardGame';

  @override
  String get sprache => 'Language';

  @override
  String get spracheSystem => 'Device language';

  @override
  String spielerName(int nummer) {
    return 'Player $nummer';
  }

  @override
  String get computerName => 'Computer';

  @override
  String get abbrechen => 'Cancel';

  @override
  String get zurueck => 'Back';

  @override
  String get weiter => 'Next';

  @override
  String get ueberspringen => 'Skip';

  @override
  String get neuesSpiel => 'New game';

  @override
  String get startHilfe => 'How to play';

  @override
  String startLadefehler(Object fehler) {
    return 'Could not load the cards: $fehler';
  }

  @override
  String startKartenGeladen(int anzahl, Object set) {
    return '$anzahl cards loaded (set $set)';
  }

  @override
  String get startFortsetzen => 'Continue game';

  @override
  String get startHotseat => 'New hot-seat game (2 players)';

  @override
  String get startGegenComputer => 'Play against the computer';

  @override
  String get startDeckBearbeiten => 'Edit your deck';

  @override
  String siegGewinnt(Object name) {
    return '$name wins!';
  }

  @override
  String siegHeiligkeit(int wert) {
    return 'Holiness: $wert';
  }

  @override
  String siegZeile(Object name, int wert) {
    return '$name: $wert holiness';
  }

  @override
  String uebergabeWertung(Object punkte) {
    return 'Score: $punkte holiness';
  }

  @override
  String uebergabeGlobal(Object punkte) {
    return 'Global effects: $punkte';
  }

  @override
  String uebergabeGeraet(Object name) {
    return 'Pass the device to $name';
  }

  @override
  String uebergabeWeiter(Object name) {
    return 'Continue, I am $name';
  }

  @override
  String get phaseBauen => 'Build';

  @override
  String get phaseEvil => 'Play evil (optional)';

  @override
  String get phaseReaktion => 'React to evil';

  @override
  String get bauenUeberspringen => 'Skip building';

  @override
  String get bauenUeberspringenFrage => 'Skip building?';

  @override
  String get bauenUeberspringenText =>
      'You won’t place a card this round. Your fields stay as they are — and earn less holiness.';

  @override
  String reaktionTitel(Object name) {
    return 'Evil attack on $name! You may react with an instant card.';
  }

  @override
  String get regelSonstiges => 'This move is not allowed.';

  @override
  String get regelFalschePhase => 'You can’t do that in this step.';

  @override
  String get regelEvilErsteRunde => 'Nobody may play evil in the first round.';

  @override
  String get regelEvilAufSichSelbst => 'You can’t play evil on yourself.';

  @override
  String get regelEvilBereitsErhalten =>
      'This player already received an evil card this round.';

  @override
  String get regelGebietserweiterung =>
      'Everyone may extend their area only once.';

  @override
  String get regelNurSofort =>
      'Only instant cards can be played as a reaction.';

  @override
  String handAnzahl(int anzahl) {
    return 'Hand $anzahl';
  }

  @override
  String get stapelLeer => 'empty';

  @override
  String get deckLeer => 'Deck empty';

  @override
  String imDeck(int anzahl) {
    return '$anzahl in deck';
  }

  @override
  String get keineHandkarten => 'no cards in hand';

  @override
  String get neuesDeck => 'New deck';

  @override
  String get neuesDeckMenu => 'New deck…';

  @override
  String deckNameVorschlag(int nummer) {
    return 'Deck $nummer';
  }

  @override
  String get anlegen => 'Create';

  @override
  String get deckUmbenennen => 'Rename deck';

  @override
  String get umbenennen => 'Rename';

  @override
  String get deckLoeschen => 'Delete deck';

  @override
  String get deckLoeschenFrage => 'Delete deck?';

  @override
  String deckLoeschenText(Object name) {
    return '“$name” will be deleted for good.';
  }

  @override
  String get loeschen => 'Delete';

  @override
  String get deckWechseln => 'Switch deck';

  @override
  String get deckGespeichert => 'Deck saved.';

  @override
  String get ausDemDeckNehmen => 'Take out of deck';

  @override
  String get insDeckLegen => 'Put into deck';

  @override
  String get maximumErreicht => 'Maximum reached';

  @override
  String get deinDeck => 'Your deck';

  @override
  String get deckLeerTitel => 'No cards in the deck yet.';

  @override
  String get deckLeerHinweis => 'Drag cards up here from below.';

  @override
  String get ausDeckEntfernen => 'Remove from deck';

  @override
  String get alleKarten => 'All cards';

  @override
  String get loslassenEntfernen => 'Release to take the card out of the deck';

  @override
  String get keineKartenKategorie => 'No cards in this category.';

  @override
  String get zumDeckHinzufuegen => 'Add to deck';

  @override
  String get leeren => 'Clear';

  @override
  String get zufaelligFuellen => 'Fill randomly';

  @override
  String get speichern => 'Save';

  @override
  String deckStatus(int gesamt, int deckGroesse, int evil, int evilAnzahl) {
    return '$gesamt/$deckGroesse cards · $evil/$evilAnzahl evil';
  }

  @override
  String get deckGueltig => 'Deck is valid.';

  @override
  String get filterAlle => 'All';

  @override
  String get sortieren => 'Sort';

  @override
  String get sortKategorie => 'Category';

  @override
  String get sortSeltenheit => 'By rarity';

  @override
  String sortSlot(Object person, int nummer) {
    return 'By $person $nummer';
  }

  @override
  String get personVater => 'Father';

  @override
  String get personSohn => 'Son';

  @override
  String get personGeist => 'Holy Spirit';

  @override
  String get kategorieGebet => 'Prayer';

  @override
  String get kategorieGlauben => 'Faith';

  @override
  String get kategorieTun => 'Deeds';

  @override
  String get kategorieLehre => 'Teaching';

  @override
  String get kategorieGottesdienst => 'Worship';

  @override
  String get kategorieEvil => 'Evil';

  @override
  String get kategorieStart => 'Start';

  @override
  String get deckFehlerStartkarte =>
      'The starting card doesn’t belong in the deck — it is placed automatically.';

  @override
  String deckFehlerEvilAnzahl(int ist, int soll) {
    return '$ist of exactly $soll evil cards.';
  }

  @override
  String get deckFehlerEvilDoppelt => 'Evil cards must all be different.';

  @override
  String deckFehlerZuOft(Object name, int anzahl, int max) {
    return '“$name” is in the deck $anzahl×, at most $max allowed.';
  }

  @override
  String deckFehlerGroesse(int ist, int soll) {
    return '$ist of exactly $soll cards.';
  }

  @override
  String get losGehts => 'Let\'s go';

  @override
  String get onbWillkommenTitel => 'Welcome to BibelTradingCardGame';

  @override
  String get onbZiel =>
      'Goal: raise your holiness from 30 to 75.\nIt can never drop below 0.';

  @override
  String get onbMotto => '“Overcome evil with good.” (Romans 12:21)';

  @override
  String get onbKartenTitel => 'Every card shows 6 symbols';

  @override
  String get onbKartenText =>
      'Two symbols per person: Father, Son, Holy Spirit.';

  @override
  String get onbBunt => 'Coloured (0-2)';

  @override
  String get onbBuntText => 'Strength —\nonly counts\nthrough a hole';

  @override
  String get onbSchwarz => 'Black';

  @override
  String get onbSchwarzText => 'Weakness —\nalways counts\nwhen visible';

  @override
  String get onbLoch => 'Hole';

  @override
  String get onbLochText => 'shows the\ncard below';

  @override
  String get onbKernTitel => 'The key idea';

  @override
  String get onbKernText =>
      'Black counts AT ONCE. Coloured values do NOT count on the\ntop card — only once a later card with a hole\nreveals them.';

  @override
  String get onbVorher => 'Before';

  @override
  String get onbNachher => 'After';

  @override
  String get onbVorherPunkte => '−1 point visible';

  @override
  String get onbNachherPunkte => '+2 −1 = +1 point visible';

  @override
  String get onbKernFuss =>
      'The second card has holes exactly where the first one has symbols —\nnow the coloured value (+2) counts, and the black one (−1) still\ncounts. Evil isn’t destroyed, it is built over.';

  @override
  String get onbZugTitel => 'A turn in 4 steps';

  @override
  String get onbSchrittBauen => 'Build';

  @override
  String get onbSchrittBauenText =>
      'Place a card from your hand face up on one of your fields (optional).';

  @override
  String get onbSchrittEvil => 'Play evil';

  @override
  String get onbSchrittEvilText =>
      'Optionally play an evil card against an opponent — not in round 1, and not against someone who already got evil this round.';

  @override
  String get onbSchrittWertung => 'Scoring';

  @override
  String get onbSchrittWertungText =>
      'Happens automatically: all your fields are scored.';

  @override
  String get onbSchrittNachziehen => 'Draw';

  @override
  String get onbSchrittNachziehenText =>
      'Your hand is refilled to 5 cards automatically.';

  @override
  String get onbBereitTitel => 'Ready?';

  @override
  String get onbBereitText =>
      'At the start everyone has the card “Everyone Has Sinned” uncovered on field 1 — it costs 6 holiness per turn until it is built over.';

  @override
  String get onbBereitFuss =>
      'You can find this explanation again at any time\nvia the help button on the start screen.';

  @override
  String get verstanden => 'Got it';

  @override
  String get zugBeenden => 'End turn';

  @override
  String get jetztBauen =>
      'Pick a card from your hand and place it on one of your fields.';

  @override
  String jetztFeldWaehlen(Object name) {
    return 'Tap one of your fields to place “$name” there.';
  }

  @override
  String get jetztEvil =>
      'You may place an evil card on an opponent’s field — or end your turn.';

  @override
  String jetztEvilZiel(Object name) {
    return 'Tap an opponent’s field to place “$name” there.';
  }

  @override
  String get jetztBeenden => 'All placed? Then end your turn.';

  @override
  String jetztReaktion(Object name) {
    return '$name is under attack. You can defend with an instant card.';
  }

  @override
  String reagierenMit(Object name) {
    return 'React with “$name”';
  }

  @override
  String get nichtReagieren => 'Don’t react';

  @override
  String gegnerZugTitel(Object name) {
    return '$name’s turn:';
  }

  @override
  String gegnerLegte(Object karte, int feld) {
    return 'placed “$karte” on field $feld';
  }

  @override
  String gegnerEvil(Object karte, int feld) {
    return 'placed evil “$karte” on your field $feld';
  }

  @override
  String gegnerWertung(Object punkte) {
    return 'score $punkte';
  }

  @override
  String deineWertung(Object punkte) {
    return 'Your last score: $punkte';
  }

  @override
  String feldKurz(int nummer) {
    return 'Field $nummer';
  }

  @override
  String get personKurzVater => 'F';

  @override
  String get personKurzSohn => 'S';

  @override
  String get personKurzGeist => 'HS';

  @override
  String get keinePunkte => 'nothing visible';

  @override
  String get spickzettel => 'Rules at a glance';

  @override
  String get spickZiel => 'Goal: 75 holiness. You start with 30.';

  @override
  String get spickZug =>
      'Your turn: 1. Place a card on one of your fields. 2. If you like: place an evil card on an opponent (from round 2). 3. End your turn — your fields are scored and you draw up to 5 cards.';

  @override
  String get spickBunt => 'Coloured only counts when seen through a hole.';

  @override
  String get spickSchwarz => 'Black always counts while it is visible.';

  @override
  String get spickLoch => 'A hole lets the card below show through.';

  @override
  String get spickEvil =>
      'Against evil: place a card on top that has no hole in that spot.';

  @override
  String get hinweisErsterZug =>
      'Place a card from your hand on one of your fields — drag it or tap it. Field 1 holds “Everyone Has Sinned”: it costs you holiness every turn until you cover it.';

  @override
  String get hinweisZugBeenden =>
      'Well placed! Below each field you see what it is worth right now. Now end your turn.';

  @override
  String get hinweisWertung =>
      'After every turn your fields are scored. At the top you see where the points came from: green is plus, red is minus.';

  @override
  String get hinweisLoch =>
      'A coloured value of the card below now counts through a hole. That is how you gain holiness: put holes over coloured values!';

  @override
  String get hinweisEvilMoeglich =>
      'You have an evil card. Put it on an opponent’s field — it costs them points while it is visible. Or simply end your turn.';

  @override
  String get hinweisEvilErhalten =>
      'There is evil on one of your fields now. Put a card on top that has no holes in those spots — then the evil is covered.';

  @override
  String get hinweisSofort =>
      'You are under attack! An instant card can fend it off — you may play it now.';

  @override
  String get startErstePartie => 'First game with tips';

  @override
  String get startErstePartieText =>
      'Against an easy computer — tips appear exactly when you need them.';

  @override
  String get startSchwierigkeit => 'Difficulty';

  @override
  String get stufeLeicht => 'Easy';

  @override
  String get stufeMittel => 'Medium';

  @override
  String get stufeSchwer => 'Hard';

  @override
  String get startDeckWahl => 'Your deck';

  @override
  String get deckZufaellig => 'Random deck';

  @override
  String get deckZufaelligText =>
      'A freshly shuffled deck from all cards every game.';

  @override
  String deckEigenText(int anzahl) {
    return 'Your own deck ($anzahl cards).';
  }

  @override
  String get deckGruppeStart => 'Starter decks';

  @override
  String get deckGruppeEigen => 'Your decks';

  @override
  String get siegGelerntTitel => 'What you learned today';

  @override
  String siegRunden(int anzahl) {
    return '$anzahl rounds played';
  }

  @override
  String siegVerloren(Object name) {
    return 'This time $name won — better luck next time!';
  }

  @override
  String get phaseAbschliessen => 'Finish turn';

  @override
  String get faehigkeitVergebung =>
      'Forgiveness: evil on this field disappears.';

  @override
  String faehigkeitSegen(int wert) {
    return 'Blessing: +$wert at each of your scorings while this card is on top.';
  }

  @override
  String faehigkeitAufholen(int wert) {
    return 'Catch up: +$wert per scoring while you are behind.';
  }

  @override
  String get faehigkeitBefreiung =>
      'Freedom: +2 per scoring, and “Everyone Has Sinned” counts +1 instead of −1.';

  @override
  String get faehigkeitUmkehrung =>
      'Evil turned to good: black values under the holes count +1.';

  @override
  String faehigkeitSchutzFeld(int anzahl) {
    return 'Protection: fends off evil on this field $anzahl×.';
  }

  @override
  String faehigkeitSchutzSpieler(int anzahl) {
    return 'Protection: fends off evil on all your fields $anzahl×.';
  }

  @override
  String faehigkeitKarten(int anzahl) {
    return 'Draw $anzahl card(s) at once.';
  }

  @override
  String faehigkeitHeiligkeit(int anzahl) {
    return 'Gain $anzahl holiness at once.';
  }

  @override
  String get faehigkeitGebiet => 'New land: you get a 4th field.';

  @override
  String faehigkeitAura(int wert) {
    return 'For everyone: $wert per scoring while this card is on top.';
  }

  @override
  String get faehigkeitSonst => 'Special ability.';

  @override
  String get sofortHinweis =>
      'Instant reaction: playable when you are attacked.';

  @override
  String get lernMomentAbgewehrt => 'Attack fended off!';

  @override
  String get spaltenProfil =>
      'Column profile: light = holes, strong = values. Points come where holes lie over values in the same column.';

  @override
  String sammlungZeile(int anzahl, int arten) {
    return 'Your collection: $anzahl cards, $arten different';
  }

  @override
  String packsOeffnen(int anzahl) {
    return 'Open packs ($anzahl)';
  }

  @override
  String get packNormal => 'Pack';

  @override
  String get packSelten => 'Rare pack';

  @override
  String get packEpisch => 'Epic pack';

  @override
  String get siegBelohnung => 'Reward';

  @override
  String packOeffnenTitel(Object pack) {
    return 'Open $pack';
  }

  @override
  String get packTippen => 'Tap to reveal the next card';

  @override
  String get packNaechstes => 'Next pack';

  @override
  String get packFertig => 'Done';

  @override
  String get karteNeu => 'New!';

  @override
  String get seltenheitHaeufig => 'common';

  @override
  String get seltenheitSelten => 'rare';

  @override
  String get seltenheitEpisch => 'epic';

  @override
  String get seltenheitEinzigartig => 'unique';

  @override
  String get deckMeineKarten => 'My cards';

  @override
  String get deckFreiesSpiel =>
      'Free play — doesn’t count for your collection.';

  @override
  String get deckSammlungSpiel => 'Wins against the computer earn packs.';

  @override
  String siegNaechstesSelten(int anzahl) {
    return '$anzahl more wins until the rare pack.';
  }
}
