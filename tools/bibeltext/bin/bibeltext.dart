import 'dart:convert';
import 'dart:io';

import 'package:bibeltext/bibeltext.dart';

const _hilfe = '''
Bibeltexte der Menge-Bibel (1939, gemeinfrei).

  dart run bin/bibeltext.dart "Johannes 3,16" ["Psalm 23,1-4" …]
      Text der Stellen ausgeben.

  dart run bin/bibeltext.dart --fuellen ../../data/sets/base.json [--alle]
      bible_text aller Karten mit leerem Text aus bible_vers füllen
      (--alle: auch vorhandene Texte ersetzen). Teilverse (12b) werden
      nur gemeldet, nicht überschrieben — die gehören von Hand gekürzt.

Die Buchdateien werden einmal nach .cache/ geladen.
''';

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.contains('-h') || args.contains('--hilfe')) {
    stdout.write(_hilfe);
    return;
  }
  final i = args.indexOf('--fuellen');
  if (i >= 0) {
    await _fuellen(args[i + 1], alle: args.contains('--alle'));
    return;
  }
  for (final a in args) {
    final stelle = parseStelle(a);
    stdout.writeln('$stelle: ${textFuer(stelle, await _buch(stelle.buch))}');
  }
}

Future<void> _fuellen(String pfad, {required bool alle}) async {
  final datei = File(pfad);
  final json = jsonDecode(await datei.readAsString()) as Map<String, dynamic>;
  var gefuellt = 0;
  for (final tab in (json['tabs'] as Map<String, dynamic>).values) {
    for (final karte in (tab as List).cast<Map<String, dynamic>>()) {
      final alt = (karte['bible_text'] as String?) ?? '';
      if (alt.trim().isNotEmpty && !alle) continue;
      final stelle = parseStelle(karte['bible_vers'] as String);
      if (stelle.teilvers && alt.trim().isNotEmpty) {
        stderr.writeln('${karte['card_id']}: Teilvers $stelle — von Hand');
        continue;
      }
      karte['bible_text'] = textFuer(stelle, await _buch(stelle.buch));
      gefuellt++;
    }
  }
  await datei.writeAsString(
    '${const JsonEncoder.withIndent('  ').convert(json)}\n',
  );
  stdout.writeln('$gefuellt Texte eingetragen in $pfad');
}

final _gelesen = <String, Map<int, Map<int, String>>>{};

Future<Map<int, Map<int, String>>> _buch(String buch) async {
  final rel = buchDatei(buch);
  if (_gelesen[rel] case final b?) return b;
  final cache = File('${_toolVerzeichnis()}/.cache/$quelleCommit/$rel');
  if (!cache.existsSync()) {
    final url = Uri.parse('$quelleBasis/${Uri.encodeFull(rel)}');
    final client = HttpClient();
    try {
      final antwort = await (await client.getUrl(url)).close();
      if (antwort.statusCode != 200) {
        throw HttpException('HTTP ${antwort.statusCode}', uri: url);
      }
      await cache.parent.create(recursive: true);
      await cache.writeAsString(await antwort.transform(utf8.decoder).join());
    } finally {
      client.close();
    }
  }
  return _gelesen[rel] = parseBuch(await cache.readAsString());
}

String _toolVerzeichnis() => File.fromUri(Platform.script).parent.parent.path;
