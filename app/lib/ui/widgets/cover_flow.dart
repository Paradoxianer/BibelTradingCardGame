import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Seitenverhältnis Höhe/Breite einer Karte in voller Ansicht
/// (entspricht [KartenWidget.hoeheFuer] mit `KartenAnsicht.voll`).
const double kCoverFlowSeitenverhaeltnis = 1.5;

/// Coverflow wie im klassischen iTunes: die mittlere Karte frontal, die
/// übrigen perspektivisch zur Mitte gedreht und eng hintereinander
/// gestapelt. Ist genug Platz, stehen die beiden Nachbarn fast frontal neben
/// der Mitte — man sieht drei Karten auf einmal.
///
/// Ohne Spiegelung (kostete je Karte eine zweite Darstellung plus Ebene)
/// und mit zwischengespeicherten Karten: beim Blättern ändern sich nur die
/// Transformationen, die Karten selbst werden nicht neu gebaut.
///
/// Bedienung:
/// - waagerecht wischen (mit Schwung) oder Mausrad: blättern
/// - Seitenkarte antippen: holt sie in die Mitte
/// - mittlere Karte antippen: [onMitteAngetippt]
/// - [luecke] (Anzeige-Index): öffnet animiert eine Lücke vor dieser
///   Position — für Drag & Drop, damit man sieht, wo die Karte landet.
///
/// Senkrechte Gesten bleiben frei, damit [interaktion] die Karten z. B. in
/// einen `Draggable(affinity: Axis.vertical)` hüllen kann: hoch/runter
/// ziehen hebt eine Karte an, waagerecht blättert.
class CoverFlow extends StatefulWidget {
  final int anzahl;

  /// Reine Darstellung der Karte (ohne Gesten).
  final Widget Function(BuildContext context, int index) karteBauen;

  /// Optional: hüllt die Karte in Gesten (Draggable o. Ä.).
  final Widget Function(BuildContext context, int index, Widget karte)? interaktion;

  final ValueChanged<int>? onMitteGeaendert;
  final ValueChanged<int>? onMitteAngetippt;
  final int? luecke;

  const CoverFlow({
    super.key,
    required this.anzahl,
    required this.karteBauen,
    this.interaktion,
    this.onMitteGeaendert,
    this.onMitteAngetippt,
    this.luecke,
  });

  @override
  State<CoverFlow> createState() => CoverFlowState();
}

class CoverFlowState extends State<CoverFlow> with TickerProviderStateMixin {
  late final AnimationController _pos = AnimationController.unbounded(vsync: this);
  late final AnimationController _lueckePos = AnimationController.unbounded(vsync: this);
  late final AnimationController _lueckeOffen = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  int _mitte = 0;

  // Geometrie aus dem letzten Layout, für [lueckeBei].
  double _breite = 0;
  double _kartenBreite = 1;

  /// Höchstens so viele Karten je Seite werden gezeichnet.
  static const int _maxJeSeite = 5;

  /// Passen drei Karten nebeneinander (plus Stapel am Rand)?
  bool get _dreiNebeneinander => _breite >= _kartenBreite * 3.6;

  double get _seitenStart => _dreiNebeneinander ? _kartenBreite * 1.02 : _kartenBreite * 0.68;

  /// Drehung der direkten Nachbarn: fast frontal, wenn drei nebeneinander
  /// passen, sonst stark gedreht wie im Original.
  double get _nachbarDrehung => _dreiNebeneinander ? 0.25 : 1.05;

  /// Restliche Breite je Seite gleichmäßig auf den Stapel verteilen.
  double get _seitenAbstand => ((_breite / 2 - _seitenStart - _kartenBreite * 0.5) / (_maxJeSeite - 1)).clamp(
    _kartenBreite * 0.2,
    _kartenBreite * 0.6,
  );
  double get _pixelProSchritt => _kartenBreite * 0.45;

  int get mitte => _mitte;

  /// Ziel der laufenden Blätter-Animation — damit schnelle Mausrad-Ticks
  /// weiterzählen, statt immer wieder dieselbe Nachbarkarte anzusteuern.
  int _ziel = 0;

  @override
  void initState() {
    super.initState();
    _pos.addListener(_mitteMelden);
    if (widget.luecke != null) {
      _lueckePos.value = widget.luecke!.toDouble();
      _lueckeOffen.value = 1;
    }
  }

  /// Gebaute Karten je Index. Gilt, solange sich das Widget nicht ändert —
  /// beim Blättern baut der AnimatedBuilder nur die Transformationen neu.
  final Map<int, Widget> _karten = {};

