import 'dart:async';
import 'dart:math';

import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/game_bloc.dart';
import '../../bloc/game_event.dart';
import '../../bloc/game_ui_state.dart';
import '../../l10n/sprache.dart';
import '../hinweise.dart';
import '../widgets/karten_widget.dart';
import '../widgets/spiel_hilfen.dart';
import '../widgets/spieler_bereich.dart';
import 'sieg_screen.dart';
import 'uebergabe_screen.dart';

String _phaseName(AppLocalizations l, GameUiState state) =>
    switch (state.spiel.phase) {
      ZugPhase.bauen => l.phaseBauen,
      // Ohne mögliche Evil-Karte (z. B. Runde 1) nicht „Evil spielen“
      // anzeigen — dann bleibt nur, den Zug abzuschließen.
      ZugPhase.evilSpielen when evilMoeglich(state) => l.phaseEvil,
      ZugPhase.evilSpielen => l.phaseAbschliessen,
      ZugPhase.reaktion => l.phaseReaktion,
    };

/// Hintergrund des Spielbretts. Dunkel und ruhig, damit die Löcher in den
/// Karten sichtbar durchscheinen (ARCHITEKTUR §3).
const BoxDecoration _bretthintergrund = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF35533F), Color(0xFF1F3327)],
  ),
);

/// Platz im Spielbrett, den nicht die Karten in Feldern und eigener Hand
/// belegen: Kopfzeilen, Abstände, Rahmen und Punkteanzeigen beider Bereiche
/// plus die verdeckte (bewusst kleine) Gegnerhand — bzw. in der Breite
/// Ziehstapel und Ränder. Je Feld kommen 8px Abstand und 10px Auswahlrahmen
/// samt Innenabstand dazu (siehe [_AntippbaresFeld]).
const double _kNebenflaecheHoehe = 260;
const double _kNebenflaecheBreite = 140;
const double _kFeldAbstand = 18;

/// Untergrenze, damit die Karten auch auf sehr kleinen Flächen nicht ins
/// Unkenntliche schrumpfen (dann wird eben gescrollt).
const double _kMindestbreite = 60;

/// Breite der Großansicht per Doppeltipp.
const double kGrossansichtBreite = 320;

/// Hochformat (Handy) → kompakte Mini-Karten, Querformat (Desktop/Tablet
/// quer) → volle Karten mit Bibeltext (Issue #8). In beiden Fällen skaliert
/// die Karte mit der tatsächlich verfügbaren [flaeche] des Spielbretts:
/// übereinander liegen drei Reihen (Gegnerfelder, eigene Felder, eigene
/// Hand), nebeneinander [felder] Felder plus Ziehstapel — die Karte wird so
/// groß, dass beides ohne Scrollen hineinpasst.
({KartenAnsicht ansicht, double breite}) kartenDarstellungFuer(Size flaeche, {int felder = 3}) {
  final ansicht = flaeche.width > flaeche.height ? KartenAnsicht.voll : KartenAnsicht.kompakt;
  final ausHoehe = (flaeche.height - _kNebenflaecheHoehe) / (3 * KartenWidget.hoeheFuer(1, ansicht));
  final ausBreite = (flaeche.width - _kNebenflaecheBreite) / felder - _kFeldAbstand;
  final breite = max(_kMindestbreite, min(ausHoehe, ausBreite));
  return (ansicht: ansicht, breite: breite.floorToDouble());
}

/// Ob die Großansicht per Doppeltipp mehr zeigt als die Karte auf dem Brett
/// schon tut — nur bei voller Ansicht in mindestens Großansicht-Breite nicht.
bool grossansichtLohnt(KartenAnsicht ansicht, double breite) =>
    ansicht != KartenAnsicht.voll || breite < kGrossansichtBreite;

class SpielScreen extends StatelessWidget {
  final VoidCallback onNeuesSpiel;

  /// Siehe [SiegScreen.belohnung].
  final Future<List<PackArt>> Function(bool menschGewinnt)? belohnung;
  final VoidCallback? onPacksOeffnen;

