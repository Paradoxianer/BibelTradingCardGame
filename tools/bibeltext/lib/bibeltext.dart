/// Bibeltexte der Menge-Bibel (1939, gemeinfrei) für Kartensets.
///
/// Quelle: https://github.com/renehamburger/Menge-Bibel (CC0), dieselbe
/// Textquelle, aus der CrossWire das SWORD-Modul `GerMenge` baut. Die Datei
/// je Buch hat das Format
///
/// ```
/// Kapitel 3
/// 16 Denn so (sehr) hat Gott die Welt geliebt, … {Fußnote}
/// ```
///
/// mit Zwischenüberschriften (durch Leerzeilen abgesetzt) und
/// `<blockquote>`-Zeilen für Poesie, die zum laufenden Vers gehören.
library;

/// Fester Stand der Quelle — damit ein erneuter Lauf dieselben Texte liefert.
const String quelleCommit = '28648a1bd8779238539509f62ece8b672b6d429f';

const String quelleBasis =
    'https://raw.githubusercontent.com/renehamburger/Menge-Bibel/'
    '$quelleCommit/Bibel.txt';

const List<String> _altesTestament = [
  'Genesis',
  'Exodus',
  'Levitikus',
  'Numeri',
  'Deuteronomium',
  'Josua',
  'Richter',
  'Rut',
  '1. Samuel',
  '2. Samuel',
  '1. Könige',
  '2. Könige',
  '1. Chronik',
  '2. Chronik',
  'Esra',
  'Nehemia',
  'Ester',
  'Hiob',
  'Psalmen',
  'Sprüche',
  'Prediger',
  'Hoheslied',
  'Jesaja',
  'Jeremia',
  'Klagelieder',
  'Hesekiel',
  'Daniel',
  'Hosea',
  'Joel',
  'Amos',
  'Obadja',
  'Jona',
  'Micha',
  'Nahum',
  'Habakuk',
  'Zefanja',
  'Haggai',
  'Sacharja',
  'Maleachi',
];

const List<String> _neuesTestament = [
  'Matthäus',
  'Markus',
  'Lukas',
  'Johannes',
  'Apostelgeschichte',
  'Römer',
  '1. Korinther',
  '2. Korinther',
  'Galater',
  'Epheser',
  'Philipper',
  'Kolosser',
  '1. Thessalonicher',
  '2. Thessalonicher',
  '1. Timotheus',
  '2. Timotheus',
  'Titus',
  'Philemon',
  'Hebräer',
  'Jakobus',
  '1. Petrus',
  '2. Petrus',
  '1. Johannes',
  '2. Johannes',
  '3. Johannes',
  'Judas',
  'Offenbarung',
];

/// Buchnamen, wie sie auf Karten stehen, → Dateiname der Quelle.
const Map<String, String> _alias = {
  '1. Mose': 'Genesis',
  '2. Mose': 'Exodus',
  '3. Mose': 'Levitikus',
  '4. Mose': 'Numeri',
  '5. Mose': 'Deuteronomium',
  'Ruth': 'Rut',
  'Esther': 'Ester',
  'Psalm': 'Psalmen',
  'Pred': 'Prediger',
  'Hebr.': 'Hebräer',
  'Hebr': 'Hebräer',
  'Jak': 'Jakobus',
  'Offbenbarung': 'Offenbarung',
};

const List<String> _buecher = [..._altesTestament, ..._neuesTestament];

/// Englische Buchnamen (World English Bible), gleiche Reihenfolge wie
/// [_buecher].
const List<String> englischeBuecher = [
  'Genesis', 'Exodus', 'Leviticus', 'Numbers', 'Deuteronomy', 'Joshua',
  'Judges', 'Ruth', '1 Samuel', '2 Samuel', '1 Kings', '2 Kings',
  '1 Chronicles', '2 Chronicles', 'Ezra', 'Nehemiah', 'Esther', 'Job',
  'Psalm', 'Proverbs', 'Ecclesiastes', 'Song of Songs', 'Isaiah', 'Jeremiah',
  'Lamentations', 'Ezekiel', 'Daniel', 'Hosea', 'Joel', 'Amos', 'Obadiah',
  'Jonah', 'Micah', 'Nahum', 'Habakkuk', 'Zephaniah', 'Haggai', 'Zechariah',
  'Malachi',
  'Matthew', 'Mark', 'Luke', 'John', 'Acts', 'Romans', '1 Corinthians',
  '2 Corinthians', 'Galatians', 'Ephesians', 'Philippians', 'Colossians',
  '1 Thessalonians', '2 Thessalonians', '1 Timothy', '2 Timothy', 'Titus',
  'Philemon', 'Hebrews', 'James', '1 Peter', '2 Peter', '1 John', '2 John',
  '3 John', 'Jude', 'Revelation',
];

