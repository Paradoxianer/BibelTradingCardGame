/// Warum ein Command abgelehnt wurde — damit die App die Meldung in der
/// Sprache des Spielers zeigen kann. Nur Gründe, die ein Mensch über die
/// Oberfläche auslösen kann, haben einen eigenen Wert.
enum RegelVerstossGrund {
  sonstiges,
  falschePhase,
  evilErsteRunde,
  evilAufSichSelbst,
  evilBereitsErhalten,
  gebietserweiterungBegrenzt,
  nurSofortKarten,
}

/// Wird geworfen, wenn ein Command gegen REGELWERK.md verstößt.
class RegelVerstoss implements Exception {
  /// Deutscher Text für Logs und Tests.
  final String nachricht;
  final RegelVerstossGrund grund;

  const RegelVerstoss(
    this.nachricht, {
    this.grund = RegelVerstossGrund.sonstiges,
  });

  @override
  String toString() => 'RegelVerstoss: $nachricht';
}