  const SpielScreen({
    super.key,
    required this.onNeuesSpiel,
    this.belohnung,
    this.onPacksOeffnen,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameUiState>(
      builder: (context, state) {
        if (!state.spiel.spielLaeuft) {
          final bloc = context.read<GameBloc>();
          return SiegScreen(
            spiel: state.spiel,
            onNeuesSpiel: onNeuesSpiel,
            istBot: bloc.istBot,
            belohnung: belohnung,
            onPacksOeffnen: onPacksOeffnen,
          );
        }
        if (state.zeigtUebergabe) {
          return UebergabeScreen(
            naechsterSpielerName: state.spiel.aktiverSpieler.name,
            letzteWertung: state.letzteWertung,
            onWeiter: () =>
                context.read<GameBloc>().add(const UebergabeBestaetigt()),
          );
        }
        return _SpielBrett(state: state);
      },
    );
  }
}

class _SpielBrett extends StatefulWidget {
  final GameUiState state;
  const _SpielBrett({required this.state});

  @override
  State<_SpielBrett> createState() => _SpielBrettState();
}

class _SpielBrettState extends State<_SpielBrett> {
  late Set<Hinweis> _gesehen = geseheneHinweise();

  /// Gerade gezeigter Lern-Moment (SPIELDESIGN V1): eine Fähigkeit hat
  /// gewirkt — ihr Lernsatz erscheint kurz groß.
  ({Karte karte, bool abgewehrt})? _moment;
  Timer? _momentTimer;

