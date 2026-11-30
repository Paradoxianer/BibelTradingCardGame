import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';

import '../../bloc/game_ui_state.dart';
import '../../l10n/sprache.dart';
import '../hinweise.dart';

/// Eine Zeile oben auf dem Brett: was jetzt zu tun ist (PLAN M3.3).
class NaechsterSchritt extends StatelessWidget {
  final GameUiState state;

  const NaechsterSchritt({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final spiel = state.spiel;
    final auswahl = state.ausgewaehlteHandkarte;
    final text = switch (spiel.phase) {
      ZugPhase.bauen when auswahl != null => l.jetztFeldWaehlen(auswahl.name),
      ZugPhase.bauen => l.jetztBauen,
      ZugPhase.evilSpielen when auswahl != null => l.jetztEvilZiel(
        auswahl.name,
      ),
      ZugPhase.evilSpielen when evilMoeglich(state) => l.jetztEvil,
      ZugPhase.evilSpielen => l.jetztBeenden,
      ZugPhase.reaktion => l.jetztReaktion(
        spiel.spielerMitId(spiel.pendingEvilOpferId!).name,
      ),
    };
    return Container(
      key: const ValueKey('naechster-schritt'),
      width: double.infinity,
      color: const Color(0xFF14241A),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.arrow_forward, color: Colors.amber, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

/// Was der Gegner (meist der Computer) seit dem eigenen letzten Zug getan
/// hat — sonst wären Bot-Züge unsichtbar.
class GegnerZug extends StatelessWidget {
  final GameUiState state;
  final String menschId;

  const GegnerZug({super.key, required this.state, required this.menschId});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final karten = {for (final k in state.kartenset.alleKarten) k.id: k};
    final zeilen = <String, List<String>>{};
    for (final e in state.letzteEvents) {
      switch (e) {
        case KarteGelegt(:final spielerId, :final feldIndex, :final karteId)
            when spielerId != menschId:
          (zeilen[spielerId] ??= []).add(
            l.gegnerLegte(karten[karteId]?.name ?? karteId, feldIndex + 1),
          );
        case EvilGespielt(
              :final angreiferId,
              :final zielSpielerId,
              :final zielFeldIndex,
              :final karteId,
            )
            when angreiferId != menschId && zielSpielerId == menschId:
          (zeilen[angreiferId] ??= []).add(
            l.gegnerEvil(karten[karteId]?.name ?? karteId, zielFeldIndex + 1),
          );
        case WertungBerechnet(:final wertung)
            when wertung.spielerId != menschId:
          (zeilen[wertung.spielerId] ??= []).add(
            l.gegnerWertung(mitVorzeichen(wertung.punkte)),
          );
        default:
          break;
      }
    }
    if (zeilen.isEmpty) return const SizedBox.shrink();
    return Container(
      key: const ValueKey('gegner-zug'),
      width: double.infinity,
      color: Colors.black.withValues(alpha: 0.35),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final e in zeilen.entries)
            Text(
              '${l.gegnerZugTitel(state.spiel.spielerMitId(e.key).name)} '
              '${e.value.join(' · ')}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
        ],
      ),
    );
  }
}

/// Woher die Punkte einer Wertung kamen: je Feld die Spalten, die etwas
/// beitragen, grün für Plus, rot für Minus (PLAN M3.2).
class WertungsAufschluesselung extends StatelessWidget {
  final Wertung wertung;
  final bool hell;

  const WertungsAufschluesselung({
    super.key,
    required this.wertung,
    this.hell = true,
  });

  static String slotKurz(AppLocalizations l, SlotPosition pos) =>
      switch (pos) {
        SlotPosition.v1 => '${l.personKurzVater}1',
        SlotPosition.v2 => '${l.personKurzVater}2',
        SlotPosition.s1 => '${l.personKurzSohn}1',
        SlotPosition.s2 => '${l.personKurzSohn}2',
        SlotPosition.hg1 => '${l.personKurzGeist}1',
        SlotPosition.hg2 => '${l.personKurzGeist}2',
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final grundfarbe = hell ? Colors.white : Colors.black87;
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final f in wertung.felder)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${l.feldKurz(f.feldIndex + 1)}: ',
                style: TextStyle(color: grundfarbe, fontSize: 12),
              ),
              if (f.slots.every((s) => s.punkte == 0))
                Text(
                  l.keinePunkte,
                  style: TextStyle(
                    color: grundfarbe.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              for (final s in f.slots)
                if (s.punkte != 0)
                  Container(
                    margin: const EdgeInsets.only(right: 3),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: (s.punkte > 0 ? Colors.green : Colors.red)
                          .withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${slotKurz(l, s.slot)} ${mitVorzeichen(s.punkte)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
            ],
          ),
      ],
    );
  }
}

/// Eigene letzte Wertung, aufklappbar.
class EigeneWertung extends StatelessWidget {
  final Wertung wertung;

