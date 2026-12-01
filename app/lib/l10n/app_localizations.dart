import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitel.
  ///
  /// In de, this message translates to:
  /// **'BibelTradingCardGame'**
  String get appTitel;

  /// No description provided for @sprache.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get sprache;

  /// No description provided for @spracheSystem.
  ///
  /// In de, this message translates to:
  /// **'Wie das Gerät'**
  String get spracheSystem;

  /// No description provided for @spielerName.
  ///
  /// In de, this message translates to:
  /// **'Spieler {nummer}'**
  String spielerName(int nummer);

  /// No description provided for @computerName.
  ///
  /// In de, this message translates to:
  /// **'Computer'**
  String get computerName;

  /// No description provided for @abbrechen.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get abbrechen;

  /// No description provided for @zurueck.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get zurueck;

  /// No description provided for @weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get weiter;

  /// No description provided for @ueberspringen.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get ueberspringen;

  /// No description provided for @neuesSpiel.
  ///
  /// In de, this message translates to:
  /// **'Neues Spiel'**
  String get neuesSpiel;

  /// No description provided for @startHilfe.
  ///
  /// In de, this message translates to:
  /// **'Wie spielt man?'**
  String get startHilfe;

  /// No description provided for @startLadefehler.
  ///
  /// In de, this message translates to:
  /// **'Fehler beim Laden der Kartendaten: {fehler}'**
  String startLadefehler(Object fehler);

  /// No description provided for @startKartenGeladen.
  ///
  /// In de, this message translates to:
  /// **'{anzahl} Karten geladen (Set {set})'**
  String startKartenGeladen(int anzahl, Object set);

  /// No description provided for @startFortsetzen.
  ///
  /// In de, this message translates to:
  /// **'Spiel fortsetzen'**
  String get startFortsetzen;

  /// No description provided for @startHotseat.
  ///
  /// In de, this message translates to:
  /// **'Neues Hotseat-Spiel (2 Spieler)'**
  String get startHotseat;

  /// No description provided for @startGegenComputer.
  ///
  /// In de, this message translates to:
  /// **'Gegen den Computer spielen'**
  String get startGegenComputer;

  /// No description provided for @startDeckBearbeiten.
  ///
  /// In de, this message translates to:
  /// **'Eigenes Deck bearbeiten'**
  String get startDeckBearbeiten;

  /// No description provided for @siegGewinnt.
  ///
  /// In de, this message translates to:
  /// **'{name} gewinnt!'**
  String siegGewinnt(Object name);

  /// No description provided for @siegHeiligkeit.
  ///
  /// In de, this message translates to:
  /// **'Heiligkeit: {wert}'**
  String siegHeiligkeit(int wert);

  /// No description provided for @siegZeile.
  ///
  /// In de, this message translates to:
  /// **'{name}: {wert} Heiligkeit'**
  String siegZeile(Object name, int wert);

  /// No description provided for @uebergabeWertung.
  ///
  /// In de, this message translates to:
  /// **'Wertung: {punkte} Heiligkeit'**
  String uebergabeWertung(Object punkte);

  /// No description provided for @uebergabeGlobal.
  ///
  /// In de, this message translates to:
  /// **'Globale Effekte: {punkte}'**
  String uebergabeGlobal(Object punkte);

  /// No description provided for @uebergabeGeraet.
  ///
  /// In de, this message translates to:
  /// **'Gerät an {name} geben'**
  String uebergabeGeraet(Object name);

  /// No description provided for @uebergabeWeiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter, ich bin {name}'**
  String uebergabeWeiter(Object name);

  /// No description provided for @phaseBauen.
  ///
  /// In de, this message translates to:
  /// **'Bauen'**
  String get phaseBauen;

  /// No description provided for @phaseEvil.
  ///
  /// In de, this message translates to:
  /// **'Evil spielen (optional)'**
  String get phaseEvil;

  /// No description provided for @phaseReaktion.
  ///
  /// In de, this message translates to:
  /// **'Reaktion auf Evil'**
  String get phaseReaktion;

  /// No description provided for @bauenUeberspringen.
  ///
  /// In de, this message translates to:
  /// **'Bauen überspringen'**
  String get bauenUeberspringen;

  /// No description provided for @bauenUeberspringenFrage.
  ///
  /// In de, this message translates to:
  /// **'Bauen überspringen?'**
  String get bauenUeberspringenFrage;

  /// No description provided for @bauenUeberspringenText.
  ///
  /// In de, this message translates to:
  /// **'Du legst diese Runde keine Karte an. Die Auslage bleibt, wie sie ist — und bringt entsprechend weniger Heiligkeit.'**
  String get bauenUeberspringenText;

  /// No description provided for @reaktionTitel.
  ///
  /// In de, this message translates to:
  /// **'Evil-Angriff auf {name}! Reaktion mit Sofort-Karte möglich.'**
  String reaktionTitel(Object name);

  /// No description provided for @regelSonstiges.
  ///
  /// In de, this message translates to:
  /// **'Dieser Zug ist nicht erlaubt.'**
  String get regelSonstiges;

  /// No description provided for @regelFalschePhase.
  ///
  /// In de, this message translates to:
  /// **'Das geht in diesem Schritt nicht.'**
  String get regelFalschePhase;

  /// No description provided for @regelEvilErsteRunde.
  ///
  /// In de, this message translates to:
  /// **'In der ersten Runde darf noch niemand Evil spielen.'**
  String get regelEvilErsteRunde;

  /// No description provided for @regelEvilAufSichSelbst.
  ///
  /// In de, this message translates to:
  /// **'Evil kannst du nicht auf dich selbst spielen.'**
  String get regelEvilAufSichSelbst;

  /// No description provided for @regelEvilBereitsErhalten.
  ///
  /// In de, this message translates to:
  /// **'Dieser Spieler hat diese Runde schon eine Evil-Karte bekommen.'**
  String get regelEvilBereitsErhalten;

  /// No description provided for @regelGebietserweiterung.
  ///
  /// In de, this message translates to:
  /// **'Jeder darf sein Gebiet nur einmal erweitern.'**
  String get regelGebietserweiterung;

  /// No description provided for @regelNurSofort.
  ///
  /// In de, this message translates to:
  /// **'Nur Sofort-Karten können als Reaktion gespielt werden.'**
  String get regelNurSofort;

  /// No description provided for @handAnzahl.
  ///
  /// In de, this message translates to:
  /// **'Hand {anzahl}'**
  String handAnzahl(int anzahl);

  /// No description provided for @stapelLeer.
  ///
  /// In de, this message translates to:
  /// **'leer'**
  String get stapelLeer;

  /// No description provided for @deckLeer.
  ///
  /// In de, this message translates to:
  /// **'Deck leer'**
  String get deckLeer;

  /// No description provided for @imDeck.
  ///
  /// In de, this message translates to:
  /// **'{anzahl} im Deck'**
  String imDeck(int anzahl);

  /// No description provided for @keineHandkarten.
  ///
  /// In de, this message translates to:
  /// **'keine Handkarten'**
  String get keineHandkarten;

  /// No description provided for @neuesDeck.
  ///
  /// In de, this message translates to:
  /// **'Neues Deck'**
  String get neuesDeck;

  /// No description provided for @neuesDeckMenu.
  ///
  /// In de, this message translates to:
  /// **'Neues Deck…'**
  String get neuesDeckMenu;

  /// No description provided for @deckNameVorschlag.
  ///
  /// In de, this message translates to:
  /// **'Deck {nummer}'**
  String deckNameVorschlag(int nummer);

  /// No description provided for @anlegen.
  ///
  /// In de, this message translates to:
  /// **'Anlegen'**
  String get anlegen;

  /// No description provided for @deckUmbenennen.
  ///
  /// In de, this message translates to:
  /// **'Deck umbenennen'**
  String get deckUmbenennen;

  /// No description provided for @umbenennen.
  ///
  /// In de, this message translates to:
  /// **'Umbenennen'**
  String get umbenennen;

  /// No description provided for @deckLoeschen.
  ///
  /// In de, this message translates to:
  /// **'Deck löschen'**
  String get deckLoeschen;

  /// No description provided for @deckLoeschenFrage.
  ///
  /// In de, this message translates to:
  /// **'Deck löschen?'**
  String get deckLoeschenFrage;

  /// No description provided for @deckLoeschenText.
  ///
  /// In de, this message translates to:
  /// **'„{name}\" wird endgültig gelöscht.'**
  String deckLoeschenText(Object name);

  /// No description provided for @loeschen.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get loeschen;

  /// No description provided for @deckWechseln.
  ///
  /// In de, this message translates to:
  /// **'Deck wechseln'**
  String get deckWechseln;

  /// No description provided for @deckGespeichert.
  ///
  /// In de, this message translates to:
  /// **'Deck gespeichert.'**
  String get deckGespeichert;

  /// No description provided for @ausDemDeckNehmen.
  ///
  /// In de, this message translates to:
  /// **'Aus dem Deck nehmen'**
  String get ausDemDeckNehmen;

  /// No description provided for @insDeckLegen.
  ///
  /// In de, this message translates to:
  /// **'Ins Deck legen'**
  String get insDeckLegen;

  /// No description provided for @maximumErreicht.
  ///
  /// In de, this message translates to:
  /// **'Maximum erreicht'**
  String get maximumErreicht;

  /// No description provided for @deinDeck.
  ///
  /// In de, this message translates to:
  /// **'Dein Deck'**
  String get deinDeck;

  /// No description provided for @deckLeerTitel.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Karten im Deck.'**
  String get deckLeerTitel;

  /// No description provided for @deckLeerHinweis.
  ///
  /// In de, this message translates to:
  /// **'Zieh Karten von unten nach oben hierher.'**
  String get deckLeerHinweis;

  /// No description provided for @ausDeckEntfernen.
  ///
  /// In de, this message translates to:
  /// **'Aus dem Deck entfernen'**
  String get ausDeckEntfernen;

  /// No description provided for @alleKarten.
  ///
  /// In de, this message translates to:
  /// **'Alle Karten'**
  String get alleKarten;

  /// No description provided for @loslassenEntfernen.
  ///
  /// In de, this message translates to:
  /// **'Loslassen, um die Karte aus dem Deck zu nehmen'**
  String get loslassenEntfernen;

  /// No description provided for @keineKartenKategorie.
  ///
  /// In de, this message translates to:
  /// **'Keine Karten in dieser Kategorie.'**
  String get keineKartenKategorie;

  /// No description provided for @zumDeckHinzufuegen.
  ///
  /// In de, this message translates to:
  /// **'Zum Deck hinzufügen'**
  String get zumDeckHinzufuegen;

  /// No description provided for @leeren.
  ///
  /// In de, this message translates to:
  /// **'Leeren'**
  String get leeren;

  /// No description provided for @zufaelligFuellen.
  ///
  /// In de, this message translates to:
  /// **'Zufällig füllen'**
  String get zufaelligFuellen;

  /// No description provided for @speichern.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get speichern;

  /// No description provided for @deckStatus.
  ///
  /// In de, this message translates to:
  /// **'{gesamt}/{deckGroesse} Karten · {evil}/{evilAnzahl} Evil'**
  String deckStatus(int gesamt, int deckGroesse, int evil, int evilAnzahl);

  /// No description provided for @deckGueltig.
  ///
  /// In de, this message translates to:
  /// **'Deck ist gültig.'**
  String get deckGueltig;

  /// No description provided for @filterAlle.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get filterAlle;

  /// No description provided for @sortieren.
  ///
  /// In de, this message translates to:
  /// **'Sortieren'**
  String get sortieren;

  /// No description provided for @sortKategorie.
  ///
  /// In de, this message translates to:
  /// **'Kategorie'**
  String get sortKategorie;

  /// No description provided for @sortSeltenheit.
  ///
  /// In de, this message translates to:
  /// **'Nach Seltenheit'**
  String get sortSeltenheit;

  /// No description provided for @sortSlot.
  ///
  /// In de, this message translates to:
  /// **'Nach {person} {nummer}'**
  String sortSlot(Object person, int nummer);

  /// No description provided for @personVater.
  ///
  /// In de, this message translates to:
  /// **'Vater'**
  String get personVater;

  /// No description provided for @personSohn.
  ///
  /// In de, this message translates to:
  /// **'Sohn'**
  String get personSohn;

  /// No description provided for @personGeist.
  ///
  /// In de, this message translates to:
  /// **'Heiliger Geist'**
  String get personGeist;

  /// No description provided for @kategorieGebet.
  ///
  /// In de, this message translates to:
  /// **'Gebet'**
  String get kategorieGebet;

  /// No description provided for @kategorieGlauben.
  ///
  /// In de, this message translates to:
  /// **'Glauben'**
  String get kategorieGlauben;

  /// No description provided for @kategorieTun.
  ///
  /// In de, this message translates to:
  /// **'Tun'**
  String get kategorieTun;

  /// No description provided for @kategorieLehre.
  ///
  /// In de, this message translates to:
  /// **'Lehre'**
  String get kategorieLehre;

  /// No description provided for @kategorieGottesdienst.
  ///
  /// In de, this message translates to:
  /// **'Gottesdienst'**
  String get kategorieGottesdienst;

  /// No description provided for @kategorieEvil.
  ///
  /// In de, this message translates to:
  /// **'Evil'**
  String get kategorieEvil;

  /// No description provided for @kategorieStart.
  ///
  /// In de, this message translates to:
  /// **'Start'**
  String get kategorieStart;

  /// No description provided for @deckFehlerStartkarte.
  ///
  /// In de, this message translates to:
  /// **'Die Startkarte gehört nicht ins Deck, sie liegt automatisch aus.'**
  String get deckFehlerStartkarte;

  /// No description provided for @deckFehlerEvilAnzahl.
  ///
  /// In de, this message translates to:
  /// **'{ist} von genau {soll} Evil-Karten.'**
  String deckFehlerEvilAnzahl(int ist, int soll);

  /// No description provided for @deckFehlerEvilDoppelt.
  ///
  /// In de, this message translates to:
  /// **'Evil-Karten müssen alle unterschiedlich sein.'**
  String get deckFehlerEvilDoppelt;

  /// No description provided for @deckFehlerZuOft.
  ///
  /// In de, this message translates to:
  /// **'„{name}\" {anzahl}× im Deck, erlaubt sind höchstens {max}.'**
  String deckFehlerZuOft(Object name, int anzahl, int max);

  /// No description provided for @deckFehlerGroesse.
  ///
  /// In de, this message translates to:
  /// **'{ist} von genau {soll} Karten.'**
  String deckFehlerGroesse(int ist, int soll);

  /// No description provided for @losGehts.
  ///
  /// In de, this message translates to:
  /// **'Los geht\'s'**
  String get losGehts;

  /// No description provided for @onbWillkommenTitel.
  ///
  /// In de, this message translates to:
  /// **'Willkommen bei BibelTradingCardGame'**
  String get onbWillkommenTitel;

  /// No description provided for @onbZiel.
  ///
  /// In de, this message translates to:
  /// **'Ziel: Bringe deine Heiligkeit von 30 auf 75.\nSie kann nie unter 0 fallen.'**
  String get onbZiel;

  /// No description provided for @onbMotto.
  ///
  /// In de, this message translates to:
  /// **'„Überwinde das Böse mit Gutem.\" (Röm 12,21)'**
  String get onbMotto;

  /// No description provided for @onbKartenTitel.
  ///
  /// In de, this message translates to:
  /// **'Jede Karte zeigt 6 Symbole'**
  String get onbKartenTitel;

  /// No description provided for @onbKartenText.
  ///
  /// In de, this message translates to:
  /// **'Zwei Symbole je Person: Vater, Sohn, Heiliger Geist.'**
  String get onbKartenText;

  /// No description provided for @onbBunt.
  ///
  /// In de, this message translates to:
  /// **'Bunt (0-2)'**
  String get onbBunt;

  /// No description provided for @onbBuntText.
  ///
  /// In de, this message translates to:
  /// **'Stärke —\nzählt nur\ndurch ein Loch'**
  String get onbBuntText;

  /// No description provided for @onbSchwarz.
  ///
  /// In de, this message translates to:
  /// **'Schwarz'**
  String get onbSchwarz;

  /// No description provided for @onbSchwarzText.
  ///
  /// In de, this message translates to:
  /// **'Schwäche —\nzählt immer,\nsobald sichtbar'**
  String get onbSchwarzText;

  /// No description provided for @onbLoch.
  ///
  /// In de, this message translates to:
  /// **'Loch'**
  String get onbLoch;

  /// No description provided for @onbLochText.
  ///
  /// In de, this message translates to:
  /// **'zeigt die\nKarte darunter'**
  String get onbLochText;

  /// No description provided for @onbKernTitel.
  ///
  /// In de, this message translates to:
  /// **'Das Kernprinzip'**
  String get onbKernTitel;

  /// No description provided for @onbKernText.
  ///
  /// In de, this message translates to:
  /// **'Schwarz zählt SOFORT. Bunte Werte zählen NICHT auf der\nobersten Karte — erst wenn später eine Karte mit Loch\nsie freilegt.'**
  String get onbKernText;

  /// No description provided for @onbVorher.
  ///
  /// In de, this message translates to:
  /// **'Vorher'**
  String get onbVorher;

  /// No description provided for @onbNachher.
  ///
  /// In de, this message translates to:
  /// **'Nachher'**
  String get onbNachher;

  /// No description provided for @onbVorherPunkte.
  ///
  /// In de, this message translates to:
  /// **'−1 Punkt sichtbar'**
  String get onbVorherPunkte;

  /// No description provided for @onbNachherPunkte.
  ///
  /// In de, this message translates to:
  /// **'+2 −1 = +1 Punkt sichtbar'**
  String get onbNachherPunkte;

  /// No description provided for @onbKernFuss.
  ///
  /// In de, this message translates to:
  /// **'Die zweite Karte hat Löcher genau an den Stellen der ersten —\njetzt zählt der bunte Wert (+2), und der schwarze (−1) zählt\nimmer noch. Böses wird nicht zerstört, sondern überbaut.'**
  String get onbKernFuss;

  /// No description provided for @onbZugTitel.
  ///
  /// In de, this message translates to:
  /// **'Ein Zug in 4 Schritten'**
  String get onbZugTitel;

  /// No description provided for @onbSchrittBauen.
  ///
  /// In de, this message translates to:
  /// **'Bauen'**
  String get onbSchrittBauen;

  /// No description provided for @onbSchrittBauenText.
  ///
  /// In de, this message translates to:
  /// **'Eine Handkarte offen auf eines deiner Felder legen (optional).'**
  String get onbSchrittBauenText;

  /// No description provided for @onbSchrittEvil.
  ///
  /// In de, this message translates to:
  /// **'Evil spielen'**
  String get onbSchrittEvil;

  /// No description provided for @onbSchrittEvilText.
  ///
  /// In de, this message translates to:
  /// **'Optional eine Evil-Karte gegen einen Mitspieler — nicht in Runde 1, nicht gegen jemanden, der diese Runde schon Evil bekam.'**
  String get onbSchrittEvilText;

  /// No description provided for @onbSchrittWertung.
  ///
  /// In de, this message translates to:
  /// **'Wertung'**
  String get onbSchrittWertung;

  /// No description provided for @onbSchrittWertungText.
  ///
  /// In de, this message translates to:
  /// **'Läuft automatisch: alle deine Felder werden gewertet.'**
  String get onbSchrittWertungText;

  /// No description provided for @onbSchrittNachziehen.
  ///
  /// In de, this message translates to:
  /// **'Nachziehen'**
  String get onbSchrittNachziehen;

  /// No description provided for @onbSchrittNachziehenText.
  ///
  /// In de, this message translates to:
  /// **'Du füllst deine Hand automatisch auf 5 Karten auf.'**
  String get onbSchrittNachziehenText;

  /// No description provided for @onbBereitTitel.
  ///
  /// In de, this message translates to:
  /// **'Bereit?'**
  String get onbBereitTitel;

  /// No description provided for @onbBereitText.
  ///
  /// In de, this message translates to:
  /// **'Am Anfang liegt bei jedem die Karte „Alle sind Sünder\" unbedeckt auf Feld 1 — sie kostet 6 Heiligkeit pro Zug, bis sie überbaut wird.'**
  String get onbBereitText;

  /// No description provided for @onbBereitFuss.
  ///
  /// In de, this message translates to:
  /// **'Diese Erklärung findest du jederzeit wieder über den\nHilfe-Button auf dem Startbildschirm.'**
  String get onbBereitFuss;

  /// No description provided for @verstanden.
  ///
  /// In de, this message translates to:
  /// **'Verstanden'**
  String get verstanden;

  /// No description provided for @zugBeenden.
  ///
  /// In de, this message translates to:
  /// **'Zug beenden'**
  String get zugBeenden;

  /// No description provided for @jetztBauen.
  ///
  /// In de, this message translates to:
  /// **'Wähle eine Karte aus deiner Hand und lege sie auf eines deiner Felder.'**
  String get jetztBauen;

  /// No description provided for @jetztFeldWaehlen.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf eines deiner Felder, um „{name}\" dorthin zu legen.'**
  String jetztFeldWaehlen(Object name);

  /// No description provided for @jetztEvil.
  ///
  /// In de, this message translates to:
  /// **'Du darfst eine Evil-Karte auf ein Feld deines Gegners legen — oder den Zug beenden.'**
  String get jetztEvil;

  /// No description provided for @jetztEvilZiel.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf ein Feld deines Gegners, um „{name}\" dorthin zu legen.'**
  String jetztEvilZiel(Object name);

  /// No description provided for @jetztBeenden.
  ///
  /// In de, this message translates to:
  /// **'Fertig gelegt? Dann beende den Zug.'**
  String get jetztBeenden;

  /// No description provided for @jetztReaktion.
  ///
  /// In de, this message translates to:
  /// **'{name} wird angegriffen. Mit einer Sofort-Karte kannst du dich wehren.'**
  String jetztReaktion(Object name);

  /// No description provided for @reagierenMit.
  ///
  /// In de, this message translates to:
  /// **'Reagieren mit „{name}\"'**
  String reagierenMit(Object name);

  /// No description provided for @nichtReagieren.
  ///
  /// In de, this message translates to:
  /// **'Nicht reagieren'**
  String get nichtReagieren;

  /// No description provided for @gegnerZugTitel.
  ///
  /// In de, this message translates to:
  /// **'{name} war dran:'**
  String gegnerZugTitel(Object name);

  /// No description provided for @gegnerLegte.
  ///
  /// In de, this message translates to:
  /// **'legte „{karte}\" auf Feld {feld}'**
  String gegnerLegte(Object karte, int feld);

  /// No description provided for @gegnerEvil.
  ///
  /// In de, this message translates to:
  /// **'legte Evil „{karte}\" auf dein Feld {feld}'**
  String gegnerEvil(Object karte, int feld);

  /// No description provided for @gegnerWertung.
  ///
  /// In de, this message translates to:
  /// **'Wertung {punkte}'**
  String gegnerWertung(Object punkte);

  /// No description provided for @deineWertung.
  ///
  /// In de, this message translates to:
  /// **'Deine letzte Wertung: {punkte}'**
  String deineWertung(Object punkte);

  /// No description provided for @feldKurz.
  ///
  /// In de, this message translates to:
  /// **'Feld {nummer}'**
  String feldKurz(int nummer);

  /// No description provided for @personKurzVater.
  ///
  /// In de, this message translates to:
  /// **'V'**
  String get personKurzVater;

  /// No description provided for @personKurzSohn.
  ///
  /// In de, this message translates to:
  /// **'S'**
  String get personKurzSohn;

  /// No description provided for @personKurzGeist.
  ///
  /// In de, this message translates to:
  /// **'G'**
  String get personKurzGeist;

  /// No description provided for @keinePunkte.
  ///
  /// In de, this message translates to:
  /// **'nichts sichtbar'**
  String get keinePunkte;

  /// No description provided for @spickzettel.
  ///
  /// In de, this message translates to:
  /// **'Regeln auf einen Blick'**
  String get spickzettel;

  /// No description provided for @spickZiel.
  ///
  /// In de, this message translates to:
  /// **'Ziel: 75 Heiligkeit. Du startest mit 30.'**
  String get spickZiel;

  /// No description provided for @spickZug.
  ///
  /// In de, this message translates to:
  /// **'Dein Zug: 1. Eine Karte auf ein eigenes Feld legen. 2. Wenn du willst: eine Evil-Karte beim Gegner ablegen (ab Runde 2). 3. Zug beenden — deine Felder werden gewertet, du ziehst auf 5 Karten nach.'**
  String get spickZug;

  /// No description provided for @spickBunt.
  ///
  /// In de, this message translates to:
  /// **'Bunt zählt nur, wenn du es durch ein Loch siehst.'**
  String get spickBunt;

  /// No description provided for @spickSchwarz.
  ///
  /// In de, this message translates to:
  /// **'Schwarz zählt immer, solange es sichtbar ist.'**
  String get spickSchwarz;

  /// No description provided for @spickLoch.
  ///
  /// In de, this message translates to:
  /// **'Ein Loch lässt die Karte darunter durchscheinen.'**
  String get spickLoch;

  /// No description provided for @spickEvil.
  ///
  /// In de, this message translates to:
  /// **'Gegen Evil hilft: eine Karte darüberlegen, die an dieser Stelle kein Loch hat.'**
  String get spickEvil;

  /// No description provided for @hinweisErsterZug.
  ///
  /// In de, this message translates to:
  /// **'Lege eine Karte aus deiner Hand auf eines deiner Felder — ziehen oder antippen. Auf Feld 1 liegt „Alle sind Sünder\": Sie kostet dich jeden Zug Heiligkeit, bis du sie zudeckst.'**
  String get hinweisErsterZug;

  /// No description provided for @hinweisZugBeenden.
  ///
  /// In de, this message translates to:
  /// **'Gut gelegt! Unter jedem Feld siehst du, was es gerade bringt. Beende jetzt den Zug.'**
  String get hinweisZugBeenden;

  /// No description provided for @hinweisWertung.
  ///
  /// In de, this message translates to:
  /// **'Nach jedem Zug werden deine Felder gewertet. Oben steht, woher die Punkte kamen: Grün ist Plus, Rot ist Minus.'**
  String get hinweisWertung;

  /// No description provided for @hinweisLoch.
  ///
  /// In de, this message translates to:
  /// **'Durch ein Loch zählt jetzt ein bunter Wert der Karte darunter. So sammelst du Heiligkeit: Löcher über bunte Werte legen!'**
  String get hinweisLoch;

  /// No description provided for @hinweisEvilMoeglich.
  ///
  /// In de, this message translates to:
  /// **'Du hast eine Evil-Karte. Leg sie auf ein Feld deines Gegners — sie kostet ihn Punkte, solange sie sichtbar ist. Oder beende einfach den Zug.'**
  String get hinweisEvilMoeglich;

  /// No description provided for @hinweisEvilErhalten.
  ///
  /// In de, this message translates to:
  /// **'Auf einem deiner Felder liegt jetzt Evil. Leg eine Karte darüber, die an diesen Stellen kein Loch hat — dann ist das Böse zugedeckt.'**
  String get hinweisEvilErhalten;

  /// No description provided for @hinweisSofort.
  ///
  /// In de, this message translates to:
  /// **'Du wirst angegriffen! Eine Sofort-Karte kann den Angriff abwehren — du darfst sie jetzt spielen.'**
  String get hinweisSofort;

  /// No description provided for @startErstePartie.
  ///
  /// In de, this message translates to:
  /// **'Erste Partie mit Tipps'**
  String get startErstePartie;

  /// No description provided for @startErstePartieText.
  ///
  /// In de, this message translates to:
  /// **'Gegen einen leichten Computer — Tipps erscheinen genau dann, wenn du sie brauchst.'**
  String get startErstePartieText;

  /// No description provided for @startSchwierigkeit.
  ///
  /// In de, this message translates to:
  /// **'Schwierigkeit'**
  String get startSchwierigkeit;

  /// No description provided for @stufeLeicht.
  ///
  /// In de, this message translates to:
  /// **'Leicht'**
  String get stufeLeicht;

  /// No description provided for @stufeMittel.
  ///
  /// In de, this message translates to:
  /// **'Mittel'**
  String get stufeMittel;

  /// No description provided for @stufeSchwer.
  ///
  /// In de, this message translates to:
  /// **'Schwer'**
  String get stufeSchwer;

  /// No description provided for @startDeckWahl.
  ///
  /// In de, this message translates to:
  /// **'Dein Deck'**
  String get startDeckWahl;

  /// No description provided for @deckZufaellig.
  ///
  /// In de, this message translates to:
  /// **'Zufälliges Deck'**
  String get deckZufaellig;

  /// No description provided for @deckZufaelligText.
  ///
  /// In de, this message translates to:
  /// **'Jede Partie ein neu gemischtes Deck aus allen Karten.'**
  String get deckZufaelligText;

  /// No description provided for @deckEigenText.
  ///
  /// In de, this message translates to:
  /// **'Dein selbst gebautes Deck ({anzahl} Karten).'**
  String deckEigenText(int anzahl);

  /// No description provided for @deckGruppeStart.
  ///
  /// In de, this message translates to:
  /// **'Startdecks'**
  String get deckGruppeStart;

  /// No description provided for @deckGruppeEigen.
  ///
  /// In de, this message translates to:
  /// **'Eigene Decks'**
  String get deckGruppeEigen;

  /// No description provided for @siegGelerntTitel.
  ///
  /// In de, this message translates to:
  /// **'Das hast du heute gelernt'**
  String get siegGelerntTitel;

  /// No description provided for @siegRunden.
  ///
  /// In de, this message translates to:
  /// **'{anzahl} Runden gespielt'**
  String siegRunden(int anzahl);

  /// No description provided for @siegVerloren.
  ///
  /// In de, this message translates to:
  /// **'Diesmal hat {name} gewonnen — beim nächsten Mal klappt es!'**
  String siegVerloren(Object name);

  /// No description provided for @phaseAbschliessen.
  ///
  /// In de, this message translates to:
  /// **'Zug abschließen'**
  String get phaseAbschliessen;

  /// No description provided for @faehigkeitVergebung.
  ///
  /// In de, this message translates to:
  /// **'Vergebung: Evil auf diesem Feld verschwindet.'**
  String get faehigkeitVergebung;

  /// No description provided for @faehigkeitSegen.
  ///
  /// In de, this message translates to:
  /// **'Segen: +{wert} bei jeder deiner Wertungen, solange die Karte oben liegt.'**
  String faehigkeitSegen(int wert);

  /// No description provided for @faehigkeitAufholen.
  ///
  /// In de, this message translates to:
  /// **'Aufholen: +{wert} je Wertung, solange du zurückliegst.'**
  String faehigkeitAufholen(int wert);

  /// No description provided for @faehigkeitBefreiung.
  ///
  /// In de, this message translates to:
  /// **'Befreiung: +2 je Wertung, und „Alle sind Sünder\" zählt +1 statt −1.'**
  String get faehigkeitBefreiung;

  /// No description provided for @faehigkeitUmkehrung.
  ///
  /// In de, this message translates to:
  /// **'Böses wird gut: schwarze Werte unter den Löchern zählen +1.'**
  String get faehigkeitUmkehrung;

  /// No description provided for @faehigkeitSchutzFeld.
  ///
  /// In de, this message translates to:
  /// **'Schutz: wehrt {anzahl}× Evil auf diesem Feld ab.'**
  String faehigkeitSchutzFeld(int anzahl);

  /// No description provided for @faehigkeitSchutzSpieler.
  ///
  /// In de, this message translates to:
  /// **'Schutz: wehrt {anzahl}× Evil auf allen deinen Feldern ab.'**
  String faehigkeitSchutzSpieler(int anzahl);

  /// No description provided for @faehigkeitKarten.
  ///
  /// In de, this message translates to:
  /// **'Ziehe sofort {anzahl} Karte(n).'**
  String faehigkeitKarten(int anzahl);

  /// No description provided for @faehigkeitHeiligkeit.
  ///
  /// In de, this message translates to:
  /// **'Sofort +{anzahl} Heiligkeit.'**
  String faehigkeitHeiligkeit(int anzahl);

  /// No description provided for @faehigkeitGebiet.
  ///
  /// In de, this message translates to:
  /// **'Neues Land: du bekommst ein 4. Feld.'**
  String get faehigkeitGebiet;

  /// No description provided for @faehigkeitAura.
  ///
  /// In de, this message translates to:
  /// **'Für alle: {wert} je Wertung, solange die Karte oben liegt.'**
  String faehigkeitAura(int wert);

  /// No description provided for @faehigkeitSonst.
  ///
  /// In de, this message translates to:
  /// **'Besondere Fähigkeit.'**
  String get faehigkeitSonst;

  /// No description provided for @sofortHinweis.
  ///
  /// In de, this message translates to:
  /// **'Sofort-Reaktion: spielbar, wenn du angegriffen wirst.'**
  String get sofortHinweis;

  /// No description provided for @lernMomentAbgewehrt.
  ///
  /// In de, this message translates to:
  /// **'Angriff abgewehrt!'**
  String get lernMomentAbgewehrt;

  /// No description provided for @spaltenProfil.
  ///
  /// In de, this message translates to:
  /// **'Spalten-Profil: hell = Löcher, kräftig = Werte. Punkte gibt es, wo Löcher über Werten derselben Spalte liegen.'**
  String get spaltenProfil;

  /// No description provided for @sammlungZeile.
  ///
  /// In de, this message translates to:
  /// **'Deine Sammlung: {anzahl} Karten, {arten} verschiedene'**
  String sammlungZeile(int anzahl, int arten);

  /// No description provided for @packsOeffnen.
  ///
  /// In de, this message translates to:
  /// **'Packs öffnen ({anzahl})'**
  String packsOeffnen(int anzahl);

  /// No description provided for @packNormal.
  ///
  /// In de, this message translates to:
  /// **'Pack'**
  String get packNormal;

  /// No description provided for @packSelten.
  ///
  /// In de, this message translates to:
  /// **'Seltenes Pack'**
  String get packSelten;

  /// No description provided for @packEpisch.
  ///
  /// In de, this message translates to:
  /// **'Episches Pack'**
  String get packEpisch;

  /// No description provided for @siegBelohnung.
  ///
  /// In de, this message translates to:
  /// **'Belohnung'**
  String get siegBelohnung;

  /// No description provided for @packOeffnenTitel.
  ///
  /// In de, this message translates to:
  /// **'{pack} öffnen'**
  String packOeffnenTitel(Object pack);

  /// No description provided for @packTippen.
  ///
  /// In de, this message translates to:
  /// **'Tippe, um die nächste Karte aufzudecken'**
  String get packTippen;

  /// No description provided for @packNaechstes.
  ///
  /// In de, this message translates to:
  /// **'Nächstes Pack'**
  String get packNaechstes;

  /// No description provided for @packFertig.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get packFertig;

  /// No description provided for @karteNeu.
  ///
  /// In de, this message translates to:
  /// **'Neu!'**
  String get karteNeu;

  /// No description provided for @seltenheitHaeufig.
  ///
  /// In de, this message translates to:
  /// **'häufig'**
  String get seltenheitHaeufig;

  /// No description provided for @seltenheitSelten.
  ///
  /// In de, this message translates to:
  /// **'selten'**
  String get seltenheitSelten;

  /// No description provided for @seltenheitEpisch.
  ///
  /// In de, this message translates to:
  /// **'episch'**
  String get seltenheitEpisch;

  /// No description provided for @seltenheitEinzigartig.
  ///
  /// In de, this message translates to:
  /// **'einzigartig'**
  String get seltenheitEinzigartig;

  /// No description provided for @deckMeineKarten.
  ///
  /// In de, this message translates to:
  /// **'Meine Karten'**
  String get deckMeineKarten;

  /// No description provided for @deckFreiesSpiel.
  ///
  /// In de, this message translates to:
  /// **'Freies Spiel — zählt nicht für deine Sammlung.'**
  String get deckFreiesSpiel;

  /// No description provided for @deckSammlungSpiel.
  ///
  /// In de, this message translates to:
  /// **'Siege gegen den Computer bringen Packs.'**
  String get deckSammlungSpiel;

  /// No description provided for @siegNaechstesSelten.
  ///
  /// In de, this message translates to:
  /// **'Noch {anzahl} Siege bis zum seltenen Pack.'**
  String siegNaechstesSelten(int anzahl);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
