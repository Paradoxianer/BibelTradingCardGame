import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Seitenverhältnis Höhe/Breite einer Karte in voller Ansicht
/// (entspricht [KartenWidget.hoeheFuer] mit `KartenAnsicht.voll`).
const double kCoverFlowSeitenverhaeltnis = 1.5;

/// Coverflow wie im klassischen iTunes: die mittlere Karte frontal, die
/// Nachbarn perspektivisch zur Mitte gedreht und eng hintereinander
/// gestapelt, darunter eine schwache Spiegelung.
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

  /// Reine Darstellung der Karte (wird auch für die Spiegelung genutzt,
  /// darf deshalb keine Gesten tragen).
  final Widget Function(BuildContext context, int index) karteBauen;

  /// Optional: hüllt die Karte in Gesten (Draggable o. Ä.).
  final Widget Function(BuildContext context, int index, Widget karte)? interaktion;

  final ValueChanged<int>? onMitteGeaendert;
  final ValueChanged<int>? onMitteAngetippt;
  final int? luecke;
  final bool spiegelung;

  const CoverFlow({
    super.key,
    required this.anzahl,
    required this.karteBauen,
    this.interaktion,
    this.onMitteGeaendert,
    this.onMitteAngetippt,
    this.luecke,
    this.spiegelung = true,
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

  double get _seitenStart => _kartenBreite * 0.68;

  /// Auf breiten Bildschirmen weiter auffächern (ca. 6 Karten je Seite
  /// füllen die Breite), auf schmalen eng wie im Original.
  double get _seitenAbstand =>
      ((_breite / 2 - _seitenStart - _kartenBreite * 0.5) / 6).clamp(_kartenBreite * 0.2, _kartenBreite * 0.42);
  double get _pixelProSchritt => _kartenBreite * 0.45;

  int get mitte => _mitte;

  @override
  void initState() {
    super.initState();
    _pos.addListener(_mitteMelden);
    if (widget.luecke != null) {
      _lueckePos.value = widget.luecke!.toDouble();
      _lueckeOffen.value = 1;
    }
  }

  @override
  void didUpdateWidget(CoverFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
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
    final ziel = index.clamp(0, widget.anzahl - 1).toDouble();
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
      zeige(_pos.value.round() + delta.sign.toInt());
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, grenzen) {
      _breite = grenzen.maxWidth;
      final spiegelAnteil = widget.spiegelung ? 0.22 : 0.0;
      final hoeheFuerKarte = grenzen.maxHeight / (1 + spiegelAnteil) - 8;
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
            builder: (context, _) => _stapel(context, grenzen, spiegelAnteil),
          ),
        ),
      );
    },
  );

  Widget _stapel(BuildContext context, BoxConstraints grenzen, double spiegelAnteil) {
    final w = _kartenBreite;
    final h = w * kCoverFlowSeitenverhaeltnis;
    final gesamtHoehe = h * (1 + spiegelAnteil);
    final oben = math.max(4.0, (grenzen.maxHeight - gesamtHoehe) / 2);
    final mitteX = grenzen.maxWidth / 2;
    final pos = _pos.value;

    final sichtbar = <(int, double)>[];
    for (var i = 0; i < widget.anzahl; i++) {
      final d = _anzeigeIndex(i) - pos;
      if (_xFuer(d).abs() > mitteX + w) continue;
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
            height: gesamtHoehe,
            child: _karte(context, i, d, w, h, spiegelAnteil),
          ),
      ],
    );
  }

  Widget _karte(BuildContext context, int i, double d, double w, double h, double spiegelAnteil) {
    final seitlich = d.clamp(-1.0, 1.0);
    final matrix =
        Matrix4.identity()
          ..setEntry(3, 2, 0.45 / w)
          ..rotateY(seitlich.abs() * 1.05)
          ..scaleByDouble(1 - seitlich.abs() * 0.12, 1 - seitlich.abs() * 0.12, 1, 1);
    // Drehpunkt = Mitte der Karte (nicht der Karte + Spiegelung).
    final dreh = Alignment(0, (h / 2) / (h * (1 + spiegelAnteil) / 2) - 1);
    final abdunkeln = (d.abs() * 0.35).clamp(0.0, 0.55);
    final istMitte = d.abs() < 0.5;

    final karte = widget.karteBauen(context, i);
    Widget vorne = Stack(
      fit: StackFit.expand,
      children: [
        karte,
        if (abdunkeln > 0) IgnorePointer(child: ColoredBox(color: Colors.black.withValues(alpha: abdunkeln))),
      ],
    );
    vorne = GestureDetector(onTap: istMitte ? () => widget.onMitteAngetippt?.call(i) : () => zeige(i), child: vorne);
    if (widget.interaktion != null) vorne = widget.interaktion!(context, i, vorne);

    final links = seitlich < 0;
    Widget inhalt = Column(
      children: [
        SizedBox(width: w, height: h, child: vorne),
        if (spiegelAnteil > 0)
          SizedBox(
            key: const ValueKey('coverflow-spiegelung'),
            width: w,
            height: h * spiegelAnteil,
            child: IgnorePointer(
              child: ExcludeSemantics(child: _Spiegelung(hoehe: h, anteil: spiegelAnteil, child: karte)),
            ),
          ),
      ],
    );
    if (links) inhalt = Transform.flip(flipX: true, child: inhalt);
    final gedreht = Transform(alignment: dreh, transform: matrix, child: RepaintBoundary(child: inhalt));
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

class _Spiegelung extends StatelessWidget {
  final double hoehe;
  final double anteil;
  final Widget child;
  const _Spiegelung({required this.hoehe, required this.anteil, required this.child});

  @override
  Widget build(BuildContext context) => ClipRect(
    child: OverflowBox(
      alignment: Alignment.topCenter,
      minHeight: hoehe,
      maxHeight: hoehe,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback:
            (r) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, anteil],
              colors: [Colors.white.withValues(alpha: 0.28), Colors.white.withValues(alpha: 0)],
            ).createShader(r),
        child: Transform.flip(flipY: true, child: child),
      ),
    ),
  );
}