  @override
  void didUpdateWidget(covariant _SpielBrett oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.state.letzteEvents, widget.state.letzteEvents)) {
      final moment = lernMomentAus(widget.state);
      if (moment != null) {
        _momentTimer?.cancel();
        _moment = moment;
        _momentTimer = Timer(const Duration(seconds: 5), () {
          if (mounted) setState(() => _moment = null);
        });
      }
    }
  }

  @override
  void dispose() {
    _momentTimer?.cancel();
    super.dispose();
  }

  /// Wer gerade vor dem Gerät sitzt: gegen den Computer immer der Mensch,
  /// im Hotseat der aktive Spieler (bei einer Reaktion der Angegriffene).
  String _menschId(GameBloc bloc) {
    final spiel = widget.state.spiel;
    final menschen = spiel.spieler.where((s) => !bloc.istBot(s.id)).toList();
    if (menschen.length == 1) return menschen.single.id;
    return spiel.phase == ZugPhase.reaktion
        ? spiel.pendingEvilOpferId!
        : spiel.aktiverSpieler.id;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final spiel = state.spiel;
    final aktiver = spiel.aktiverSpieler;
    final bloc = context.read<GameBloc>();
    final menschId = _menschId(bloc);
    final hinweis = passenderHinweis(state, menschId, _gesehen);
    final eigeneWertung = state.letzteWertungen[menschId];

    return Scaffold(
      appBar: AppBar(
        title: Text(_phaseName(context.l10n, state)),
        actions: [
          IconButton(
            key: const ValueKey('spickzettel'),
            icon: const Icon(Icons.help_outline),
            tooltip: context.l10n.spickzettel,
            onPressed: () => zeigeSpickzettel(context),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: _bretthintergrund,
        child: Column(
          children: [
            NaechsterSchritt(state: state),
            GegnerZug(state: state, menschId: menschId),
            if (eigeneWertung != null && spiel.phase == ZugPhase.bauen)
              EigeneWertung(wertung: eigeneWertung),
            if (state.fehler != null)
              Container(
                width: double.infinity,
                color: Colors.red.shade100,
                padding: const EdgeInsets.all(8),
                child: Text(
                  regelText(context.l10n, state.fehler!),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: LayoutBuilder(
                builder: (context, flaeche) {
                  final darstellung = kartenDarstellungFuer(
                    flaeche.biggest,
                    felder: spiel.spieler.map((s) => s.spielfelder.length).reduce(max),
                  );
                  return SingleChildScrollView(
                    // Alle Spieler in derselben Darstellung — der eigene
                    // Bereich ist kein Sonderfall, nur die Rechte
                    // unterscheiden sich.
                    child: Column(
                      children: [
                        // Man sitzt sich gegenüber: die Mitspieler oben, der
                        // eigene Bereich unten vor einem.
                        for (final s in spiel.spieler.where((s) => s.id != aktiver.id))
                          _Bereich(
                            spieler: s,
                            state: state,
                            eigen: false,
                            ansicht: darstellung.ansicht,
                            feldBreite: darstellung.breite,
                          ),
                        _Bereich(
                          spieler: aktiver,
                          state: state,
                          eigen: true,
                          ansicht: darstellung.ansicht,
                          feldBreite: darstellung.breite,
                        ),
                      ],
                    ),
                  );
                },
              )),
                  if (_moment case final m?)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: LernMomentKarte(
                            karte: m.karte,
                            abgewehrt: m.abgewehrt,
                            onSchliessen: () => setState(() => _moment = null),
                          ),
                        ),
                      ),
                    ),
                  if (hinweis != null)
                    Positioned(
                      left: 12,
                      right: 12,
                      top: 8,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: HinweisKarte(
                            hinweis: hinweis,
                            onVerstanden: () {
                              hinweisGesehen(hinweis);
                              setState(() => _gesehen = {..._gesehen, hinweis});
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (spiel.phase == ZugPhase.reaktion)
              _ReaktionsLeiste(state: state)
            else
              _AktionsZeile(state: state),
          ],
        ),
      ),
    );
  }
}

/// Verdrahtet einen [SpielerBereich] mit dem Bloc: Drag-Ziele, Tap-Aktionen
/// und Punkte-Vorschau. Die Legalität entscheidet weiterhin der Bloc.
class _Bereich extends StatelessWidget {
  final Spieler spieler;
  final GameUiState state;
  final bool eigen;
  final KartenAnsicht ansicht;
  final double feldBreite;

  const _Bereich({
    required this.spieler,
    required this.state,
    required this.eigen,
    required this.ansicht,
    required this.feldBreite,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GameBloc>();
    final phase = state.spiel.phase;
    final bauenMoeglich = eigen && phase == ZugPhase.bauen;
    final evilZiel = !eigen && phase == ZugPhase.evilSpielen;
    final auswahl = state.ausgewaehlteHandkarte;
    // Wohin die ausgewählte Karte darf — diese Felder leuchten.
    final zielMoeglich = auswahl != null &&
        (eigen
            ? phase == ZugPhase.bauen && auswahl.kategorie != Kategorie.evil
            : evilZiel &&
                auswahl.kategorie == Kategorie.evil &&
                !state.spiel.evilEmpfangenDieseRunde.contains(spieler.id));

    return SpielerBereich(
      spieler: spieler,
      eigen: eigen,
      amZug: eigen,
      ansicht: ansicht,
      feldBreite: feldBreite,
      feldPunkte: eigen
          ? [
              for (var i = 0; i < spieler.spielfelder.length; i++)
                werteFeld(spieler.spielfelder[i], i).punkte,
            ]
          : const [],
      feldBauen: (context, i) => DragTarget<Karte>(
        onWillAcceptWithDetails: (d) => bauenMoeglich
            ? d.data.kategorie != Kategorie.evil
            : evilZiel && d.data.kategorie == Kategorie.evil,
        onAcceptWithDetails: (d) {
          bloc.add(HandkarteAngetippt(d.data));
          if (eigen) {
            bloc.add(FeldAngetippt(i));
          } else {
            bloc.add(EvilZielAngetippt(spielerId: spieler.id, feldIndex: i));
          }
        },
        builder: (context, kandidaten, _) => _AntippbaresFeld(
          key: eigen ? ValueKey('eigenes-feld-$i') : null,
          feld: spieler.spielfelder[i],
          breite: feldBreite,
          ansicht: ansicht,
          hervorgehoben: kandidaten.isNotEmpty || zielMoeglich,
          // Vorschau beim Ziehen — und ebenso, wenn eine Karte nur
          // angetippt ist: dann zeigt jedes passende Feld, was sie dort
          // bringen würde.
          vorschauKarte: kandidaten.isNotEmpty
              ? kandidaten.first
              : zielMoeglich
              ? auswahl
              : null,
          onTap: eigen
              ? () => bloc.add(FeldAngetippt(i))
              : () => bloc.add(
                  EvilZielAngetippt(spielerId: spieler.id, feldIndex: i),
                ),
        ),
      ),
      handkarteBauen: (context, karte) {
        final spielbar =
            (phase == ZugPhase.bauen && karte.kategorie != Kategorie.evil) ||
            (karte.kategorie == Kategorie.evil && evilMoeglich(state));
        final ausgewaehlt = karte.id == state.ausgewaehlteHandkarte?.id;
        final karteWidget = _AntippbareHandkarte(
          karte: karte,
          breite: feldBreite,
          ansicht: ansicht,
          spielbar: spielbar,
          ausgewaehlt: ausgewaehlt,
          onTap: () => bloc.add(HandkarteAngetippt(karte)),
        );
        if (!spielbar) return karteWidget;
        // Ziehen ist die zweite Bedienart neben Antippen; beide lösen
        // dieselben Bloc-Events aus.
        return Draggable<Karte>(
          data: karte,
          feedback: Material(
            color: Colors.transparent,
            child: KartenWidget.handkarte(karte, breite: feldBreite, ansicht: ansicht),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: karteWidget),
          child: karteWidget,
        );
      },
    );
  }
}

/// Spielfeld mit Auswahlrahmen und optionaler Ablege-Vorschau.
class _AntippbaresFeld extends StatelessWidget {
  final Spielfeld feld;
  final double breite;
  final KartenAnsicht ansicht;
  final bool hervorgehoben;
  final Karte? vorschauKarte;
  final VoidCallback onTap;

  const _AntippbaresFeld({
    super.key,
    required this.feld,
    required this.breite,
    required this.ansicht,
    required this.hervorgehoben,
    required this.vorschauKarte,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final jetzt = werteFeld(feld, 0).punkte;
    final grossansichtNoetig = !feld.istLeer && grossansichtLohnt(ansicht, breite);
    return GestureDetector(
      onTap: onTap,
      onDoubleTap: grossansichtNoetig ? () => zeigeFeldGross(context, feld) : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hervorgehoben ? Colors.amber : Colors.transparent,
                width: 3,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              // Eine neu gelegte Karte „fällt“ sichtbar auf den Stapel.
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                switchInCurve: Curves.easeOutBack,
                transitionBuilder: (kind, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween(begin: 1.15, end: 1.0).animate(animation),
                    child: kind,
                  ),
                ),
                layoutBuilder: (aktuell, vorige) => Stack(
                  alignment: Alignment.center,
                  children: [...vorige, if (aktuell != null) aktuell],
                ),
                child: StapelWidget(
                  key: ValueKey(feld.stapel.length),
                  feld: feld,
                  breite: breite,
                  ansicht: ansicht,
                ),
              ),
            ),
          ),
          if (vorschauKarte != null)
            _Vorschau(
              vorher: jetzt,
              nachher: werteFeld(feld.legeObenauf(vorschauKarte!), 0).punkte,
            ),
        ],
      ),
    );
  }
}