String _schluessel(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[.\s]'), '');

final Map<String, int> _buchIndex = {
  for (var i = 0; i < _buecher.length; i++) _schluessel(_buecher[i]): i,
  for (var i = 0; i < englischeBuecher.length; i++)
    _schluessel(englischeBuecher[i]): i,
  for (final e in _alias.entries)
    _schluessel(e.key): _buecher.indexOf(e.value),
  _schluessel('Psalms'): 18,
};

/// 0-basierte Nummer des Buches (1. Mose = 0 … Offenbarung = 65), für
/// deutsche wie englische Namen.
int buchNummer(String buch) =>
    _buchIndex[_schluessel(buch)] ??
    (throw FormatException('Unbekanntes Buch: "$buch"'));

/// Relativer Pfad der Buchdatei in der Quelle, z. B.
/// `Neues Testament/04 - Johannes.txt`.
String buchDatei(String buch) {
  final i = buchNummer(buch);
  final name = _buecher[i];
  return i < _altesTestament.length
      ? 'Altes Testament/${_nr(i)} - $name.txt'
      : 'Neues Testament/${_nr(i - _altesTestament.length)} - $name.txt';
}

/// Die deutsche Angabe mit englischem Buchnamen und `:` — gleiche
/// Nummerierung. Wo die englische Zählung abweicht (z. B. Psalm-
/// Überschriften), wird die Stelle auf der Karte von Hand gesetzt.
String englischeStelle(String deutsch) {
  final s = parseStelle(deutsch);
  final rest = RegExp(r'\s+(\d+.*)$').firstMatch(deutsch.trim())![1]!;
  final nummern = s.kapitel == 1 && !rest.contains(RegExp('[,:]'))
      ? rest
      : rest.replaceFirst(RegExp(r'\s*,\s*'), ':');
  return '${englischeBuecher[buchNummer(s.buch)]} $nummern';
}

String _nr(int i) => (i + 1).toString().padLeft(2, '0');

/// "1Petrus" → "1. Petrus", Leerzeichen vereinheitlichen.
String _normBuch(String buch) => buch
    .trim()
    .replaceAllMapped(RegExp(r'^(\d)\.?\s*'), (m) => '${m[1]}. ')
    .replaceAll(RegExp(r'\s+'), ' ');

/// Bücher mit nur einem Kapitel: "Judas 20" meint Kapitel 1, Vers 20.
const Set<String> _einKapitel = {
  'Obadja',
  'Philemon',
  '2. Johannes',
  '3. Johannes',
  'Judas',
};

class Bibelstelle {
  final String buch;
  final int kapitel;
  final int vonVers;
  final int bisVers;

  /// Die Stelle meint nur einen Versteil (`12b`) — der Text kommt trotzdem
  /// ganz und muss von Hand gekürzt werden.
  final bool teilvers;

  const Bibelstelle(
    this.buch,
    this.kapitel,
    this.vonVers,
    this.bisVers, {
    this.teilvers = false,
  });

  @override
  String toString() =>
      '$buch $kapitel,$vonVers'
      '${bisVers == vonVers ? '' : '–$bisVers'}';
}

/// Liest Angaben wie `Johannes 3,16`, `Klagelieder 3,22–23`,
/// `Psalm 150, 1-6`, `Römer 5, 12b`, `Judas 20`, `1Petrus 5,8b`.
Bibelstelle parseStelle(String text) {
  final m = RegExp(
    r'^\s*(.+?)\s+(\d+)(?:\s*[,:]\s*(\d+)([ab]?)(?:\s*[-–]\s*(\d+)([ab]?))?)?\s*$',
  ).firstMatch(text);
  if (m == null) throw FormatException('Unlesbare Bibelstelle: "$text"');
  final buch = _normBuch(m[1]!);
  final name = _buecher[buchNummer(buch)];
  final teil = (m[4] ?? '').isNotEmpty || (m[6] ?? '').isNotEmpty;
  if (m[3] == null) {
    if (!_einKapitel.contains(name)) {
      throw FormatException('Vers fehlt: "$text"');
    }
    final v = int.parse(m[2]!);
    return Bibelstelle(buch, 1, v, v);
  }
  final von = int.parse(m[3]!);
  return Bibelstelle(
    buch,
    int.parse(m[2]!),
    von,
    m[5] == null ? von : int.parse(m[5]!),
    teilvers: teil,
  );
}

/// Kapitel → Vers → Text eines ganzen Buches. Fußnoten `{…}` und
/// HTML-Auszeichnung sind entfernt; Menges Klammerzusätze `(…)` bleiben, sie
/// gehören zum Übersetzungstext.
Map<int, Map<int, String>> parseBuch(String inhalt) {
  final buch = <int, Map<int, String>>{};
  Map<int, String>? kapitel;
  int? vers;
  var inZitat = 0;
  var nachLeerzeile = false;

  final zeilen = inhalt.split('\n');
  for (var z = 0; z < zeilen.length; z++) {
    final zeile = zeilen[z].trim();
    if (zeile == '<blockquote>') {
      inZitat++;
      continue;
    }
    if (zeile == '</blockquote>') {
      inZitat--;
      continue;
    }
    if (zeile.isEmpty) {
      nachLeerzeile = true;
      continue;
    }
    final kap = RegExp(r'^Kapitel (\d+)$').firstMatch(zeile);
    if (kap != null) {
      kapitel = buch[int.parse(kap[1]!)] = {};
      vers = null;
      nachLeerzeile = false;
      continue;
    }
    if (kapitel == null) continue;

    final neu = RegExp(r'^(\d+) (.*)$').firstMatch(zeile);
    final nr = neu == null ? null : int.parse(neu[1]!);
    if (nr != null && nr > (vers ?? 0) && nr <= (vers ?? 0) + 3) {
      vers = nr;
      kapitel[nr] = neu![2]!;
    } else if (vers != null &&
        (inZitat > 0 ||
            !nachLeerzeile ||
            !_istUeberschrift(
              zeile,
              z + 1 < zeilen.length ? zeilen[z + 1] : '',
            ))) {
      kapitel[vers] = '${kapitel[vers]} $zeile';
    }
    // sonst: Zwischenüberschrift
    nachLeerzeile = false;
  }

  for (final k in buch.values) {
    k.updateAll((_, t) => _saeubern(t));
  }
  return buch;
}

/// Zwischenüberschriften stehen allein zwischen Leerzeilen und beginnen mit
/// Großbuchstabe oder Gliederungszeichen — eine Leerzeile vor einem
/// abgesetzten Zitat (»Unser Vater …«) macht noch keine Überschrift.
bool _istUeberschrift(String zeile, String naechste) =>
    naechste.trim().isEmpty &&
    (RegExp(r'^[a-z]{1,3}\) ').hasMatch(zeile) ||
        !RegExp(r'^[»›«‹(„a-zäöüß]').hasMatch(zeile));

String _saeubern(String t) =>
    t
        .replaceAll(RegExp(r'\s*\{[^}]*\}'), '')
        .replaceAll(RegExp(r'<span[^>]*class="fussnote"[^>]*>[^<]*</span>'), '')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAllMapped(RegExp(r'\s+([,.;:!?«])'), (m) => m[1]!)
        .trim();

/// Text der [stelle] aus einem mit [parseBuch] gelesenen Buch; mehrere Verse
/// mit Leerzeichen verbunden.
String textFuer(Bibelstelle stelle, Map<int, Map<int, String>> buch) {
  final kapitel = buch[stelle.kapitel];
  if (kapitel == null) {
    throw StateError('$stelle: Kapitel ${stelle.kapitel} nicht gefunden');
  }
  return [
    for (var v = stelle.vonVers; v <= stelle.bisVers; v++)
      kapitel[v] ?? (throw StateError('$stelle: Vers $v nicht gefunden')),
  ].join(' ');
}
