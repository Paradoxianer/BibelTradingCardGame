import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';

import '../../l10n/sprache.dart';
import 'loch_stanzung.dart';
import 'slot_layout.dart';
import 'slot_symbole.dart';

/// Wie viel einer Karte gezeigt wird. **Kein** zweites Design: in beiden
/// Fällen dieselben Elemente in derselben Gestaltung, nur unterschiedlich
/// dicht angeordnet (ARCHITEKTUR §3).
enum KartenAnsicht {
  /// Hand, Spielfeld, Ziehstapel: Slot-Kreise und Namensleiste liegen auf
  /// dem Artwork, Bibeltext und Effekt entfallen — etwa halbe Höhe.
  kompakt,

  /// Detailansicht: Slot-Zeile, Artwork, Name, Bibeltext mit Versangabe,
  /// Effekt und card_id.
  voll,
}

/// Rahmenfarbe nach Seltenheit — dadurch ist auch in der kompakten Ansicht
/// immer erkennbar, wie selten eine Karte ist (KARTEN_SPEZIFIKATION §7).
Color seltenheitsFarbe(String seltenheit) => switch (seltenheit) {
  'einzigartig' => const Color(0xFFD4AF37), // Gold
  'episch' => const Color(0xFF8E44AD), // Violett
  'selten' => const Color(0xFF2E86C1), // Blau
  _ => const Color(0xFF7F8C8D), // Grau, häufig
};

/// Hintergrundfarbe der Namensleiste nach Kategorie — in [KartenAnsicht.kompakt]
/// die einzige Kategorie-Kennzeichnung auf der Karte, in [KartenAnsicht.voll]
/// dieselbe Färbung an derselben Stelle. Bewusst als eigene Funktion (nicht
/// im Enum): eine neue Kategorie (z.B. „Gaben" — Wirken des Heiligen Geistes,
/// noch nicht in [Kategorie] aufgenommen, das ist eine Regelwerk-Entscheidung)
/// braucht dann nur eine weitere Zeile hier.
Color kategorieFarbe(Kategorie kategorie) => switch (kategorie) {
  Kategorie.gebet => const Color(0xFFE1D5F5), // Violett
  Kategorie.glauben => const Color(0xFFFCE9B8), // Gold
  Kategorie.tun => const Color(0xFFD3F0D6), // Grün
  Kategorie.lehre => const Color(0xFFCFE3F7), // Blau
  Kategorie.gottesdienst => const Color(0xFFFBDCC0), // Orange
  Kategorie.evil => const Color(0xFFF3CFCF), // Rot, gedämpft
  Kategorie.start => Colors.white,
};

const String _artworkKlein = 'assets/artwork/Placeholder_klein.jpg';

/// Die **einzige** Kartendarstellung der App — für Handkarten, Spielfelder,
/// Ziehstapel und Rückseiten. Eine physische Karte ist ein Objekt und sieht
/// überall gleich aus; deshalb gibt es genau eine Gestaltung.
class KartenWidget extends StatelessWidget {
  /// `null` = leeres Spielfeld.
  final Karte? karte;

  /// Immer 6 Zellen, in Anzeigereihenfolge.
  final List<SlotAnzeige> slots;

  final KartenAnsicht ansicht;

  /// `null` = die Karte füllt die verfügbare Fläche, so groß wie es das
  /// feste Seitenverhältnis (aus [ansicht]) erlaubt, statt einer festen
  /// Pixelbreite — die einzige Stelle, die das Seitenverhältnis kennt, damit
  /// Aufrufer (z. B. ein CoverFlow-Karussell mit sich ändernder Fensterform)
  /// nicht selbst nachrechnen müssen und dabei aus dem Ruder laufen können.
  final double? breite;

  final bool rueckseite;

  const KartenWidget({
    super.key,
    required this.karte,
    required this.slots,
    this.ansicht = KartenAnsicht.kompakt,
    this.breite = 120,
    this.rueckseite = false,
  });

  factory KartenWidget.handkarte(
    Karte karte, {
    Key? key,
    KartenAnsicht ansicht = KartenAnsicht.kompakt,
    double? breite = 120,
  }) => KartenWidget(
    key: key,
    karte: karte,
    slots: slotsFuerKarte(karte),
    ansicht: ansicht,
    breite: breite,
  );

  /// Verdeckte Karte: fremde Hand oder oberste Deckkarte (REGELWERK D9).
  factory KartenWidget.verdeckt(
    Karte karte, {
    Key? key,
    double? breite = 120,
  }) => KartenWidget(
    key: key,
    karte: karte,
    slots: slotsFuerVerdeckteKarte(karte),
    breite: breite,
    rueckseite: true,
  );

