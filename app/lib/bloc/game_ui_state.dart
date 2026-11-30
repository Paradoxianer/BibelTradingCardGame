import 'package:btcg_engine/engine.dart';

/// UI-Zustand, den [GameBloc] hält: der reine Engine-[GameState] plus
/// ephemere UI-Auswahl (ARCHITEKTUR §3 — "Keine Spiellogik im Bloc").
class GameUiState {
  final GameState spiel;
  final Kartenset kartenset;
  final Karte? ausgewaehlteHandkarte;
  final bool zeigtUebergabe;
  final Wertung? letzteWertung;

  /// Letzte Wertung je Spieler-ID — gegen den Computer sieht man so die
  /// eigene Wertung, auch wenn danach der Bot schon gewertet wurde.
  final Map<String, Wertung> letzteWertungen;

  /// Der Mensch hat in diesem Zug gebaut und noch nichts weiter getan — die
  /// Karte darf zurück auf die Hand.
  final bool kannRueckgaengig;
  final List<GameEvent> letzteEvents;
  /// Warum der letzte Zug abgelehnt wurde; die UI übersetzt den Grund.
  final RegelVerstossGrund? fehler;

  const GameUiState({
    required this.spiel,
    required this.kartenset,
    this.ausgewaehlteHandkarte,
    this.zeigtUebergabe = false,
    this.letzteWertung,
    this.letzteWertungen = const {},
    this.kannRueckgaengig = false,
    this.letzteEvents = const [],
    this.fehler,
  });

  GameUiState copyWith({
    GameState? spiel,
    Object? ausgewaehlteHandkarte = _unset,
    bool? zeigtUebergabe,
    Wertung? letzteWertung,
    Map<String, Wertung>? letzteWertungen,
    bool? kannRueckgaengig,
    List<GameEvent>? letzteEvents,
    Object? fehler = _unset,
  }) => GameUiState(
    spiel: spiel ?? this.spiel,
    kartenset: kartenset,
    ausgewaehlteHandkarte: ausgewaehlteHandkarte == _unset
        ? this.ausgewaehlteHandkarte
        : ausgewaehlteHandkarte as Karte?,
    zeigtUebergabe: zeigtUebergabe ?? this.zeigtUebergabe,
    letzteWertung: letzteWertung ?? this.letzteWertung,
    letzteWertungen: letzteWertungen ?? this.letzteWertungen,
    kannRueckgaengig: kannRueckgaengig ?? this.kannRueckgaengig,
    letzteEvents: letzteEvents ?? this.letzteEvents,
    fehler: fehler == _unset ? this.fehler : fehler as RegelVerstossGrund?,
  );
}

const Object _unset = Object();