  Widget _gebauteKarte(BuildContext context, int i) =>
      _karten[i] ??= RepaintBoundary(child: widget.karteBauen(context, i));

  @override
  void didUpdateWidget(CoverFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _karten.clear();
    final alt = oldWidget;
    final maxIndex = math.max(0, widget.anzahl - 1).toDouble();
    if (_pos.value > maxIndex) {
      _pos.stop();
      _pos.value = maxIndex;
    }
    final neu = widget.luecke;
    if (neu != null) {
      if (alt.luecke == null || _lueckeOffen.value == 0) {
        _lueckePos.value = neu.toDouble();
      } else {
        _lueckePos.animateTo(neu.toDouble(), duration: const Duration(milliseconds: 160), curve: Curves.easeOut);
      }
      _lueckeOffen.forward();
    } else if (alt.luecke != null) {
      // Karte wurde in die Lücke gelegt: die Lücke ist jetzt die Karte,
      // also sofort zu. Nur verlassen (gleiche Anzahl): sanft schließen.
      if (widget.anzahl != alt.anzahl) {
        _lueckeOffen.value = 0;
      } else {
        _lueckeOffen.reverse();
      }
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    _lueckePos.dispose();
    _lueckeOffen.dispose();
    super.dispose();
  }

  void _mitteMelden() {
    if (widget.anzahl == 0) return;
    final m = _pos.value.round().clamp(0, widget.anzahl - 1);
    if (m != _mitte) {
      _mitte = m;
      widget.onMitteGeaendert?.call(m);
    }
  }

  /// Blättert animiert zu [index].
  void zeige(int index) {
    if (widget.anzahl == 0) return;
    _ziel = index.clamp(0, widget.anzahl - 1);
    final ziel = _ziel.toDouble();
    final weg = (ziel - _pos.value).abs();
    _pos.animateTo(
      ziel,
      duration: Duration(milliseconds: (220 + weg * 60).clamp(220, 650).round()),
      curve: Curves.easeOutCubic,
    );
  }

  double _xFuer(double d) {
    final a = d.abs();
    final x = a <= 1 ? a * _seitenStart : _seitenStart + (a - 1) * _seitenAbstand;
    return d.sign * x;
  }

  double _dFuer(double x) {
    final a = x.abs();
    final d = a <= _seitenStart ? a / _seitenStart : 1 + (a - _seitenStart) / _seitenAbstand;
    return x.sign * d;
  }

  /// Anzeige-Position von Karte [i] unter Berücksichtigung der Lücke.
  double _anzeigeIndex(int i) {
    final offen = _lueckeOffen.value;
    if (offen == 0) return i.toDouble();
    final verschiebung = (i - _lueckePos.value + 1).clamp(0.0, 1.0);
    return i + offen * verschiebung;
  }

  /// Die Lücke (Einfüge-Index 0..[CoverFlow.anzahl]) unter dem Punkt
  /// [global] — der Platz unter dem Finger wird zur Lücke. Am Rand blättert
  /// es dabei weiter, damit auch Plätze außerhalb des Sichtbaren erreichbar
  /// sind.
  int lueckeBei(Offset global) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return widget.anzahl;
    final lokal = box.globalToLocal(global);
    _randBlaettern(lokal.dx);
    final d = _dFuer(lokal.dx - _breite / 2);
    return (_pos.value + d).round().clamp(0, widget.anzahl);
  }

  DateTime _letztesRandBlaettern = DateTime(0);

  void _randBlaettern(double x) {
    final rand = _breite * 0.1;
    final richtung = x < rand ? -1 : (x > _breite - rand ? 1 : 0);
    if (richtung == 0) return;
    final jetzt = DateTime.now();
    if (jetzt.difference(_letztesRandBlaettern) < const Duration(milliseconds: 350)) return;
    _letztesRandBlaettern = jetzt;
    zeige(_pos.value.round() + richtung);
  }

  void _wischStart(DragStartDetails _) => _pos.stop();

  void _wischUpdate(DragUpdateDetails d) {
    if (widget.anzahl == 0) return;
    _pos.value = (_pos.value - d.delta.dx / _pixelProSchritt).clamp(-0.4, widget.anzahl - 0.6);
  }

  void _wischEnde(DragEndDetails d) {
    final schwung = -d.velocity.pixelsPerSecond.dx / _pixelProSchritt;
    zeige((_pos.value + schwung * 0.22).round());
  }