  static double hoeheFuer(double breite, KartenAnsicht ansicht) =>
      ansicht == KartenAnsicht.voll ? breite * 1.5 : breite * 0.92;

  @override
  Widget build(BuildContext context) {
    if (breite != null) return _koerper(context, breite!);
    return LayoutBuilder(
      builder: (context, grenzen) => Center(child: _koerper(context, _breiteAus(grenzen))),
    );
  }

  /// Größte Breite, bei der sowohl Breite als auch Höhe der Karte (festes
  /// Verhältnis über [hoeheFuer]) noch in [grenzen] passen — genau das,
  /// was [AspectRatio] intern tut, nur dass hier die Zahl selbst gebraucht
  /// wird, weil Schriftgrößen etc. proportional zur Breite gerechnet werden.
  double _breiteAus(BoxConstraints grenzen) {
    final ausBreite = grenzen.hasBoundedWidth ? grenzen.maxWidth : double.infinity;
    final ausHoeheVerfuegbar = grenzen.hasBoundedHeight ? grenzen.maxHeight : double.infinity;
    final ausHoehe = ausHoeheVerfuegbar / (ansicht == KartenAnsicht.voll ? 1.5 : 0.92);
    final b = ausBreite < ausHoehe ? ausBreite : ausHoehe;
    return b.isFinite ? b : 120; // Fallback, falls nichts begrenzt ist
  }

