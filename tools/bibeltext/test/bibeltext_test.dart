import 'package:bibeltext/bibeltext.dart';
import 'package:bibeltext/englisch.dart';
import 'package:test/test.dart';

const _auszug = '''
DIE PSALMEN

Erstes Buch (Psalm 1-41)

Die zwei Lebenswege

Kapitel 1
1 Wohl dem, der nicht wandelt
<blockquote>
<blockquote>
im Rat {= nach den Lehren} der Gottlosen
und nicht tritt auf den Weg der Sünder,
</blockquote>
</blockquote>
2 vielmehr Gefallen hat am Gesetz des HERRN!<span data-param="f1" class="fussnote">A</span>

b) Zwischenüberschrift mit 3 Wörtern

3 Der gleicht einem Baum {oder: Gewächs} , gepflanzt an Wasserbächen.
Kapitel 2
1 Warum toben die Heiden?
2 Darum sollt ihr so beten:

›Unser Vater, der du bist im Himmel!
3 Dein Reich komme!
''';

void main() {
  group('parseStelle', () {
    test('einfache Stelle', () {
      final s = parseStelle('Johannes 3,16');
      expect(
        [s.buch, s.kapitel, s.vonVers, s.bisVers],
        ['Johannes', 3, 16, 16],
      );
    });
    test('Bereich mit Halbgeviertstrich und Leerzeichen', () {
      final s = parseStelle('Psalm 150, 1-6');
      expect([s.kapitel, s.vonVers, s.bisVers], [150, 1, 6]);
      expect(parseStelle('Klagelieder 3,22–23').bisVers, 23);
    });
    test('nummeriertes Buch ohne Punkt, Teilvers', () {
      final s = parseStelle('1Petrus 5,8b ');
      expect(s.buch, '1. Petrus');
      expect(s.teilvers, isTrue);
    });
    test('Buch mit einem Kapitel', () {
      final s = parseStelle('Judas 20');
      expect([s.kapitel, s.vonVers], [1, 20]);
    });
    test('Vers fehlt bei Buch mit mehreren Kapiteln', () {
      expect(() => parseStelle('Johannes 3'), throwsFormatException);
    });
  });

  group('buchDatei', () {
    test('Kartennamen werden auf Quelldateien abgebildet', () {
      expect(buchDatei('1. Mose'), 'Altes Testament/01 - Genesis.txt');
      expect(buchDatei('Psalm'), 'Altes Testament/19 - Psalmen.txt');
      expect(buchDatei('Offenbarung'), 'Neues Testament/27 - Offenbarung.txt');
      expect(buchDatei('1. Johannes'), 'Neues Testament/23 - 1. Johannes.txt');
    });
    test('unbekanntes Buch', () {
      expect(() => buchDatei('Hesekias'), throwsFormatException);
    });
  });

  group('Englisch', () {
    test('Stelle mit englischem Buchnamen', () {
      expect(englischeStelle('1. Mose 1,27'), 'Genesis 1:27');
      expect(englischeStelle('Klagelieder 3,22–23'), 'Lamentations 3:22–23');
      expect(englischeStelle('Judas 20'), 'Jude 20');
      expect(englischeStelle('1Petrus 5,8b'), '1 Peter 5:8b');
    });
    test('englische Stelle wird gelesen', () {
      final s = parseStelle('1 John 4:16');
      expect([buchNummer(s.buch), s.kapitel, s.vonVers], [61, 4, 16]);
    });
    test('WEB-Zeilen', () {
      final bibel = parseWeb('JHN 3:16 For God so loved the world.\n');
      expect(bibel, isEmpty, reason: 'Kürzel der Quelle ist JOH');
      final b2 = parseWeb('JOH 3:16 For God so loved the world.\n');
      expect(
        englischerText(parseStelle('John 3:16'), b2),
        'For God so loved the world.',
      );
    });
  });

  group('parseBuch', () {
    final buch = parseBuch(_auszug);
    test('Poesie gehört zum Vers, Fußnoten entfallen', () {
      expect(
        buch[1]![1],
        'Wohl dem, der nicht wandelt im Rat der Gottlosen '
        'und nicht tritt auf den Weg der Sünder,',
      );
    });
    test('Zwischenüberschriften gehören nicht zum Vers', () {
      expect(buch[1]![2], 'vielmehr Gefallen hat am Gesetz des HERRN!');
      expect(buch[1]![3], 'Der gleicht einem Baum, gepflanzt an Wasserbächen.');
    });
    test('abgesetztes Zitat nach Leerzeile gehört zum Vers', () {
      expect(
        buch[2]![2],
        'Darum sollt ihr so beten: ›Unser Vater, der du bist im Himmel!',
      );
    });
    test('Kapitel werden getrennt', () {
      expect(buch[2]![1], 'Warum toben die Heiden?');
    });
    test('mehrere Verse', () {
      expect(
        textFuer(const Bibelstelle('Psalm', 1, 2, 3), buch),
        'vielmehr Gefallen hat am Gesetz des HERRN! '
        'Der gleicht einem Baum, gepflanzt an Wasserbächen.',
      );
    });
  });
}
