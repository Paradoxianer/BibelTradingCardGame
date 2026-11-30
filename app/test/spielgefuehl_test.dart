import 'package:btcg_app/l10n/app_localizations.dart';
import 'package:btcg_app/ui/screens/sieg_screen.dart';
import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Karte _karte(String id, {Kategorie kategorie = Kategorie.lehre}) => Karte(
  id: id,
  cardId: id,
  name: 'Name $id',
  vers: const Vers(stelle: 'Joh 3,16', text: ''),
  slots: ['0', '0', '0', '0', '0', '0'].map(SlotSymbol.parse).toList(),
  kategorie: kategorie,
  seltenheit: 'haeufig',
  sofort: false,
  effekt: null,
  anzahlImDeckMax: 3,
  pictureLink: '',
  lernsatz: 'Satz $id',
);

void main() {
  testWidgets('Siegbildschirm zeigt die Lernsätze der Menschen, nicht des Computers', (tester) async {
    final start = _karte('start', kategorie: Kategorie.start);
    final aufbau = [
      SpielerAufbau(id: 'p1', name: 'Anna', deck: [for (var i = 0; i < 35; i++) _karte('d$i')], eStart: start),
      SpielerAufbau(id: 'p2', name: 'Computer', deck: [for (var i = 0; i < 35; i++) _karte('d$i')], eStart: start),
    ];
    var spiel = neuesSpiel(spieler: aufbau, seed: 1);
    final p1 = spiel.spielerMitId('p1');
    final p2 = spiel.spielerMitId('p2');
    spiel = spiel
        .mitSpieler(p1.copyWith(
          spielfelder: [p1.spielfelder[0].legeObenauf(_karte('mensch')), ...p1.spielfelder.skip(1)],
          heiligkeit: 100,
        ))
        .mitSpieler(p2.copyWith(
          spielfelder: [p2.spielfelder[0].legeObenauf(_karte('bot')), ...p2.spielfelder.skip(1)],
        ))
        .copyWith(gewinnerId: 'p1');

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SiegScreen(spiel: spiel, onNeuesSpiel: () {}, istBot: (id) => id == 'p2'),
    ));

    expect(find.text('Anna gewinnt!'), findsOneWidget);
    expect(find.text('Das hast du heute gelernt'), findsOneWidget);
    expect(find.text('Satz mensch'), findsOneWidget);
    expect(find.text('Satz bot'), findsNothing);
    expect(find.text('Satz start'), findsNothing);
  });
}
