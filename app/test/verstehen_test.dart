import 'package:btcg_app/bloc/game_bloc.dart';
import 'package:btcg_app/bloc/game_event.dart';
import 'package:btcg_app/l10n/app_localizations.dart';
import 'package:btcg_app/ui/hinweise.dart';
import 'package:btcg_app/ui/screens/spiel_screen.dart';
import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'test_storage.dart';

Karte _karte(String id, List<String> slots, {Kategorie kategorie = Kategorie.gebet}) => Karte(
  id: id,
  cardId: id,
  name: id,
  vers: const Vers(stelle: '', text: ''),
  slots: slots.map(SlotSymbol.parse).toList(),
  kategorie: kategorie,
  seltenheit: 'haeufig',
  sofort: false,
  effekt: null,
  anzahlImDeckMax: kategorie == Kategorie.evil ? 1 : 3,
  pictureLink: '',
);

Kartenset _kartenset() => Kartenset(
  set: 'TEST',
  version: '1.0.0',
  tabs: {
    'R_Test': [
      for (var i = 0; i < 20; i++) _karte('r$i', ['x', '1', 'x', '1', 'x', '1']),
      for (var i = 0; i < 7; i++)
        _karte('e$i', ['-1', '-1', '-1', '-1', '-1', '-1'], kategorie: Kategorie.evil),
      _karte('estart', ['-1', '-1', '-1', '-1', '-1', '-1'], kategorie: Kategorie.start),
    ],
  },
);

GameBloc _bloc() {
  final k = _kartenset();
  return GameBloc(
    kartenset: k,
    aufbauListe: [
      baueZufaelligesDeck(id: 'p1', name: 'p1', alleKarten: k.alleKarten, seed: 1),
      baueZufaelligesDeck(id: 'p2', name: 'p2', alleKarten: k.alleKarten, seed: 2),
    ],
    seed: 5,
  );
}

Karte _ersteBaubare(GameBloc bloc) =>
    bloc.state.spiel.aktiverSpieler.hand.firstWhere((k) => k.kategorie != Kategorie.evil);

Future<void> _warte() => Future<void>.delayed(Duration.zero);

void main() {
  setUp(() => HydratedBloc.storage = SpeicherImArbeitsspeicher());

  group('Zurücknehmen (M3.5)', () {
    test('gelegte Karte geht zurück auf die Hand, der Verlauf mit', () async {
      final bloc = _bloc();
      addTearDown(bloc.close);
      final vorher = bloc.state.spiel;
      final karte = _ersteBaubare(bloc);

      bloc
        ..add(HandkarteAngetippt(karte))
        ..add(const FeldAngetippt(1));
      await _warte();
      expect(bloc.state.spiel.phase, ZugPhase.evilSpielen);
      expect(bloc.state.kannRueckgaengig, isTrue);
      expect((bloc.toJson(bloc.state)!['verlauf'] as List).length, 1);

      bloc.add(const ZugRueckgaengig());
      await _warte();
      final nachher = bloc.state.spiel;
      expect(nachher.phase, ZugPhase.bauen);
      expect(nachher.aktiverSpieler.hand.map((k) => k.id), vorher.aktiverSpieler.hand.map((k) => k.id));
      expect(nachher.aktiverSpieler.spielfelder[1].istLeer, isTrue);
      expect(bloc.state.kannRueckgaengig, isFalse);
      expect((bloc.toJson(bloc.state)!['verlauf'] as List), isEmpty);
    });

    test('nach Zug beenden gibt es nichts mehr zurückzunehmen', () async {
      final bloc = _bloc();
      addTearDown(bloc.close);
      bloc
        ..add(HandkarteAngetippt(_ersteBaubare(bloc)))
        ..add(const FeldAngetippt(0))
        ..add(const PassenAngetippt());
      await _warte();
      expect(bloc.state.kannRueckgaengig, isFalse);
      final aktiver = bloc.state.spiel.aktiverSpieler.id;
      bloc.add(const ZugRueckgaengig());
      await _warte();
      expect(bloc.state.spiel.aktiverSpieler.id, aktiver);
    });
  });

  group('Tipps (M3.1)', () {
    test('zu Beginn der Tipp zum ersten Zug, danach keiner mehr', () {
      final bloc = _bloc();
      addTearDown(bloc.close);
      final id = bloc.state.spiel.aktiverSpieler.id;
      expect(passenderHinweis(bloc.state, id, {}), Hinweis.ersterZug);
      expect(passenderHinweis(bloc.state, id, {Hinweis.ersterZug}), isNull);
    });

    test('nach dem Bauen: Zug beenden; in Runde 1 kein Evil-Tipp', () async {
      final bloc = _bloc();
      addTearDown(bloc.close);
      final id = bloc.state.spiel.aktiverSpieler.id;
      bloc
        ..add(HandkarteAngetippt(_ersteBaubare(bloc)))
        ..add(const FeldAngetippt(1));
      await _warte();
      expect(evilMoeglich(bloc.state), isFalse);
      expect(passenderHinweis(bloc.state, id, {Hinweis.ersterZug}), Hinweis.zugBeenden);
    });

    test('gesehene Tipps werden gespeichert', () async {
      expect(geseheneHinweise(), isEmpty);
      await hinweisGesehen(Hinweis.wertung);
      expect(geseheneHinweise(), {Hinweis.wertung});
      await hinweiseZuruecksetzen();
      expect(geseheneHinweise(), isEmpty);
    });
  });

  testWidgets('Bedienleiste: bauen, zurücknehmen, Zug beenden; Tipp wegklicken', (tester) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final bloc = _bloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(value: bloc, child: SpielScreen(onNeuesSpiel: () {})),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Wähle eine Karte'), findsOneWidget);
    expect(find.byKey(const ValueKey('hinweis-ersterZug')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('hinweis-verstanden')));
    await tester.pump();
    expect(find.byKey(const ValueKey('hinweis-ersterZug')), findsNothing);

    final karte = _ersteBaubare(bloc);
    bloc.add(HandkarteAngetippt(karte));
    await tester.pump();
    expect(find.textContaining('Tippe auf eines deiner Felder'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('eigenes-feld-1')));
    await tester.pump();

    expect(find.byKey(const ValueKey('zug-beenden')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('zuruecknehmen')));
    await tester.pump();
    expect(bloc.state.spiel.phase, ZugPhase.bauen);
    expect(bloc.state.spiel.aktiverSpieler.hand.map((k) => k.id), contains(karte.id));
    expect(find.byKey(const ValueKey('bauen-ueberspringen')), findsOneWidget);
  });
}
