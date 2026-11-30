import 'dart:io';

import 'package:btcg_engine/engine.dart';
import 'package:test/test.dart';

void main() {
  final text = File('../data/sets/base.json').readAsStringSync();
  final decksText =
      File('../data/sets/base_startdecks.json').readAsStringSync();

  test('jedes Startdeck ist regelkonform (REGELWERK §2)', () {
    final decks = parseStartdecks(decksText, parseKartenset(text));
    expect(decks, hasLength(3));
    for (final d in decks) {
      expect(pruefeDeck(d.karten), isEmpty, reason: d.id);
    }
  });

  test('Startdecks haben Name und Beschreibung in jeder Sprache', () {
    for (final sprache in kSprachen) {
      final decks = parseStartdecks(
        decksText,
        parseKartenset(text, sprache: sprache),
        sprache: sprache,
      );
      for (final d in decks) {
        expect(d.name, isNotEmpty);
        expect(d.beschreibung, isNotEmpty);
      }
    }
    final en = parseStartdecks(decksText, parseKartenset(text), sprache: 'en');
    expect(en.map((d) => d.name), contains('Prayer'));
  });
}
