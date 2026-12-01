import 'dart:io';

import 'package:btcg_engine/engine.dart';
import 'package:test/test.dart';

void main() {
  final alle =
      parseKartenset(
        File('../data/sets/base.json').readAsStringSync(),
      ).alleKarten;
  final nachId = {for (final k in alle) k.id: k};

  test(
    'Startsammlung: zufällig, nur häufige Ressourcen, reicht für ein gültiges Deck',
    () {
      for (var seed = 1; seed <= 20; seed++) {
        final s = startSammlung(alle, SeedableRng.seeded(seed));
        final ressourcen = s.entries.where(
          (e) => nachId[e.key]!.kategorie != Kategorie.evil,
        );
        expect(
          ressourcen.every((e) => nachId[e.key]!.seltenheit == 'haeufig'),
          isTrue,
        );
        expect(
          s.entries.where((e) => nachId[e.key]!.kategorie == Kategorie.evil),
          hasLength(7),
        );
        final deck = deckAusSammlung(s, alle);
        expect(deck, isNotNull, reason: 'Seed $seed');
        expect(pruefeDeck(deck!), isEmpty);
        expect(fehlendeKarten(deck, s), isEmpty);
      }
      expect(
        startSammlung(alle, SeedableRng.seeded(1)),
        isNot(startSammlung(alle, SeedableRng.seeded(2))),
      );
    },
  );

  test('Belohnung: jeder Sieg normal, jeder 10. selten, jeder 100. episch', () {
    expect(packsFuerSieg(1), [PackArt.normal]);
    expect(packsFuerSieg(10), [PackArt.normal, PackArt.selten]);
    expect(packsFuerSieg(100), [
      PackArt.normal,
      PackArt.selten,
      PackArt.episch,
    ]);
  });

  test('Packs sind reproduzierbar und halten ihre Plätze ein', () {
    final (a, _) = oeffnePack(PackArt.normal, alle, SeedableRng.seeded(7));
    final (b, _) = oeffnePack(PackArt.normal, alle, SeedableRng.seeded(7));
    expect(a.map((k) => k.id), b.map((k) => k.id));
    expect(a, hasLength(kPackGroesse));

    var rng = SeedableRng.seeded(3);
    for (var i = 0; i < 200; i++) {
      final (episch, r) = oeffnePack(PackArt.episch, alle, rng);
      rng = r;
      expect(episch[3].seltenheit, 'episch');
      expect(['episch', 'einzigartig'], contains(episch[4].seltenheit));
      final (normal, r2) = oeffnePack(PackArt.normal, alle, rng);
      rng = r2;
      expect(normal[3].seltenheit, 'selten');
    }
  });

  test('Doppelte Karten bleiben in der Sammlung', () {
    final k = alle.first;
    expect(mitKarten({k.id: 1}, [k, k])[k.id], 3);
  });

  test('fehlendeKarten meldet, was man nicht besitzt', () {
    final k = alle.firstWhere((k) => k.kategorie != Kategorie.evil);
    final fehlt = fehlendeKarten([k, k], {k.id: 1});
    expect(fehlt.single.imDeck, 2);
    expect(fehlt.single.besessen, 1);
  });

  test(
    'passendes Gegnerdeck hat dieselbe Seltenheits-Mischung und ist gültig',
    () {
      final deck =
          deckAusSammlung(startSammlung(alle, SeedableRng.seeded(4)), alle)!;
      final gegner = passendesGegnerDeck(deck, alle, SeedableRng.seeded(9));
      expect(pruefeDeck(gegner), isEmpty);
      Map<String, int> mix(List<Karte> d) {
        final m = <String, int>{};
        for (final k in d.where((k) => k.kategorie != Kategorie.evil)) {
          m[k.seltenheit] = (m[k.seltenheit] ?? 0) + 1;
        }
        return m;
      }

      expect(mix(gegner), mix(deck));
    },
  );
}
