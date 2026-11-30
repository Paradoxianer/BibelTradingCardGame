/// World English Bible (WEB, „2020 stable text edition", gemeinfrei) von
/// eBible.org: eine Zeile je Vers, `JHN 3:16 For God so loved …`.
library;

import 'bibeltext.dart';

const String webUrl = 'https://ebible.org/Scriptures/engwebp_vpl.zip';
const String webDatei = 'engwebp_vpl.txt';

/// Buchkürzel der Quelle, gleiche Reihenfolge wie [englischeBuecher].
const List<String> _webKuerzel = [
  'GEN',
  'EXO',
  'LEV',
  'NUM',
  'DEU',
  'JOS',
  'JDG',
  'RUT',
  '1SA',
  '2SA',
  '1KI',
  '2KI',
  '1CH',
  '2CH',
  'EZR',
  'NEH',
  'EST',
  'JOB',
  'PSA',
  'PRO',
  'ECC',
  'SOL',
  'ISA',
  'JER',
  'LAM',
  'EZE',
  'DAN',
  'HOS',
  'JOE',
  'AMO',
  'OBA',
  'JON',
  'MIC',
  'NAH',
  'HAB',
  'ZEP',
  'HAG',
  'ZEC',
  'MAL',
  'MAT',
  'MAR',
  'LUK',
  'JOH',
  'ACT',
  'ROM',
  '1CO',
  '2CO',
  'GAL',
  'EPH',
  'PHI',
  'COL',
  '1TH',
  '2TH',
  '1TI',
  '2TI',
  'TIT',
  'PHM',
  'HEB',
  'JAM',
  '1PE',
  '2PE',
  '1JO',
  '2JO',
  '3JO',
  'JUD',
  'REV',
];

/// Buchnummer → Kapitel → Vers → Text.
Map<int, Map<int, Map<int, String>>> parseWeb(String inhalt) {
  final bibel = <int, Map<int, Map<int, String>>>{};
  final zeile = RegExp(r'^(\w{3}) (\d+):(\d+) (.*)$');
  for (final roh in inhalt.split('\n')) {
    final m = zeile.firstMatch(roh.trim());
    if (m == null) continue;
    final buch = _webKuerzel.indexOf(m[1]!);
    if (buch < 0) continue;
    bibel
            .putIfAbsent(buch, () => {})
            .putIfAbsent(int.parse(m[2]!), () => {})[int.parse(m[3]!)] =
        m[4]!.trim();
  }
  return bibel;
}

/// Englischer Text der [stelle] (englische Zählung).
String englischerText(
  Bibelstelle stelle,
  Map<int, Map<int, Map<int, String>>> bibel,
) => textFuer(stelle, bibel[buchNummer(stelle.buch)] ?? const {});
