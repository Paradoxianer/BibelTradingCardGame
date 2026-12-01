import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';

import '../../l10n/sprache.dart';
import '../widgets/karten_widget.dart';

/// Ende der Partie: wer gewonnen hat, ein kurzer Rückblick und die
/// Lernsätze der Karten, die die Menschen gespielt haben (PLAN M4.4) — das
/// eigentliche Ziel des Spiels.
class SiegScreen extends StatefulWidget {
  final GameState spiel;
  final VoidCallback onNeuesSpiel;

  /// Verbucht das Partie-Ende für die Sammlung und liefert die gewonnenen
  /// Packs (docs/SAMMLUNG.md); `null` = Partie zählt nicht.
  final Future<List<PackArt>> Function(bool menschGewinnt)? belohnung;

  /// Öffnet den Pack-Bildschirm.
  final VoidCallback? onPacksOeffnen;

  /// Ob ein Spieler vom Computer gespielt wurde; dessen Karten zählen nicht
  /// zum „Das hast du heute gelernt".
  final bool Function(String spielerId) istBot;

  const SiegScreen({
    super.key,
    required this.spiel,
    required this.onNeuesSpiel,
    this.istBot = _keinBot,
    this.belohnung,
    this.onPacksOeffnen,
  });

  static bool _keinBot(String _) => false;

  @override
  State<SiegScreen> createState() => _SiegScreenState();
}

class _SiegScreenState extends State<SiegScreen> {
  List<PackArt> _packs = const [];

  GameState get spiel => widget.spiel;
  bool Function(String) get istBot => widget.istBot;

  @override
  void initState() {
    super.initState();
    final belohnung = widget.belohnung;
    if (belohnung != null) {
      final menschGewinnt = !istBot(spiel.gewinnerId!);
      belohnung(menschGewinnt).then((p) {
        if (mounted) setState(() => _packs = p);
      });
    }
  }

  /// Gespielte Karten der Menschen mit Lernsatz, jede einmal, in der
  /// Reihenfolge, in der sie auf den Feldern liegen (unten zuerst).
  List<Karte> _gelernt() {
    final gesehen = <String>{};
    final karten = <Karte>[];
    for (final s in spiel.spieler.where((s) => !istBot(s.id))) {
      for (final feld in s.spielfelder) {
        for (final lage in feld.stapel.reversed) {
          final k = lage.karte;
          if (k.kategorie == Kategorie.evil || k.kategorie == Kategorie.start) {
            continue;
          }
          if (k.lernsatz != null && gesehen.add(k.id)) karten.add(k);
        }
      }
    }
    return karten;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final gewinner = spiel.spieler.firstWhere((s) => s.id == spiel.gewinnerId);
    final botGewinnt = istBot(gewinner.id);
    final gelernt = _gelernt();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Icon(
                  botGewinnt ? Icons.sentiment_satisfied_alt : Icons.emoji_events,
                  color: Colors.amber,
                  size: 72,
                ),
                const SizedBox(height: 12),
                Text(
                  botGewinnt ? l.siegVerloren(gewinner.name) : l.siegGewinnt(gewinner.name),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  l.siegRunden(spiel.rundeNummer),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                for (final s in spiel.spieler)
                  Text(
                    l.siegZeile(s.name, s.heiligkeit),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: s.id == gewinner.id ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                const SizedBox(height: 20),
                if (_packs.isNotEmpty) ...[
                  Card(
                    key: const ValueKey('sieg-belohnung'),
                    color: const Color(0xFFFFF8E1),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text(l.siegBelohnung, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final p in _packs)
                                Chip(
                                  avatar: const Icon(Icons.card_giftcard, size: 18),
                                  label: Text(packName(l, p)),
                                ),
                            ],
                          ),
                          if (widget.onPacksOeffnen != null)
                            FilledButton.icon(
                              onPressed: widget.onPacksOeffnen,
                              icon: const Icon(Icons.auto_awesome),
                              label: Text(l.packsOeffnen(_packs.length)),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Center(
                  child: FilledButton(
                    onPressed: widget.onNeuesSpiel,
                    child: Text(l.neuesSpiel),
                  ),
                ),
                if (gelernt.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(
                    l.siegGelerntTitel,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  for (final k in gelernt)
                    Card(
                      key: ValueKey('gelernt-${k.id}'),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: Container(
                          width: 10,
                          height: 40,
                          decoration: BoxDecoration(
                            color: kategorieFarbe(k.kategorie),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        title: Text(k.lernsatz!),
                        subtitle: Text('${k.name} · ${k.vers.stelle}'),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
