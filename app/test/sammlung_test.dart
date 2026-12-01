import 'dart:io';

import 'package:btcg_app/data/deck_repository.dart';
import 'package:btcg_app/data/sammlung_repository.dart';
import 'package:btcg_app/l10n/app_localizations.dart';
import 'package:btcg_app/ui/screens/deckbau_screen.dart';
import 'package:btcg_app/ui/screens/pack_screen.dart';
import 'package:btcg_app/ui/screens/sieg_screen.dart';
import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'test_storage.dart';

final Kartenset _set = parseKartenset(File('assets/kartensets/base.json').readAsStringSync());

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('de'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  setUp(() => HydratedBloc.storage = SpeicherImArbeitsspeicher());

  test('erster Start: Startsammlung und ein spielbares Deck daraus', () async {
    final s = await SammlungRepository.sicherstellen(_set.alleKarten, deckName: 'Meine Karten');
    expect(s.values.fold(0, (a, b) => a + b), 43);
    final deck = DeckRepository.alle().single;
    expect(deck.name, 'Meine Karten');
    final karten = DeckRepository.ladeKarten(deck, _set.alleKarten);
    expect(pruefeDeck(karten), isEmpty);
    expect(fehlendeKarten(karten, s), isEmpty);
    // Zweiter Aufruf ändert nichts.
    expect(await SammlungRepository.sicherstellen(_set.alleKarten, deckName: 'x'), s);
  });

  test('nur gezählte Siege bringen Packs; Packs landen in der Sammlung', () async {
    await SammlungRepository.sicherstellen(_set.alleKarten, deckName: 'D');
    await SammlungRepository.partieBeginnt(zaehlt: false);
    expect(await SammlungRepository.partieEndet(menschGewinnt: true), isEmpty);

    await SammlungRepository.partieBeginnt(zaehlt: true);
    expect(await SammlungRepository.partieEndet(menschGewinnt: false), isEmpty);
    expect(SammlungRepository.siege(), 0);

    await SammlungRepository.partieBeginnt(zaehlt: true);
    expect(await SammlungRepository.partieEndet(menschGewinnt: true), [PackArt.normal]);
    expect(await SammlungRepository.partieEndet(menschGewinnt: true), isEmpty, reason: 'nur einmal verbucht');
    expect(SammlungRepository.packs(), [PackArt.normal]);

    final vorher = SammlungRepository.laden()!.values.fold(0, (a, b) => a + b);
    final karten = await SammlungRepository.packOeffnen(_set.alleKarten);
    expect(karten, hasLength(kPackGroesse));
    expect(SammlungRepository.packs(), isEmpty);
    expect(SammlungRepository.laden()!.values.fold(0, (a, b) => a + b), vorher + kPackGroesse);
  });

  testWidgets('Deckbau zeigt nur eigene Karten, höchstens so oft wie besessen', (tester) async {
    final karte = _set.alleKarten.firstWhere((k) => k.kategorie == Kategorie.lehre);
    await tester.pumpWidget(_app(DeckbauScreen(kartenset: _set, sammlung: {karte.id: 1})));
    await tester.pump();
    expect(find.textContaining('1 / 1'), findsOneWidget, reason: 'Pool hat genau eine Karte');
    expect(find.text('0/1'), findsWidgets);
  });

  testWidgets('Siegbildschirm zeigt die gewonnenen Packs', (tester) async {
    final start = _set.alleKarten.firstWhere((k) => k.kategorie == Kategorie.start);
    final deck = baueZufaelligesDeck(id: 'p1', name: 'Anna', alleKarten: _set.alleKarten, seed: 1).deck;
    var spiel = neuesSpiel(
      spieler: [
        SpielerAufbau(id: 'p1', name: 'Anna', deck: deck, eStart: start),
        SpielerAufbau(id: 'p2', name: 'Computer', deck: deck, eStart: start),
      ],
      seed: 1,
    );
    spiel = spiel.copyWith(gewinnerId: 'p1');
    bool? gemeldet;
    await tester.pumpWidget(_app(SiegScreen(
      spiel: spiel,
      onNeuesSpiel: () {},
      istBot: (id) => id == 'p2',
      belohnung: (m) async {
        gemeldet = m;
        return [PackArt.normal, PackArt.selten];
      },
      onPacksOeffnen: () {},
    )));
    await tester.pump();
    expect(gemeldet, isTrue);
    expect(find.byKey(const ValueKey('sieg-belohnung')), findsOneWidget);
    expect(find.text('Seltenes Pack'), findsOneWidget);
  });

  testWidgets('Pack öffnen: Karten nacheinander aufdecken', (tester) async {
    await SammlungRepository.sicherstellen(_set.alleKarten, deckName: 'D');
    await SammlungRepository.partieBeginnt(zaehlt: true);
    await SammlungRepository.partieEndet(menschGewinnt: true);
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(PackScreen(kartenset: _set)));
    await tester.pump();
    await tester.pump();
    for (var i = 0; i < kPackGroesse; i++) {
      await tester.tapAt(const Offset(600, 120));
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.byKey(const ValueKey('pack-weiter')), findsOneWidget);
    expect(find.text('Fertig'), findsOneWidget);
  });
}