  void _scroll(PointerSignalEvent e) {
    if (e is PointerScrollEvent) {
      final delta = e.scrollDelta.dx.abs() > e.scrollDelta.dy.abs() ? e.scrollDelta.dx : e.scrollDelta.dy;
      if (delta.abs() < 1) return;
      // Ein Rad-Tick ≈ 100 px; große Sprünge (Trackpad, gebündelte
      // Ereignisse) blättern entsprechend mehrere Karten.
      final schritte = math.max(1, (delta.abs() / 100).round()) * delta.sign.toInt();
      zeige((_pos.isAnimating ? _ziel : _pos.value.round()) + schritte);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, grenzen) {
      _breite = grenzen.maxWidth;
      final hoeheFuerKarte = grenzen.maxHeight - 8;
      _kartenBreite = math.max(1.0, math.min(hoeheFuerKarte / kCoverFlowSeitenverhaeltnis, grenzen.maxWidth * 0.42));
      return Listener(
        onPointerSignal: _scroll,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: _wischStart,
          onHorizontalDragUpdate: _wischUpdate,
          onHorizontalDragEnd: _wischEnde,
          child: AnimatedBuilder(
            animation: Listenable.merge([_pos, _lueckePos, _lueckeOffen]),
            builder: (context, _) => _stapel(context, grenzen),
          ),
        ),
      );
    },
  );

  Widget _stapel(BuildContext context, BoxConstraints grenzen) {
    final w = _kartenBreite;
    final h = w * kCoverFlowSeitenverhaeltnis;
    final oben = math.max(4.0, (grenzen.maxHeight - h) / 2);
    final mitteX = grenzen.maxWidth / 2;
    final pos = _pos.value;

    final sichtbar = <(int, double)>[];
    for (var i = 0; i < widget.anzahl; i++) {
      final d = _anzeigeIndex(i) - pos;
      if (d.abs() > _maxJeSeite + 0.5 || _xFuer(d).abs() > mitteX + w) continue;
      sichtbar.add((i, d));
    }
    // Hinten zuerst malen: die Karte in der Mitte liegt obenauf.
    sichtbar.sort((a, b) => b.$2.abs().compareTo(a.$2.abs()));

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        for (final (i, d) in sichtbar)
          Positioned(
            key: ValueKey(i),
            left: mitteX - w / 2 + _xFuer(d),
            top: oben,
            width: w,
            height: h,
            child: _karte(context, i, d, w),
          ),
      ],
    );
  }

  Widget _karte(BuildContext context, int i, double d, double w) {
    final a = d.abs();
    // Bis zum Nachbarn auf dessen Drehung, dahinter auf die volle Drehung.
    final drehung = a <= 1 ? a * _nachbarDrehung : _nachbarDrehung + (a - 1).clamp(0.0, 1.0) * (1.05 - _nachbarDrehung);
    final schrumpfen = (a.clamp(0.0, 1.0) * (_dreiNebeneinander ? 0.06 : 0.12)) + (a - 1).clamp(0.0, 1.0) * 0.06;
    final matrix =
        Matrix4.identity()
          ..setEntry(3, 2, 0.45 / w)
          ..rotateY(drehung)
          ..scaleByDouble(1 - schrumpfen, 1 - schrumpfen, 1, 1);
    final abdunkeln = ((_dreiNebeneinander ? (a - 1).clamp(0.0, 9.0) + a * 0.3 : a) * 0.35).clamp(0.0, 0.55);
    final istMitte = a < 0.5;

    final karte = _gebauteKarte(context, i);
    Widget vorne = Stack(
      fit: StackFit.expand,
      children: [
        karte,
        if (abdunkeln > 0) IgnorePointer(child: ColoredBox(color: Colors.black.withValues(alpha: abdunkeln))),
      ],
    );
    vorne = GestureDetector(onTap: istMitte ? () => widget.onMitteAngetippt?.call(i) : () => zeige(i), child: vorne);
    if (widget.interaktion != null) vorne = widget.interaktion!(context, i, vorne);

    final links = d < 0;
    Widget inhalt = vorne;
    if (links) inhalt = Transform.flip(flipX: true, child: inhalt);
    final gedreht = Transform(alignment: Alignment.center, transform: matrix, child: RepaintBoundary(child: inhalt));
    if (!links) return gedreht;
    // Linke Karten = gespiegelte rechte Karten. Der Web-Renderer verwirft
    // perspektivisch nach links gedrehte Ebenen (er verrechnet die
    // Perspektive mit globalen Koordinaten und landet hinter dem
    // Fluchtpunkt); nach rechts gedreht ist dagegen immer sicher. Spiegeln
    // außen und innen ergibt mathematisch dieselbe Linksdrehung, aber jede
    // Ebene für sich bleibt unkritisch — RepaintBoundary hält sie getrennt.
    return Transform.flip(flipX: true, child: RepaintBoundary(child: gedreht));
  }
}