  Widget _koerper(BuildContext context, double breite) {
    final hoehe = hoeheFuer(breite, ansicht);
    final eckenRadius = breite / 14;
    final layout = SlotLayout.fuerKarte(breite);
    final k = karte;
    if (k == null) return _LeeresFeld(breite: breite, hoehe: hoehe);

    final loecher = [
      for (var i = 0; i < slots.length; i++)
        if (slots[i].symbol is Loch && !slots[i].verdeckt) i,
    ];

    // Screenreader: verdeckte Karten verraten ihren Namen nicht.
    return Semantics(
      label: rueckseite ? null : '${k.name}, ${k.vers.stelle}',
      child: SizedBox(
      width: breite,
      height: hoehe,
      // Erst ausstanzen, dann zeichnen: an den Lochstellen ist die Karte
      // wirklich durchsichtig, dort scheint durch, was darunter liegt.
      child: ClipPath(
        clipper: LochStanzung(
          loecher: loecher,
          layout: layout,
          eckenRadius: eckenRadius,
        ),
        // Der Rahmen liegt bewusst NICHT als `border` am Container: ein
        // Border rückt den Inhalt um seine Breite ein, der Clip-Pfad rechnet
        // aber in Koordinaten der ganzen Karte — die Löcher säßen dann neben
        // den gezeichneten Kreisen. Deshalb wird er obenauf gemalt.
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: Colors.white,
              child: ansicht == KartenAnsicht.voll
                  ? _VolleKarte(
                      karte: k,
                      slots: slots,
                      breite: breite,
                      layout: layout,
                    )
                  : _KompakteKarte(
                      karte: k,
                      slots: slots,
                      breite: breite,
                      layout: layout,
                      rueckseite: rueckseite,
                    ),
            ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: seltenheitsFarbe(k.seltenheit),
                    width: breite / 40,
                  ),
                  borderRadius: BorderRadius.circular(eckenRadius),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// Ein Spielfeld: die Karten liegen **wirklich** übereinander, exakt
/// deckungsgleich (die Slots aller Karten sitzen an derselben Stelle,
/// KARTEN_SPEZIFIKATION §1). Was durch ein Loch zu sehen ist, ergibt sich
/// dadurch von selbst aus der Stapelung — es muss nicht ausgerechnet werden.
class StapelWidget extends StatelessWidget {
  final Spielfeld feld;
  final double breite;
  final KartenAnsicht ansicht;

  const StapelWidget({
    super.key,
    required this.feld,
    this.breite = 120,
    this.ansicht = KartenAnsicht.kompakt,
  });

  @override
  Widget build(BuildContext context) {
    final hoehe = KartenWidget.hoeheFuer(breite, ansicht);
    if (feld.istLeer) return _LeeresFeld(breite: breite, hoehe: hoehe);

    return SizedBox(
      width: breite,
      height: hoehe,
      child: Stack(
        children: [
          // Unterste Karte zuerst, oberste zuletzt.
          for (final lage in feld.stapel.reversed)
            Positioned.fill(
              child: KartenWidget.handkarte(
                lage.karte,
                ansicht: ansicht,
                breite: breite,
              ),
            ),
          // Obenauf: welche Spalte gerade zählt — deutlich, nicht nur über
          // die kleinen Dreiecke auf der Karte.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                key: const ValueKey('wertungs-markierung'),
                painter: WertungsMarkierung(
                  wertung: werteFeld(feld, 0),
                  layout: SlotLayout.fuerKarte(breite),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Leeres Spielfeld — kein Karton, nur ein Ablageplatz auf dem Brett.
class _LeeresFeld extends StatelessWidget {
  final double breite;
  final double hoehe;

  const _LeeresFeld({required this.breite, required this.hoehe});

  @override
  Widget build(BuildContext context) => Container(
    width: breite,
    height: hoehe,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(color: Colors.white38, width: breite / 40),
      borderRadius: BorderRadius.circular(breite / 14),
    ),
    child: Text(
      context.l10n.stapelLeer,
      style: const TextStyle(fontSize: 10, color: Colors.white54),
    ),
  );
}

/// Kompakt: Artwork als Fläche, Slot-Kreise oben darauf, Namensleiste unten
/// darauf. Dieselben Elemente wie in der Vollansicht, nur verdichtet.
class _KompakteKarte extends StatelessWidget {
  final Karte karte;
  final List<SlotAnzeige> slots;
  final double breite;
  final SlotLayout layout;
  final bool rueckseite;

  const _KompakteKarte({
    required this.karte,
    required this.slots,
    required this.breite,
    required this.layout,
    required this.rueckseite,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (rueckseite) const _Rueckseitenmuster() else const _Artwork(),
        _SlotBand(slots: slots, layout: layout, breite: breite),
        _Kennzeichen(karte: karte, layout: layout, breite: breite, rueckseite: rueckseite),
        if (!rueckseite)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _Namensleiste(karte: karte, breite: breite),
          ),
      ],
    );
  }
}

/// Voll: Slot-Zeile, Artwork, Name, Bibeltext mit Versangabe, Effekt, card_id.
class _VolleKarte extends StatelessWidget {
  final Karte karte;
  final List<SlotAnzeige> slots;
  final double breite;
  final SlotLayout layout;

  const _VolleKarte({
    required this.karte,
    required this.slots,
    required this.breite,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final klein = TextStyle(fontSize: breite / 26, color: Colors.grey.shade700);
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: layout.oben + layout.zelle + breite / 40),
            AspectRatio(aspectRatio: 1373 / 971, child: const _Artwork()),
            _Namensleiste(karte: karte, breite: breite),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(breite / 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Die Bibelstelle steht schon in der Namensleiste oben —
                    // hier nur der Text, keine zweite Angabe der Stelle.
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Der Lernsatz ist die Botschaft der Karte in
                            // Kinderworten — zuerst, damit man ihn auch
                            // liest, wenn der Bibeltext lang ist.
                            if (karte.lernsatz case final satz?) ...[
                              Text(
                                satz,
                                key: const ValueKey('karte-lernsatz'),
                                style: TextStyle(
                                  fontSize: breite / 21,
                                  fontWeight: FontWeight.w600,
                                  height: 1.25,
                                ),
                              ),
                              SizedBox(height: breite / 40),
                            ],
                            if (karte.effekt != null || karte.sofort) ...[
                              _FaehigkeitsZeile(karte: karte, breite: breite),
                              SizedBox(height: breite / 40),
                            ],
                            Text(
                              karte.vers.text,
                              style: TextStyle(
                                fontSize: breite / 24,
                                height: 1.25,
                                fontStyle: karte.lernsatz == null
                                    ? FontStyle.normal
                                    : FontStyle.italic,
                                color: karte.lernsatz == null
                                    ? null
                                    : Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: breite / 40),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(karte.cardId, style: klein),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        _SlotBand(slots: slots, layout: layout, breite: breite),
        _Kennzeichen(karte: karte, layout: layout, breite: breite, rueckseite: false),
      ],
    );
  }
}

/// Die Slot-Zeile an genau der Stelle, an der auch gestanzt wird.
class _SlotBand extends StatelessWidget {
  final List<SlotAnzeige> slots;
  final SlotLayout layout;
  final double breite;

  const _SlotBand({
    required this.slots,
    required this.layout,
    required this.breite,
  });

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: SlotSymbole(zellen: slots, layout: layout),
  );
}

class _Namensleiste extends StatelessWidget {
  final Karte karte;
  final double breite;

  const _Namensleiste({required this.karte, required this.breite});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: breite / 26,
        vertical: breite / 40,
      ),
      color: kategorieFarbe(karte.kategorie).withValues(alpha: 0.92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            karte.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: breite / 13,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
          if (karte.vers.stelle.isNotEmpty)
            Text(
              karte.vers.stelle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: breite / 17,
                fontStyle: FontStyle.italic,
                color: Colors.grey.shade700,
              ),
            ),
        ],
      ),
    );
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork();

  @override
  Widget build(BuildContext context) => Image.asset(
    _artworkKlein,
    fit: BoxFit.cover,
    errorBuilder: (context, fehler, spur) =>
        ColoredBox(color: Colors.blueGrey.shade100),
  );
}

class _Rueckseitenmuster extends StatelessWidget {
  const _Rueckseitenmuster();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.indigo.shade300, Colors.indigo.shade700],
      ),
    ),
  );
}

