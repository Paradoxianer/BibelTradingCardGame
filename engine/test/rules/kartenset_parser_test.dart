import 'dart:io';

import 'package:btcg_engine/engine.dart';
import 'package:test/test.dart';

Map<String, dynamic> _karte({String? lernsatz}) => {
  'card_id': 'LE2001',
  'name': 'Gott schafft alles',
  'bible_vers': '1. Mose 1,1',
  'bible_text': 'Im Anfang schuf Gott den Himmel und die Erde;',
  'V1': '2',
  'V2': 'x',
  'S1': '0',
  'S2': '0',
  'HG1': '1',
  'HG2': 'x',
  'kategorie': 'lehre',
  'seltenheit': 'haeufig',
  'sofort': false,
  'effekt': null,
  'anzahlImDeckMax': 3,
  'picture_link': 'Placeholder.png',
  if (lernsatz != null) 'lernsatz': lernsatz,
};

void main() {
  test('lernsatz wird gelesen', () {
    final k = parseKarte('BASE', _karte(lernsatz: 'Alles beginnt bei Gott.'));
    expect(k.lernsatz, 'Alles beginnt bei Gott.');
    expect(k.id, 'BASE-LE2001');
  });

  test('lernsatz ist optional', () {
    expect(parseKarte('BASE', _karte()).lernsatz, isNull);
  });

  group('data/sets/base.json', () {
    final set = parseKartenset(
      File('../data/sets/base.json').readAsStringSync(),
    );

    test('card_ids sind eindeutig', () {
      final ids = set.alleKarten.map((k) => k.cardId).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('jede Karte hat Bibelstelle und Text', () {
      for (final k in set.alleKarten) {
        expect(k.vers.stelle.trim(), isNotEmpty, reason: k.cardId);
        expect(k.vers.text.trim(), isNotEmpty, reason: k.cardId);
      }
    });

    test('lehre- und tun-Karten haben einen Lernsatz', () {
      for (final k in set.alleKarten.where(
        (k) => k.kategorie == Kategorie.lehre || k.kategorie == Kategorie.tun,
      )) {
        expect(k.lernsatz?.trim(), isNotEmpty, reason: k.cardId);
      }
    });
  });
}
