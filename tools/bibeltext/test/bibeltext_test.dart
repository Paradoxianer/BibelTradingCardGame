import 'package:bibeltext/bibeltext.dart';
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
