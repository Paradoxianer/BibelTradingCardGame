import 'package:btcg_app/bloc/game_bloc.dart';
import 'package:btcg_app/bloc/game_event.dart';
import 'package:btcg_app/l10n/app_localizations.dart';
import 'package:btcg_app/ui/screens/spiel_screen.dart';
import 'package:btcg_app/ui/widgets/karten_widget.dart';
import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'test_storage.dart';

Karte _karte(String id, {Effekt? effekt, bool sofort = false, Kategorie kategorie = Kategorie.lehre}) => Karte(
  id: id,
  cardId: id,
  name: 'Name $id',
  vers: const Vers(stelle: 'Mt 18,22', text: 'Text'),
  slots: ['x', '1', 'x', '1', 'x', '1'].map(SlotSymbol.parse).toList(),
  kategorie: kategorie,
  seltenheit: 'episch',
  sofort: sofort,
  effekt: effekt,
  anzahlImDeckMax: kategorie == Kategorie.evil ? 1 : 3,
  pictureLink: '',
  lernsatz: 'Satz $id',
);

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('de'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: home),
);

void main() {
  setUp(() => HydratedBloc.storage = SpeicherImArbeitsspeicher());

  testWidgets('Vollansicht nennt Fähigkeit und Sofort-Reaktion in Worten', (tester) async {
    final k = _karte('v', effekt: const Schutz(reichweite: SchutzReichweite.feld), sofort: true);
    await tester.pumpWidget(_app(KartenWidget.handkarte(k, ansicht: KartenAnsicht.voll, breite: 320)));
    expect(find.textContaining('Schutz: wehrt 1× Evil'), findsOneWidget);
    expect(find.textContaining('Sofort-Reaktion'), findsOneWidget);
    expect(find.byKey(const ValueKey('kennzeichen-faehigkeit')), findsOneWidget);
    expect(find.byKey(const ValueKey('kennzeichen-sofort')), findsOneWidget);
  });

  testWidgets('Rückseite zeigt nur das Sofort-Schild, nicht die Fähigkeit', (tester) async {
    final k = _karte('v', effekt: const Vergebung(), sofort: true);
    await tester.pumpWidget(_app(KartenWidget.verdeckt(k)));
    expect(find.byKey(const ValueKey('kennzeichen-sofort')), findsOneWidget);
    expect(find.byKey(const ValueKey('kennzeichen-faehigkeit')), findsNothing);
  });

  testWidgets('Lern-Moment erscheint, wenn eine Karte mit Fähigkeit gelegt wird', (tester) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final start = _karte('s', kategorie: Kategorie.start);
    final deck = [
      for (var i = 0; i < 28; i++) _karte('v$i', effekt: const Vergebung()),
      for (var i = 0; i < 7; i++) _karte('e$i', kategorie: Kategorie.evil),
    ];
    final set = Kartenset(set: 'T', version: '1', tabs: {'t': [...deck, start]});
    final bloc = GameBloc(
      kartenset: set,
      aufbauListe: [
        SpielerAufbau(id: 'p1', name: 'p1', deck: deck, eStart: start),
        SpielerAufbau(id: 'p2', name: 'p2', deck: deck, eStart: start),
      ],
      seed: 3,
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(_app(BlocProvider.value(value: bloc, child: SpielScreen(onNeuesSpiel: () {}))));
    final karte = bloc.state.spiel.aktiverSpieler.hand.firstWhere((k) => k.kategorie != Kategorie.evil);
    bloc
      ..add(HandkarteAngetippt(karte))
      ..add(const FeldAngetippt(1));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('lern-moment')), findsOneWidget);
    expect(find.text('Satz ${karte.id}'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    expect(find.byKey(const ValueKey('lern-moment')), findsNothing);
  });
}
