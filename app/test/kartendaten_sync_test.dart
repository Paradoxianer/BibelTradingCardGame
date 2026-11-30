import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Die App liefert Kopien der Kartendaten aus (kartenset_loader.dart) —
/// Source of Truth ist `data/sets/`. Weichen sie ab, spielt die App mit
/// alten Karten.
void main() {
  for (final datei in ['base.json', 'base_startdecks.json']) {
    test('assets/kartensets/$datei entspricht data/sets/$datei', () {
      expect(
        File('assets/kartensets/$datei').readAsStringSync(),
        File('../data/sets/$datei').readAsStringSync(),
        reason: 'cp ../data/sets/$datei assets/kartensets/',
      );
    });
  }
}
