import 'package:btcg_engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nKontext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Sprachcode für Kartentexte (`de`, `en`) — folgt der App-Sprache.
  String get kartenSprache => Localizations.localeOf(this).languageCode;
}

/// Vom Spieler gewählte Sprache; `null` = wie das Gerät. Wird über
/// [HydratedBloc.storage] gespeichert, damit die Wahl einen Neustart
/// übersteht.
final ValueNotifier<Locale?> gewaehlteSprache = ValueNotifier(null);

const String _speicherSchluessel = 'Sprache';

void ladeGewaehlteSprache() {
  final code = HydratedBloc.storage.read(_speicherSchluessel) as String?;
  gewaehlteSprache.value = code == null ? null : Locale(code);
}

Future<void> setzeSprache(Locale? sprache) async {
  gewaehlteSprache.value = sprache;
  if (sprache == null) {
    await HydratedBloc.storage.delete(_speicherSchluessel);
  } else {
    await HydratedBloc.storage.write(_speicherSchluessel, sprache.languageCode);
  }
}

String kategorieName(AppLocalizations l, Kategorie k) => switch (k) {
  Kategorie.gebet => l.kategorieGebet,
  Kategorie.glauben => l.kategorieGlauben,
  Kategorie.tun => l.kategorieTun,
  Kategorie.lehre => l.kategorieLehre,
  Kategorie.gottesdienst => l.kategorieGottesdienst,
  Kategorie.evil => l.kategorieEvil,
  Kategorie.start => l.kategorieStart,
};

String regelText(
  AppLocalizations l,
  RegelVerstossGrund grund,
) => switch (grund) {
  RegelVerstossGrund.sonstiges => l.regelSonstiges,
  RegelVerstossGrund.falschePhase => l.regelFalschePhase,
  RegelVerstossGrund.evilErsteRunde => l.regelEvilErsteRunde,
  RegelVerstossGrund.evilAufSichSelbst => l.regelEvilAufSichSelbst,
  RegelVerstossGrund.evilBereitsErhalten => l.regelEvilBereitsErhalten,
  RegelVerstossGrund.gebietserweiterungBegrenzt => l.regelGebietserweiterung,
  RegelVerstossGrund.nurSofortKarten => l.regelNurSofort,
};

String deckFehlerText(AppLocalizations l, DeckFehler f) => switch (f) {
  StartkarteImDeck() => l.deckFehlerStartkarte,
  FalscheEvilAnzahl(:final ist) => l.deckFehlerEvilAnzahl(
    ist,
    kEvilAnzahlImDeck,
  ),
  EvilDoppelt() => l.deckFehlerEvilDoppelt,
  KarteZuOft(:final karte, :final anzahl) => l.deckFehlerZuOft(
    karte.name,
    anzahl,
    karte.anzahlImDeckMax,
  ),
  FalscheDeckGroesse(:final ist) => l.deckFehlerGroesse(ist, kDeckGroesse),
};

/// Vorzeichen für Punkte: `+3`, `0`, `-2`.
String mitVorzeichen(int w) => w > 0 ? '+$w' : '$w';

/// Was die Fähigkeit einer Karte tut (EFFEKTE.md), in Spielersprache.
String faehigkeitText(AppLocalizations l, Effekt e) => switch (e) {
  Vergebung() => l.faehigkeitVergebung,
  Segen(:final wert) => l.faehigkeitSegen(wert),
  Aufholen(:final wert) => l.faehigkeitAufholen(wert),
  Befreiung() => l.faehigkeitBefreiung,
  Umkehrung() => l.faehigkeitUmkehrung,
  Schutz(:final reichweite, :final ladungen) =>
    reichweite == SchutzReichweite.feld
        ? l.faehigkeitSchutzFeld(ladungen)
        : l.faehigkeitSchutzSpieler(ladungen),
  Zuwendung(:final art, :final menge) => art == ZuwendungArt.karten
      ? l.faehigkeitKarten(menge)
      : l.faehigkeitHeiligkeit(menge),
  Gebietserweiterung() => l.faehigkeitGebiet,
  GlobaleAura(:final wert) => l.faehigkeitAura(wert),
  _ => l.faehigkeitSonst,
};

String packName(AppLocalizations l, PackArt p) => switch (p) {
  PackArt.normal => l.packNormal,
  PackArt.selten => l.packSelten,
  PackArt.episch => l.packEpisch,
};

String seltenheitName(AppLocalizations l, String s) => switch (s) {
  'einzigartig' => l.seltenheitEinzigartig,
  'episch' => l.seltenheitEpisch,
  'selten' => l.seltenheitSelten,
  _ => l.seltenheitHaeufig,
};
