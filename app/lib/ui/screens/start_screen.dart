import 'dart:math';

import 'package:btcg_engine/bots/bots.dart';
import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../bloc/game_bloc.dart';
import '../../bloc/spiel_persistenz.dart';
import '../../data/deck_repository.dart';
import '../../data/kartenset_loader.dart';
import '../../data/sammlung_repository.dart';
import '../../l10n/sprache.dart';
import '../hinweise.dart';
import 'deckbau_screen.dart';
import 'onboarding_screen.dart';
import 'pack_screen.dart';
import 'spiel_screen.dart';

/// Fester Startwert der geführten ersten Partie: gleiche Hände für alle,
/// damit die Tipps in einer erprobten Reihenfolge kommen (PLAN M3.1).
const int kSeedErstePartie = 20261130;

/// Schwierigkeit gegen den Computer (PLAN M4.2) — die Bots gibt es in der
/// Engine schon.
enum BotStufe {
  leicht(ZufallsBot()),
  mittel(DefensivBot()),
  schwer(GreedyBot());

  final Bot bot;
  const BotStufe(this.bot);

  String label(AppLocalizations l) => switch (this) {
    BotStufe.leicht => l.stufeLeicht,
    BotStufe.mittel => l.stufeMittel,
    BotStufe.schwer => l.stufeSchwer,
  };
}

const String _schluesselStufe = 'BotStufe';
const String _schluesselDeckWahl = 'DeckWahl';
const String _wahlZufall = 'zufall';
const String _praefixStart = 'start:';
const String _praefixEigen = 'eigen:';

