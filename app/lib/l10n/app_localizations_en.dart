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
  String startDeckAktiv(Object name, int anzahl) {
    return 'Deck “$name” active ($anzahl cards) — player 1 plays with it.';
  }

  @override
  String get startKeinDeck => 'No deck saved — player 1 gets a random one.';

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
  String uebergabeFeld(int nummer, Object punkte) {
    return 'Field $nummer: $punkte';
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
  String get hinweisBauen => 'Drag a card onto one of your fields, or tap it.';

  @override
  String get hinweisEvil =>
      'Drag an evil card onto an opponent’s field (optional).';

  @override
  String get bauenUeberspringen => 'Skip building';

  @override
  String get evilUeberspringen => 'Skip evil';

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
  String get passen => 'Pass';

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
      'Goal: raise your holiness from 30 to 100.\nIt can never drop below 0.';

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
}