  const EigeneWertung({super.key, required this.wertung});

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
    child: Container(
      key: const ValueKey('eigene-wertung'),
      color: Colors.black.withValues(alpha: 0.25),
      child: ExpansionTile(
        dense: true,
        initiallyExpanded: true,
        iconColor: Colors.white70,
        collapsedIconColor: Colors.white70,
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        title: Text(
          context.l10n.deineWertung(mitVorzeichen(wertung.punkte)),
          style: TextStyle(
            color: wertung.punkte > 0
                ? Colors.greenAccent
                : wertung.punkte < 0
                ? Colors.redAccent
                : Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: WertungsAufschluesselung(wertung: wertung),
          ),
        ],
      ),
    ),
  );
}

/// Ein Tipp über dem Brett mit „Verstanden".
class HinweisKarte extends StatelessWidget {
  final Hinweis hinweis;
  final VoidCallback onVerstanden;

  const HinweisKarte({
    super.key,
    required this.hinweis,
    required this.onVerstanden,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      key: ValueKey('hinweis-${hinweis.name}'),
      elevation: 8,
      color: const Color(0xFFFFF8E1),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb, color: Colors.amber, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hinweis.text(l),
                    style: const TextStyle(fontSize: 15, height: 1.3),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const ValueKey('hinweis-verstanden'),
                onPressed: onVerstanden,
                child: Text(l.verstanden),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// „?" im Spiel: die Regeln auf einer Seite, mit den echten Symbolen
/// (PLAN M3.6).
void zeigeSpickzettel(BuildContext context) {
  final l = context.l10n;
  Widget zeile(Widget bild, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        SizedBox(width: 40, height: 40, child: bild),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.spickzettel),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            zeile(
              const Icon(Icons.auto_awesome, color: Colors.amber, size: 32),
              l.spickZiel,
            ),
            zeile(
              const Icon(Icons.format_list_numbered, size: 32),
              l.spickZug,
            ),
            zeile(Image.asset('assets/artwork/V_2.png'), l.spickBunt),
            zeile(Image.asset('assets/artwork/V_-1.png'), l.spickSchwarz),
            zeile(Image.asset('assets/artwork/Empty.png'), l.spickLoch),
            zeile(
              const Icon(Icons.shield, color: Colors.redAccent, size: 32),
              l.spickEvil,
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.verstanden),
        ),
      ],
    ),
  );
}

/// Welche Karte gerade gewirkt hat — oder `null`: eine gelegte Karte mit
/// Fähigkeit, eine Sofort-Reaktion oder ein abgewehrter Angriff.
({Karte karte, bool abgewehrt})? lernMomentAus(GameUiState state) {
  final karten = {for (final k in state.kartenset.alleKarten) k.id: k};
  for (final e in state.letzteEvents.reversed) {
    switch (e) {
      case SofortGespielt(:final karteId):
        if (karten[karteId] case final k?) return (karte: k, abgewehrt: false);
      case EvilAbgewehrt(:final verteidigerId):
        // Abgewehrt durch die oberste Schutz-Karte eines Feldes.
        final verteidiger = state.spiel.spielerMitId(verteidigerId);
        for (final f in verteidiger.spielfelder) {
          final oben = f.oberste?.karte;
          if (oben != null && oben.effekt is Schutz) {
            return (karte: oben, abgewehrt: true);
          }
        }
      case KarteGelegt(:final karteId):
        final k = karten[karteId];
        if (k != null && k.effekt != null) return (karte: k, abgewehrt: false);
      default:
        break;
    }
  }
  return null;
}

/// Der Lern-Moment: Name, Wirkung und Lernsatz der Karte, die gerade
/// gewirkt hat. Gelernt wird im Moment der Wirkung (SPIELDESIGN V1).
class LernMomentKarte extends StatelessWidget {
  final Karte karte;
  final bool abgewehrt;
  final VoidCallback onSchliessen;

  const LernMomentKarte({
    super.key,
    required this.karte,
    required this.abgewehrt,
    required this.onSchliessen,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GestureDetector(
      onTap: onSchliessen,
      child: Material(
        key: const ValueKey('lern-moment'),
        elevation: 10,
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFF0D2B45),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    abgewehrt ? Icons.shield : Icons.bolt,
                    color: abgewehrt ? Colors.lightBlueAccent : Colors.amber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      abgewehrt ? '${l.lernMomentAbgewehrt} ${karte.name}' : karte.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    karte.vers.stelle,
                    style: const TextStyle(color: Colors.white60, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
              if (karte.effekt case final e?) ...[
                const SizedBox(height: 4),
                Text(faehigkeitText(l, e), style: const TextStyle(color: Colors.amberAccent)),
              ],
              if (karte.lernsatz case final satz?) ...[
                const SizedBox(height: 8),
                Text(
                  satz,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