class _Daten {
  final Kartenset kartenset;
  final List<Startdeck> startdecks;
  const _Daten(this.kartenset, this.startdecks);
}

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  late Future<_Daten> _daten;
  String? _kartenSprache;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Kartentexte in der App-Sprache — bei Sprachwechsel neu laden.
    final sprache = context.kartenSprache;
    if (sprache != _kartenSprache) {
      _kartenSprache = sprache;
      final deckName = context.l10n.deckMeineKarten;
      _daten = () async {
        final set = await ladeKartenset(sprache: sprache);
        // Beim ersten Start: zufällige Startsammlung + Deck daraus.
        await SammlungRepository.sicherstellen(set.alleKarten, deckName: deckName);
        return _Daten(set, await ladeStartdecks(set, sprache: sprache));
      }();
    }
  }

  BotStufe get _stufe => BotStufe.values.firstWhere(
    (s) => s.name == HydratedBloc.storage.read(_schluesselStufe),
    orElse: () => BotStufe.mittel,
  );

  /// Gültige eigene Decks, die man mit seiner Sammlung auch besitzt — nur
  /// die kann man zum Spielen wählen.
  List<(DeckEintrag, List<Karte>)> _eigeneDecks(Kartenset set) {
    final sammlung = SammlungRepository.laden() ?? const <String, int>{};
    return [
      for (final d in DeckRepository.alle())
        if (DeckRepository.ladeKarten(d, set.alleKarten) case final karten
            when karten.isNotEmpty &&
                pruefeDeck(karten).isEmpty &&
                fehlendeKarten(karten, sammlung).isEmpty)
          (d, karten),
    ];
  }

  /// Gewähltes Deck; ohne Wahl das aktive eigene Deck, sonst das erste
  /// Startdeck — so kann man sofort loslegen.
  String _deckWahl(_Daten daten) {
    final eigene = _eigeneDecks(daten.kartenset);
    final gespeichert = HydratedBloc.storage.read(_schluesselDeckWahl) as String?;
    final moeglich = {
      _wahlZufall,
      for (final s in daten.startdecks) '$_praefixStart${s.id}',
      for (final (d, _) in eigene) '$_praefixEigen${d.id}',
    };
    if (gespeichert != null && moeglich.contains(gespeichert)) return gespeichert;
    final aktiv = DeckRepository.aktiv();
    if (eigene.any((e) => e.$1.id == aktiv.id)) return '$_praefixEigen${aktiv.id}';
    return daten.startdecks.isEmpty
        ? _wahlZufall
        : '$_praefixStart${daten.startdecks.first.id}';
  }

  SpielerAufbau _aufbauFuer(
    String wahl,
    _Daten daten, {
    required String id,
    required String name,
    required int seed,
  }) {
    final set = daten.kartenset;
    final eStart = set.alleKarten.firstWhere((k) => k.kategorie == Kategorie.start);
    List<Karte>? karten;
    if (wahl.startsWith(_praefixStart)) {
      karten = daten.startdecks
          .where((s) => '$_praefixStart${s.id}' == wahl)
          .firstOrNull
          ?.karten;
    } else if (wahl.startsWith(_praefixEigen)) {
      karten = _eigeneDecks(set)
          .where((e) => '$_praefixEigen${e.$1.id}' == wahl)
          .firstOrNull
          ?.$2;
    }
    if (karten != null) {
      return SpielerAufbau(id: id, name: name, deck: karten, eStart: eStart);
    }
    return baueZufaelligesDeck(id: id, name: name, alleKarten: set.alleKarten, seed: seed);
  }

  void _oeffneSpiel(
    BuildContext context, {
    required Kartenset kartenset,
    required List<SpielerAufbau> aufbauListe,
    required int seed,
    required RegelConfig config,
    required Map<String, Bot> botSpieler,
    required int botSeed,
  }) {
    final zaehlt = SammlungRepository.laufendePartieZaehlt();
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => GameBloc(
                kartenset: kartenset,
                aufbauListe: aufbauListe,
                seed: seed,
                config: config,
                botSpieler: botSpieler,
                botSeed: botSeed,
              ),
              child: SpielScreen(
                onNeuesSpiel: () => Navigator.of(context).pop(),
                belohnung: zaehlt
                    ? (menschGewinnt) => SammlungRepository.partieEndet(menschGewinnt: menschGewinnt)
                    : null,
                onPacksOeffnen: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PackScreen(kartenset: kartenset)),
                ),
              ),
            ),
          ),
        )
        .then((_) => setState(() {})); // Rückkehr: "Fortsetzen"-Sichtbarkeit neu prüfen
  }

  Future<void> _neuesSpielStarten(
    BuildContext context,
    _Daten daten, {
    required Map<String, Bot> botSpieler,
    String? deckWahl,
    int? festerSeed,
  }) async {
    final l10n = context.l10n;
    final wahl = deckWahl ?? _deckWahl(daten);
    await GameBloc.loescheGespeichertesSpiel();
    final seed = festerSeed ?? Random().nextInt(1 << 31);
    final spieler1 = _aufbauFuer(wahl, daten, id: 'p1', name: l10n.spielerName(1), seed: seed);
    // Gegen den Computer mit eigenem Deck zählt die Partie für die Sammlung;
    // der Computer bekommt dann ein Deck mit derselben Seltenheits-Mischung.
    final zaehlt = botSpieler.isNotEmpty && wahl.startsWith(_praefixEigen);
    final gegnerName = botSpieler.containsKey('p2') ? l10n.computerName : l10n.spielerName(2);
    final aufbauListe = [
      spieler1,
      zaehlt
          ? SpielerAufbau(
              id: 'p2',
              name: gegnerName,
              deck: passendesGegnerDeck(spieler1.deck, daten.kartenset.alleKarten, SeedableRng.seeded(seed + 1)),
              eStart: spieler1.eStart,
            )
          : baueZufaelligesDeck(
              id: 'p2',
              name: gegnerName,
              alleKarten: daten.kartenset.alleKarten,
              seed: seed + 1,
            ),
    ];
    await SammlungRepository.partieBeginnt(zaehlt: zaehlt);
    if (!context.mounted) return;
    _oeffneSpiel(
      context,
      kartenset: daten.kartenset,
      aufbauListe: aufbauListe,
      seed: seed,
      config: const RegelConfig(),
      botSpieler: botSpieler,
      botSeed: seed + 2,
    );
  }

  void _spielFortsetzen(BuildContext context, Kartenset kartenset) {
    final json =
        HydratedBloc.storage.read(GameBloc.speicherSchluessel) as Map<dynamic, dynamic>?;
    if (json == null) return;
    final partie = parseGespeichertePartie(
      json.map((k, v) => MapEntry(k as String, v)),
      kartenset,
    );
    if (partie == null) return;
    _oeffneSpiel(
      context,
      kartenset: kartenset,
      aufbauListe: partie.aufbauListe,
      seed: partie.seed,
      config: partie.config,
      botSpieler: partie.botSpieler,
      botSeed: partie.botSeed,
    );
  }

  void _deckBearbeiten(BuildContext context, Kartenset kartenset) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => DeckbauScreen(kartenset: kartenset, sammlung: SammlungRepository.laden()),
          ),
        )
        .then((_) => setState(() {}));
  }

  void _regelnZeigen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OnboardingScreen(
          onFertig: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        // Bewusst als leading statt trailing action: der rechte Rand
        // überlappt sich im Debug-Build mit Flutters Debug-Banner.
        leading: IconButton(
          onPressed: () => _regelnZeigen(context),
          icon: const Icon(Icons.help_outline),
          tooltip: l.startHilfe,
        ),
        actions: const [_SprachMenu()],
      ),
      body: FutureBuilder<_Daten>(
        future: _daten,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l.startLadefehler('${snapshot.error}')));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final daten = snapshot.data!;
          final kartenset = daten.kartenset;
          final fortsetzenMoeglich = GameBloc.gespeichertesSpielVorhanden();
          final wahl = _deckWahl(daten);
          final stufe = _stufe;
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.appTitel,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.startKartenGeladen(kartenset.alleKarten.length, kartenset.set),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 24),
                    if (fortsetzenMoeglich) ...[
                      FilledButton.icon(
                        onPressed: () => _spielFortsetzen(context, kartenset),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(l.startFortsetzen),
                      ),
                      const SizedBox(height: 16),
                    ],
                    _ErstePartieKnopf(
                      hervorgehoben: !fortsetzenMoeglich && geseheneHinweise().isEmpty,
                      onPressed: () async {
                        await hinweiseZuruecksetzen();
                        if (!context.mounted) return;
                        await _neuesSpielStarten(
                          context,
                          daten,
                          botSpieler: const {'p2': ZufallsBot()},
                          deckWahl: daten.startdecks.isEmpty
                              ? _wahlZufall
                              : '$_praefixStart${daten.startdecks.first.id}',
                          festerSeed: kSeedErstePartie,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    _SammlungsZeile(
                      kartenset: kartenset,
                      onPacks: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => PackScreen(kartenset: kartenset)))
                          .then((_) => setState(() {})),
                    ),
                    const SizedBox(height: 12),
                    _DeckAuswahl(
                      wahl: wahl,
                      startdecks: daten.startdecks,
                      eigene: _eigeneDecks(kartenset),
                      onGewaehlt: (w) async {
                        await HydratedBloc.storage.write(_schluesselDeckWahl, w);
                        setState(() {});
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _deckBearbeiten(context, kartenset),
                        icon: const Icon(Icons.style_outlined),
                        label: Text(l.startDeckBearbeiten),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(l.startSchwierigkeit, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 6),
                    SegmentedButton<BotStufe>(
                      key: const ValueKey('bot-stufe'),
                      segments: [
                        for (final s in BotStufe.values)
                          ButtonSegment(value: s, label: Text(s.label(l))),
                      ],
                      selected: {stufe},
                      onSelectionChanged: (auswahl) async {
                        await HydratedBloc.storage.write(_schluesselStufe, auswahl.single.name);
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const ValueKey('gegen-computer'),
                      onPressed: () => _neuesSpielStarten(
                        context,
                        daten,
                        botSpieler: {'p2': stufe.bot},
                      ),
                      icon: const Icon(Icons.smart_toy_outlined),
                      label: Text(l.startGegenComputer),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _neuesSpielStarten(
                        context,
                        daten,
                        botSpieler: const {},
                      ),
                      icon: const Icon(Icons.people_outline),
                      label: Text(l.startHotseat),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Mit welchem Deck Spieler 1 spielt: Startdeck, eigenes gültiges Deck
/// oder Zufall — mit einer Zeile, was das Deck ausmacht.
class _DeckAuswahl extends StatelessWidget {
  final String wahl;
  final List<Startdeck> startdecks;
  final List<(DeckEintrag, List<Karte>)> eigene;
  final ValueChanged<String> onGewaehlt;

  const _DeckAuswahl({
    required this.wahl,
    required this.startdecks,
    required this.eigene,
    required this.onGewaehlt,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final eintraege = <DropdownMenuEntry<String>>[
      for (final s in startdecks)
        DropdownMenuEntry(
          value: '$_praefixStart${s.id}',
          label: s.name,
          leadingIcon: const Icon(Icons.auto_awesome_motion_outlined),
        ),
      for (final (d, _) in eigene)
        DropdownMenuEntry(
          value: '$_praefixEigen${d.id}',
          label: d.name,
          leadingIcon: const Icon(Icons.person_outline),
        ),
      DropdownMenuEntry(
        value: _wahlZufall,
        label: l.deckZufaellig,
        leadingIcon: const Icon(Icons.shuffle),
      ),
    ];
    final beschreibung = wahl.startsWith(_praefixStart)
        ? startdecks.where((s) => '$_praefixStart${s.id}' == wahl).firstOrNull?.beschreibung
        : wahl.startsWith(_praefixEigen)
        ? l.deckEigenText(
            eigene.where((e) => '$_praefixEigen${e.$1.id}' == wahl).firstOrNull?.$2.length ?? 0,
          )
        : l.deckZufaelligText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, grenzen) => DropdownMenu<String>(
            key: const ValueKey('deck-wahl'),
            width: grenzen.maxWidth,
            label: Text(l.startDeckWahl),
            initialSelection: wahl,
            dropdownMenuEntries: eintraege,
            onSelected: (w) {
              if (w != null) onGewaehlt(w);
            },
          ),
        ),
        if (beschreibung != null) ...[
          const SizedBox(height: 4),
          Text(beschreibung, style: Theme.of(context).textTheme.bodySmall),
        ],
        Text(
          wahl.startsWith(_praefixEigen) ? l.deckSammlungSpiel : l.deckFreiesSpiel,
          key: const ValueKey('deck-zaehlt'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: wahl.startsWith(_praefixEigen) ? Colors.green.shade700 : null,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

class _ErstePartieKnopf extends StatelessWidget {
  final bool hervorgehoben;
  final VoidCallback onPressed;

  const _ErstePartieKnopf({required this.hervorgehoben, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final knopf = hervorgehoben
        ? FilledButton.icon(
            key: const ValueKey('erste-partie'),
            onPressed: onPressed,
            icon: const Icon(Icons.school),
            label: Text(l.startErstePartie),
          )
        : OutlinedButton.icon(
            key: const ValueKey('erste-partie'),
            onPressed: onPressed,
            icon: const Icon(Icons.school),
            label: Text(l.startErstePartie),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        knopf,
        const SizedBox(height: 4),
        Text(
          l.startErstePartieText,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Sprachwahl: Gerätesprache oder fest Deutsch/Englisch.
class _SprachMenu extends StatelessWidget {
  const _SprachMenu();

  static const _namen = {'de': 'Deutsch', 'en': 'English'};

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    key: const ValueKey('sprach-menu'),
    icon: const Icon(Icons.translate),
    tooltip: context.l10n.sprache,
    onSelected: (code) => setzeSprache(code.isEmpty ? null : Locale(code)),
    itemBuilder: (context) => [
      CheckedPopupMenuItem(
        value: '',
        checked: gewaehlteSprache.value == null,
        child: Text(context.l10n.spracheSystem),
      ),
      for (final e in _namen.entries)
        CheckedPopupMenuItem(
          value: e.key,
          checked: gewaehlteSprache.value?.languageCode == e.key,
          child: Text(e.value),
        ),
    ],
  );
}

/// Kurzüberblick über die eigene Sammlung, mit Knopf für ungeöffnete Packs.
class _SammlungsZeile extends StatelessWidget {
  final Kartenset kartenset;
  final VoidCallback onPacks;

  const _SammlungsZeile({required this.kartenset, required this.onPacks});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final sammlung = SammlungRepository.laden() ?? const <String, int>{};
    final anzahl = sammlung.values.fold(0, (a, b) => a + b);
    final arten = sammlung.values.where((n) => n > 0).length;
    final packs = SammlungRepository.packs().length;
    final bisSelten = 10 - SammlungRepository.siege() % 10;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.collections_bookmark_outlined, size: 18),
            const SizedBox(width: 6),
            Expanded(child: Text(l.sammlungZeile(anzahl, arten), key: const ValueKey('sammlung-zeile'))),
          ],
        ),
        Text(l.siegNaechstesSelten(bisSelten), style: Theme.of(context).textTheme.bodySmall),
        if (packs > 0) ...[
          const SizedBox(height: 6),
          FilledButton.tonalIcon(
            key: const ValueKey('packs-oeffnen'),
            onPressed: onPacks,
            icon: const Icon(Icons.card_giftcard),
            label: Text(l.packsOeffnen(packs)),
          ),
        ],
      ],
    );
  }
}
