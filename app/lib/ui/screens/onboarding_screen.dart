import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';

import '../../l10n/sprache.dart';
import '../widgets/karten_widget.dart';

Karte _demoKarte(String id, List<String> slots) => Karte(
  id: id,
  cardId: id,
  name: id,
  vers: const Vers(stelle: '', text: ''),
  slots: slots.map(SlotSymbol.parse).toList(),
  kategorie: Kategorie.gebet,
  seltenheit: 'haeufig',
  sofort: false,
  effekt: null,
  anzahlImDeckMax: 3,
  pictureLink: '',
);

/// Kurzes, seitenweises Tutorial vor dem ersten Spiel. Die Loch-Mechanik ist
/// laut ARCHITEKTUR.md das "visuelle Alleinstellungsmerkmal" — hier wird sie
/// nicht nur erklärt, sondern mit echten [KartenWidget]s vorgeführt.
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFertig;

  const OnboardingScreen({super.key, required this.onFertig});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _seite = 0;

  static const int _anzahlSeiten = 5;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _weiter() {
    if (_seite == _anzahlSeiten - 1) {
      widget.onFertig();
      return;
    }
    _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.ease);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _seite = i),
                children: const [
                  _WillkommenSeite(),
                  _KartenaufbauSeite(),
                  _LochMechanikSeite(),
                  _RundenablaufSeite(),
                  _LosGehtsSeite(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  TextButton(
                    onPressed: widget.onFertig,
                    child: Text(context.l10n.ueberspringen),
                  ),
                  const Spacer(),
                  Row(
                    children: List.generate(
                      _anzahlSeiten,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _seite
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _weiter,
                    child: Text(_seite == _anzahlSeiten - 1 ? context.l10n.losGehts : context.l10n.weiter),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeitenGeruest extends StatelessWidget {
  final String titel;
  final Widget inhalt;

  const _SeitenGeruest({required this.titel, required this.inhalt});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titel, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          Expanded(child: Center(child: inhalt)),
        ],
      ),
    );
  }
}

class _WillkommenSeite extends StatelessWidget {
  const _WillkommenSeite();

  @override
  Widget build(BuildContext context) {
    return _SeitenGeruest(
      titel: context.l10n.onbWillkommenTitel,
      inhalt: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 64, color: Colors.amber),
          const SizedBox(height: 24),
          Text(
            context.l10n.onbZiel,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.onbMotto,
            textAlign: TextAlign.center,
            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _KartenaufbauSeite extends StatelessWidget {
  const _KartenaufbauSeite();

  @override
  Widget build(BuildContext context) {
    return _SeitenGeruest(
      titel: context.l10n.onbKartenTitel,
      inhalt: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.onbKartenText,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SymbolErklaerung(
                bild: 'assets/artwork/V_2.png',
                titel: context.l10n.onbBunt,
                beschreibung: context.l10n.onbBuntText,
              ),
              const SizedBox(width: 24),
              _SymbolErklaerung(
                bild: 'assets/artwork/V_-1.png',
                titel: context.l10n.onbSchwarz,
                beschreibung: context.l10n.onbSchwarzText,
              ),
              const SizedBox(width: 24),
              _SymbolErklaerung(
                bild: 'assets/artwork/Empty.png',
                titel: context.l10n.onbLoch,
                beschreibung: context.l10n.onbLochText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Unterlegt eine Demo-Karte mit dem Spielbrett-Grün. Auf hellem Grund wäre
/// nicht zu sehen, dass ein Loch durchsichtig ist — und genau darum geht es
/// auf dieser Seite.
class _AufBrett extends StatelessWidget {
  final Widget child;

  const _AufBrett({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFF2A4433),
      borderRadius: BorderRadius.circular(10),
    ),
    child: child,
  );
}

class _SymbolErklaerung extends StatelessWidget {
  final String bild;
  final String titel;
  final String beschreibung;

  const _SymbolErklaerung({
    required this.bild,
    required this.titel,
    required this.beschreibung,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(bild, width: 48, height: 48),
        const SizedBox(height: 8),
        Text(titel, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(
          beschreibung,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

class _LochMechanikSeite extends StatelessWidget {
  const _LochMechanikSeite();

  @override
  Widget build(BuildContext context) {
    // Karte A: V1 bunt (2, zählt erst durch ein Loch), V2 schwarz (-1,
    // zählt immer). Karte B: Löcher genau dort, wo A etwas zu zeigen hat.
    final karteA = _demoKarte('a', ['2', '-1', '0', '0', '0', '0']);
    final karteB = _demoKarte('b', ['x', 'x', '0', '0', '0', '0']);
    final vorher = Spielfeld([Kartenlage(karteA)]);
    final nachher = Spielfeld([Kartenlage(karteB), Kartenlage(karteA)]);

    return _SeitenGeruest(
      titel: context.l10n.onbKernTitel,
      inhalt: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.onbKernText,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Text(context.l10n.onbVorher, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _AufBrett(child: StapelWidget(feld: vorher, breite: 110)),
                  const SizedBox(height: 8),
                  Text(context.l10n.onbVorherPunkte, style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.arrow_forward, size: 32),
              ),
              Column(
                children: [
                  Text(context.l10n.onbNachher, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _AufBrett(child: StapelWidget(feld: nachher, breite: 110)),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.onbNachherPunkte,
                    style: const TextStyle(color: Colors.green),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.onbKernFuss,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _RundenablaufSeite extends StatelessWidget {
  const _RundenablaufSeite();

  @override
  Widget build(BuildContext context) {
    return _SeitenGeruest(
      titel: context.l10n.onbZugTitel,
      inhalt: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SchrittZeile(
            nummer: 1,
            titel: context.l10n.onbSchrittBauen,
            beschreibung: context.l10n.onbSchrittBauenText,
          ),
          _SchrittZeile(
            nummer: 2,
            titel: context.l10n.onbSchrittEvil,
            beschreibung: context.l10n.onbSchrittEvilText,
          ),
          _SchrittZeile(
            nummer: 3,
            titel: context.l10n.onbSchrittWertung,
            beschreibung: context.l10n.onbSchrittWertungText,
          ),
          _SchrittZeile(
            nummer: 4,
            titel: context.l10n.onbSchrittNachziehen,
            beschreibung: context.l10n.onbSchrittNachziehenText,
          ),
        ],
      ),
    );
  }
}

class _SchrittZeile extends StatelessWidget {
  final int nummer;
  final String titel;
  final String beschreibung;

  const _SchrittZeile({
    required this.nummer,
    required this.titel,
    required this.beschreibung,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 14, child: Text('$nummer')),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titel, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(beschreibung, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LosGehtsSeite extends StatelessWidget {
  const _LosGehtsSeite();

  @override
  Widget build(BuildContext context) {
    return _SeitenGeruest(
      titel: context.l10n.onbBereitTitel,
      inhalt: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 64, color: Colors.green),
          const SizedBox(height: 24),
          Text(
            context.l10n.onbBereitText,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.onbBereitFuss,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
