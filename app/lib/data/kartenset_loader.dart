import 'package:btcg_engine/engine.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Lädt und parst `assets/kartensets/base.json` (Parsing selbst lebt in
/// btcg_engine, hier nur der Flutter-spezifische Asset-Zugriff).
///
/// Die Datei ist eine Kopie von `data/sets/base.json` (Source of Truth,
/// ARCHITEKTUR §1) — Flutters Web-Dev-Server (DWDS) liefert `..`-relative
/// Assets außerhalb von `assets/` nicht zuverlässig aus (funktioniert nur im
/// statischen `flutter build`), deshalb liegt hier eine synchronisierte
/// Kopie. Nach jedem `dart run tools/sheet_import` erneut nach
/// `app/assets/kartensets/base.json` kopieren.
///
/// [sprache] wählt die Kartentexte (`i18n` im Set, Deutsch als Rückfall).
Future<Kartenset> ladeKartenset({
  String assetPfad = 'assets/kartensets/base.json',
  String sprache = 'de',
}) async {
  // Ohne Cache: die Datei wird je Sprache nur einmal pro Startbildschirm
  // gelesen, und ein gecachter Future aus einem früheren Test (andere
  // Fake-Async-Zone) würde sonst nie fertig.
  final text = await rootBundle.loadString(assetPfad, cache: false);
  return parseKartenset(text, sprache: sprache);
}

/// Startdecks (PLAN M4.1) zu [kartenset], Texte in [sprache]. Kopie von
/// `data/sets/base_startdecks.json` wie beim Kartenset.
Future<List<Startdeck>> ladeStartdecks(
  Kartenset kartenset, {
  String assetPfad = 'assets/kartensets/base_startdecks.json',
  String sprache = 'de',
}) async {
  final text = await rootBundle.loadString(assetPfad, cache: false);
  return parseStartdecks(text, kartenset, sprache: sprache);
}
