import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String sprache) =>
    jsonDecode(File('lib/l10n/app_$sprache.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _texte(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  test('jede Sprache hat alle Texte der deutschen Vorlage', () {
    final de = _texte(_arb('de'));
    for (final datei in Directory('lib/l10n').listSync()) {
      final name = datei.uri.pathSegments.last;
      final m = RegExp(r'^app_(\w+)\.arb$').firstMatch(name);
      if (m == null || m[1] == 'de') continue;
      final andere = _arb(m[1]!);
      expect(_texte(andere), de, reason: name);
      for (final k in de) {
        expect((andere[k] as String).trim(), isNotEmpty, reason: '$name: $k');
      }
    }
  });
}