/// Zeigt beim Drag über einem Feld, wie sich die Punkte ändern würden.
class _Vorschau extends StatelessWidget {
  final int vorher;
  final int nachher;

  const _Vorschau({required this.vorher, required this.nachher});

  static String _v(int w) => w > 0 ? '+$w' : '$w';

  @override
  Widget build(BuildContext context) {
    // Bewusst ohne Differenz: „−6 → −2" ist eindeutig, ein zusätzliches
    // „(+4)" liest sich leicht als das Ergebnis.
    return Container(
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: _v(vorher),
              style: const TextStyle(color: Colors.white54),
            ),
            const TextSpan(
              text: '  →  ',
              style: TextStyle(color: Colors.white38),
            ),
            TextSpan(
              text: _v(nachher),
              style: TextStyle(
                color: nachher > vorher
                    ? Colors.greenAccent
                    : nachher < vorher
                    ? Colors.redAccent
                    : Colors.white70,
              ),
            ),
          ],
        ),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// Offene Handkarte: antippen wählt aus, Doppeltippen zeigt sie groß.
class _AntippbareHandkarte extends StatelessWidget {
  final Karte karte;
  final double breite;
  final KartenAnsicht ansicht;
  final bool spielbar;
  final bool ausgewaehlt;
  final VoidCallback onTap;

