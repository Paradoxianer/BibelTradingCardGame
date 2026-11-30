import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';

import '../../data/sammlung_repository.dart';
import '../../l10n/sprache.dart';
import '../widgets/karten_widget.dart';

/// Packs öffnen (docs/SAMMLUNG.md): eine Karte nach der anderen aufdecken —
/// mit Seltenheit und „Neu!", wenn man sie noch nicht besaß.
class PackScreen extends StatefulWidget {
  final Kartenset kartenset;

  const PackScreen({super.key, required this.kartenset});

  @override
  State<PackScreen> createState() => _PackScreenState();
}

class _PackScreenState extends State<PackScreen> {
  PackArt? _art;
  List<Karte> _karten = const [];
  Set<String> _vorherBesessen = const {};
  int _aufgedeckt = 0;

  @override
  void initState() {
    super.initState();
    _naechstesPack();
  }

  Future<void> _naechstesPack() async {
    final offen = SammlungRepository.packs();
    if (offen.isEmpty) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final vorher = {
      for (final e in (SammlungRepository.laden() ?? const {}).entries)
        if (e.value > 0) e.key,
    };
    final karten = await SammlungRepository.packOeffnen(widget.kartenset.alleKarten);
    if (!mounted || karten == null) return;
    setState(() {
      _art = offen.first;
      _karten = karten;
      _vorherBesessen = vorher;
      _aufgedeckt = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final art = _art;
    final fertig = _aufgedeckt >= _karten.length && _karten.isNotEmpty;
    final restPacks = SammlungRepository.packs().length;
    return Scaffold(
      backgroundColor: const Color(0xFF14241A),
      appBar: AppBar(
        title: Text(art == null ? '' : l.packOeffnenTitel(packName(l, art))),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: fertig ? null : () => setState(() => _aufgedeckt++),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < _karten.length; i++)
                      _PackKarte(
                        key: ValueKey('pack-karte-$i'),
                        karte: _karten[i],
                        offen: i < _aufgedeckt,
                        neu: !_vorherBesessen.contains(_karten[i].id),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                if (!fertig)
                  Text(l.packTippen, style: const TextStyle(color: Colors.white70))
                else
                  FilledButton(
                    key: const ValueKey('pack-weiter'),
                    onPressed: restPacks > 0
                        ? _naechstesPack
                        : () => Navigator.of(context).pop(),
                    child: Text(restPacks > 0 ? l.packNaechstes : l.packFertig),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PackKarte extends StatelessWidget {
  final Karte karte;
  final bool offen;
  final bool neu;

  const _PackKarte({super.key, required this.karte, required this.offen, required this.neu});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const breite = 150.0;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (kind, animation) => ScaleTransition(scale: animation, child: kind),
      child: offen
          ? Column(
              key: const ValueKey('offen'),
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      if (karte.seltenheit != 'haeufig')
                        BoxShadow(
                          color: seltenheitsFarbe(karte.seltenheit).withValues(alpha: 0.8),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                    ],
                  ),
                  child: KartenWidget.handkarte(karte, ansicht: KartenAnsicht.voll, breite: breite),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      seltenheitName(l, karte.seltenheit),
                      style: TextStyle(color: seltenheitsFarbe(karte.seltenheit), fontWeight: FontWeight.bold),
                    ),
                    if (neu) ...[
                      const SizedBox(width: 8),
                      Text(l.karteNeu, style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                    ],
                  ],
                ),
              ],
            )
          : SizedBox(
              key: const ValueKey('zu'),
              width: breite,
              height: KartenWidget.hoeheFuer(breite, KartenAnsicht.voll) + 26,
              child: KartenWidget.verdeckt(karte, breite: breite),
            ),
    );
  }
}