/// Markiert auf einem Stapel jede Spalte, die bei der Wertung zählt: ein
/// kräftiger Ring um das sichtbare Symbol (grün = Plus, rot = Minus) und
/// darunter der Wert als Plakette.
class WertungsMarkierung extends CustomPainter {
  final FeldWertung wertung;
  final SlotLayout layout;

  const WertungsMarkierung({required this.wertung, required this.layout});

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in wertung.slots) {
      if (s.punkte == 0) continue;
      final mitte = layout.mitte(kSlotOrder.indexOf(s.slot));
      final farbe = s.punkte > 0 ? const Color(0xFF00E676) : const Color(0xFFFF1744);
      final dicke = layout.zelle * 0.16;
      final r = layout.symbolRadius + dicke * 0.9;
      canvas.drawCircle(
        mitte,
        r + dicke * 0.5,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = dicke * 0.6,
      );
      canvas.drawCircle(
        mitte,
        r,
        Paint()
          ..color = farbe
          ..style = PaintingStyle.stroke
          ..strokeWidth = dicke,
      );
      final text = TextPainter(
        text: TextSpan(
          text: s.punkte > 0 ? '+${s.punkte}' : '${s.punkte}',
          style: TextStyle(
            color: Colors.white,
            fontSize: layout.zelle * 0.42,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final plakette = Rect.fromCenter(
        center: mitte + Offset(0, layout.zelle * 0.78),
        width: text.width + layout.zelle * 0.22,
        height: text.height + layout.zelle * 0.12,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(plakette, Radius.circular(plakette.height / 2)),
        Paint()..color = farbe,
      );
      text.paint(canvas, plakette.center - Offset(text.width / 2, text.height / 2));
    }
  }

  @override
  bool shouldRepaint(WertungsMarkierung alt) =>
      alt.layout.zelle != layout.zelle ||
      alt.wertung.slots.map((s) => s.punkte).join() !=
          wertung.slots.map((s) => s.punkte).join();
}

/// Kleine Plaketten oben rechts auf dem Bild: Blitz = Fähigkeit,
/// Schild = Sofort-Reaktion. Auf der Rückseite nur das Schild — man soll
/// sehen, dass sich jemand wehren *könnte* (REGELWERK D4).
class _Kennzeichen extends StatelessWidget {
  final Karte karte;
  final SlotLayout layout;
  final double breite;
  final bool rueckseite;

  const _Kennzeichen({
    required this.karte,
    required this.layout,
    required this.breite,
    required this.rueckseite,
  });

  @override
  Widget build(BuildContext context) {
    final zeichen = [
      if (!rueckseite && karte.effekt != null)
        (Icons.bolt, const Color(0xFFFFB300), 'kennzeichen-faehigkeit'),
      if (karte.sofort)
        (Icons.shield, const Color(0xFF1E88E5), 'kennzeichen-sofort'),
    ];
    if (zeichen.isEmpty) return const SizedBox.shrink();
    final groesse = breite / 6.5;
    return Positioned(
      top: layout.oben + layout.zelle + breite / 30,
      right: breite / 20,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (icon, farbe, schluessel) in zeichen)
            Container(
              key: ValueKey(schluessel),
              margin: EdgeInsets.only(left: groesse / 6),
              width: groesse,
              height: groesse,
              decoration: BoxDecoration(
                color: farbe,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: groesse / 12),
                boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 3)],
              ),
              child: Icon(icon, size: groesse * 0.7, color: Colors.white),
            ),
        ],
      ),
    );
  }
}

/// In der Vollansicht: was die Karte kann, in Worten.
class _FaehigkeitsZeile extends StatelessWidget {
  final Karte karte;
  final double breite;

  const _FaehigkeitsZeile({required this.karte, required this.breite});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final stil = TextStyle(fontSize: breite / 24, height: 1.2, fontWeight: FontWeight.w600);
    Widget zeile(IconData icon, Color farbe, String text) => Padding(
      padding: EdgeInsets.only(top: breite / 80),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: breite / 18, color: farbe),
          SizedBox(width: breite / 60),
          Expanded(child: Text(text, style: stil)),
        ],
      ),
    );
    return Column(
      key: const ValueKey('karte-faehigkeit'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (karte.effekt case final e?) zeile(Icons.bolt, const Color(0xFFFFA000), faehigkeitText(l, e)),
        if (karte.sofort) zeile(Icons.shield, const Color(0xFF1E88E5), l.sofortHinweis),
      ],
    );
  }
}