  const _AntippbareHandkarte({
    required this.karte,
    required this.breite,
    required this.ansicht,
    required this.spielbar,
    required this.ausgewaehlt,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: spielbar ? 1.0 : 0.45,
    child: GestureDetector(
      onTap: spielbar ? onTap : null,
      onDoubleTap: grossansichtLohnt(ansicht, breite) ? () => zeigeKarteGross(context, karte) : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ausgewaehlt ? Colors.amber : Colors.transparent,
            width: 3,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: KartenWidget.handkarte(karte, breite: breite, ansicht: ansicht),
        ),
      ),
    ),
  );
}

/// Karte in voller Größe mit Bibeltext — die Verse sind der Inhalt des
/// Spiels und sollen jederzeit lesbar sein.
void zeigeKarteGross(BuildContext context, Karte karte) {
  showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      child: KartenWidget.handkarte(
        karte,
        ansicht: KartenAnsicht.voll,
        breite: kGrossansichtBreite,
      ),
    ),
  );
}

/// Der ganze Stapel groß — nicht nur die oberste Karte, sondern der
/// tatsächliche physische Stapel, damit man sieht, was durch die Löcher der
/// obersten Karte hindurchscheint (dieselbe [StapelWidget]-Stapelung wie auf
/// dem Brett, nur größer und in [KartenAnsicht.voll] mit Bibeltext — dieselbe
/// Ansicht wie bei einer einzelnen Karte, nicht die verdichtete Brettform).
void zeigeFeldGross(BuildContext context, Spielfeld feld) {
  showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      child: StapelWidget(
        feld: feld,
        breite: kGrossansichtBreite,
        ansicht: KartenAnsicht.voll,
      ),
    ),
  );
}

class _AktionsZeile extends StatelessWidget {
  final GameUiState state;
  const _AktionsZeile({required this.state});

  @override
  Widget build(BuildContext context) {
    final phase = state.spiel.phase;
    final bloc = context.read<GameBloc>();
    return Container(
      color: Colors.black38,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (phase == ZugPhase.bauen)
            OutlinedButton(
              key: const ValueKey('bauen-ueberspringen'),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => _passenBestaetigen(context, phase),
              child: Text(context.l10n.bauenUeberspringen),
            )
          else ...[
            FilledButton.icon(
              key: const ValueKey('zug-beenden'),
              onPressed: () => bloc.add(const PassenAngetippt()),
              icon: const Icon(Icons.check),
              label: Text(context.l10n.zugBeenden),
            ),
          ],
        ],
      ),
    );
  }

  /// Vor dem Verschenken des Bauzugs nachfragen — versehentliches Antippen
  /// kostet sonst eine ganze Runde.
  Future<void> _passenBestaetigen(BuildContext context, ZugPhase phase) async {
    final bloc = context.read<GameBloc>();
    if (phase != ZugPhase.bauen) {
      bloc.add(const PassenAngetippt());
      return;
    }
    final ja = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.bauenUeberspringenFrage),
        content: Text(context.l10n.bauenUeberspringenText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.zurueck),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.ueberspringen),
          ),
        ],
      ),
    );
    if (ja ?? false) bloc.add(const PassenAngetippt());
  }
}

class _ReaktionsLeiste extends StatelessWidget {
  final GameUiState state;
  const _ReaktionsLeiste({required this.state});

  @override
  Widget build(BuildContext context) {
    final spiel = state.spiel;
    final verteidiger = spiel.spielerMitId(spiel.pendingEvilOpferId!);
    final sofortKarten = verteidiger.hand.where((k) => k.sofort).toList();
    return Container(
      color: Colors.red.shade50,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.reaktionTitel(verteidiger.name),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final karte in sofortKarten)
                FilledButton.icon(
                  icon: const Icon(Icons.shield),
                  label: Text(context.l10n.reagierenMit(karte.name)),
                  onPressed: () =>
                      context.read<GameBloc>().add(ReaktionskarteAngetippt(karte)),
                ),
              OutlinedButton(
                onPressed: () =>
                    context.read<GameBloc>().add(const PassenAngetippt()),
                child: Text(context.l10n.nichtReagieren),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
