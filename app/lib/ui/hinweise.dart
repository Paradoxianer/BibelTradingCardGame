import 'package:btcg_engine/engine.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../bloc/game_ui_state.dart';
import '../l10n/sprache.dart';

/// Tipps, die genau dann erscheinen, wenn eine Regel zum ersten Mal greift
/// (PLAN M3.1). Jeder Tipp kommt einmal; gemerkt wird über
/// [HydratedBloc.storage], damit erfahrene Spieler nicht gestört werden.
enum Hinweis {
  ersterZug,
  zugBeenden,
  wertung,
  loch,
  evilMoeglich,
  evilErhalten,
  sofort;

  String text(AppLocalizations l) => switch (this) {
    Hinweis.ersterZug => l.hinweisErsterZug,
    Hinweis.zugBeenden => l.hinweisZugBeenden,
    Hinweis.wertung => l.hinweisWertung,
    Hinweis.loch => l.hinweisLoch,
    Hinweis.evilMoeglich => l.hinweisEvilMoeglich,
    Hinweis.evilErhalten => l.hinweisEvilErhalten,
    Hinweis.sofort => l.hinweisSofort,
  };
}

const String _speicherSchluessel = 'GeseheneHinweise';

Set<Hinweis> geseheneHinweise() {
  final namen =
      (HydratedBloc.storage.read(_speicherSchluessel) as List<dynamic>?) ??
      const [];
  return {
    for (final h in Hinweis.values)
      if (namen.contains(h.name)) h,
  };
}

Future<void> hinweisGesehen(Hinweis h) => HydratedBloc.storage.write(
  _speicherSchluessel,
  [...geseheneHinweise().map((e) => e.name), h.name],
);

/// Für die geführte erste Partie: alle Tipps wieder zeigen.
Future<void> hinweiseZuruecksetzen() =>
    HydratedBloc.storage.delete(_speicherSchluessel);

/// Der Tipp, der jetzt passt — oder `null`. [menschId] ist der Spieler, der
/// gerade vor dem Gerät sitzt.
Hinweis? passenderHinweis(
  GameUiState state,
  String menschId,
  Set<Hinweis> gesehen,
) {
  final spiel = state.spiel;
  final ich = spiel.spielerMitId(menschId);
  bool neu(Hinweis h) => !gesehen.contains(h);

  if (spiel.phase == ZugPhase.reaktion) {
    return spiel.pendingEvilOpferId == menschId && neu(Hinweis.sofort)
        ? Hinweis.sofort
        : null;
  }
  if (spiel.aktiverSpieler.id != menschId) return null;

  final evilBeiMir = ich.spielfelder.any(
    (f) => !f.istLeer && f.stapel.first.karte.kategorie == Kategorie.evil,
  );
  if (evilBeiMir && neu(Hinweis.evilErhalten)) return Hinweis.evilErhalten;

  final wertung = state.letzteWertungen[menschId];
  if (wertung != null && spiel.phase == ZugPhase.bauen) {
    final lochZaehlt = wertung.felder.any(
      (f) => f.slots.any((s) => s.tiefe > 0 && s.punkte > 0),
    );
    if (lochZaehlt && neu(Hinweis.loch)) return Hinweis.loch;
    if (neu(Hinweis.wertung)) return Hinweis.wertung;
  }

  switch (spiel.phase) {
    case ZugPhase.bauen:
      if (neu(Hinweis.ersterZug)) return Hinweis.ersterZug;
    case ZugPhase.evilSpielen:
      if (evilMoeglich(state) && neu(Hinweis.evilMoeglich)) {
        return Hinweis.evilMoeglich;
      }
      if (neu(Hinweis.zugBeenden)) return Hinweis.zugBeenden;
    case ZugPhase.reaktion:
      break;
  }
  return null;
}

/// Ob der aktive Spieler jetzt überhaupt eine Evil-Karte legen darf
/// (REGELWERK: nicht in Runde 1, max. 1 Evil je Ziel und Runde).
bool evilMoeglich(GameUiState state) {
  final spiel = state.spiel;
  if (spiel.phase != ZugPhase.evilSpielen || spiel.rundeNummer == 1) {
    return false;
  }
  final aktiver = spiel.aktiverSpieler;
  if (!aktiver.hand.any((k) => k.kategorie == Kategorie.evil)) return false;
  return spiel.spieler.any(
    (s) => s.id != aktiver.id && !spiel.evilEmpfangenDieseRunde.contains(s.id),
  );
}
