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
import '../../l10n/sprache.dart';
import '../hinweise.dart';
import 'deckbau_screen.dart';
import 'onboarding_screen.dart';
import 'spiel_screen.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  late Future<Kartenset> _kartenset;
  String? _kartenSprache;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Kartentexte in der App-Sprache — bei Sprachwechsel neu laden.
    final sprache = context.kartenSprache;
    if (sprache != _kartenSprache) {
      _kartenSprache = sprache;
      _kartenset = ladeKartenset(sprache: sprache);
    }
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
              child: SpielScreen(onNeuesSpiel: () => Navigator.of(context).pop()),
            ),
          ),
        )
        .then((_) => setState(() {})); // Rückkehr: "Fortsetzen"-Sichtbarkeit neu prüfen
  }

  Future<void> _neuesSpielStarten(
    BuildContext context,
    Kartenset kartenset, {
    required Map<String, Bot> botSpieler,
    int? festerSeed,
  }) async {
    final l10n = context.l10n;
    await GameBloc.loescheGespeichertesSpiel();
    final random = Random();
    final seed = festerSeed ?? random.nextInt(1 << 31);
    final aufbauListe = [
      _spieler1Aufbau(kartenset, seed, l10n.spielerName(1)),
      baueZufaelligesDeck(
        id: 'p2',
        name: botSpieler.containsKey('p2')
            ? l10n.computerName
            : l10n.spielerName(2),
        alleKarten: kartenset.alleKarten,
        seed: seed + 1,
      ),
    ];
    if (!context.mounted) return;
    _oeffneSpiel(
      context,
      kartenset: kartenset,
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

  /// Nutzt das gespeicherte eigene Deck (Issue #17), wenn eines vorhanden und
  /// gültig ist — sonst wie bisher ein zufälliges Deck als Fallback.
  SpielerAufbau _spieler1Aufbau(Kartenset kartenset, int seed, String name) {
    final eigenesDeck = DeckRepository.ladeKarten(DeckRepository.aktiv(), kartenset.alleKarten);
    if (eigenesDeck.isNotEmpty && pruefeDeck(eigenesDeck).isEmpty) {
      final eStart = kartenset.alleKarten.firstWhere((k) => k.kategorie == Kategorie.start);
      return SpielerAufbau(id: 'p1', name: name, deck: eigenesDeck, eStart: eStart);
    }
    return baueZufaelligesDeck(
      id: 'p1',
      name: name,
      alleKarten: kartenset.alleKarten,
      seed: seed,
    );
  }

  void _deckBearbeiten(BuildContext context, Kartenset kartenset) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => DeckbauScreen(kartenset: kartenset)))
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
    return Scaffold(
      appBar: AppBar(
        // Bewusst als leading statt trailing action: der rechte Rand
        // überlappt sich im Debug-Build mit Flutters Debug-Banner.
        leading: IconButton(
          onPressed: () => _regelnZeigen(context),
          icon: const Icon(Icons.help_outline),
          tooltip: context.l10n.startHilfe,
        ),
        actions: const [_SprachMenu()],
      ),
      body: Center(
        child: FutureBuilder<Kartenset>(
          future: _kartenset,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(context.l10n.startLadefehler('${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }
            final kartenset = snapshot.data!;
            final fortsetzenMoeglich = GameBloc.gespeichertesSpielVorhanden();
            final aktivesDeck = DeckRepository.aktiv();
            final eigenesDeck = DeckRepository.ladeKarten(aktivesDeck, kartenset.alleKarten);
            final eigenesDeckAktiv = eigenesDeck.isNotEmpty && pruefeDeck(eigenesDeck).isEmpty;
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.l10n.appTitel,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(context.l10n.startKartenGeladen(kartenset.alleKarten.length, kartenset.set)),
                const SizedBox(height: 32),
                if (fortsetzenMoeglich) ...[
                  FilledButton.icon(
                    onPressed: () => _spielFortsetzen(context, kartenset),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(context.l10n.startFortsetzen),
                  ),
                  const SizedBox(height: 12),
                ],
                _ErstePartieKnopf(
                  hervorgehoben: !fortsetzenMoeglich && geseheneHinweise().isEmpty,
                  onPressed: () async {
                    await hinweiseZuruecksetzen();
                    if (!context.mounted) return;
                    await _neuesSpielStarten(
                      context,
                      kartenset,
                      botSpieler: const {'p2': ZufallsBot()},
                      festerSeed: kSeedErstePartie,
                    );
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _neuesSpielStarten(
                    context,
                    kartenset,
                    botSpieler: const {},
                  ),
                  child: Text(context.l10n.startHotseat),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _neuesSpielStarten(
                    context,
                    kartenset,
                    botSpieler: const {'p2': GreedyBot()},
                  ),
                  child: Text(context.l10n.startGegenComputer),
                ),
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: () => _deckBearbeiten(context, kartenset),
                  icon: const Icon(Icons.style_outlined),
                  label: Text(context.l10n.startDeckBearbeiten),
                ),
                Text(
                  eigenesDeckAktiv
                      ? context.l10n.startDeckAktiv(aktivesDeck.name, eigenesDeck.length)
                      : context.l10n.startKeinDeck,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        ),
      ),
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

/// Fester Startwert der geführten ersten Partie: gleiche Hände für alle,
/// damit die Tipps in einer erprobten Reihenfolge kommen (PLAN M3.1).
const int kSeedErstePartie = 20261130;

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
      children: [
        knopf,
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            l.startErstePartieText,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
