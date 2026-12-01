import 'dart:math';

import 'package:btcg_engine/engine.dart';
import 'package:flutter/material.dart';

import '../../data/deck_repository.dart';
import '../../l10n/sprache.dart';
import '../widgets/cover_flow.dart';
import '../widgets/karten_widget.dart';
import '../widgets/slot_symbole.dart';
import '../widgets/spiel_hilfen.dart';

/// Eigenes Deck zusammenstellen (Issue #17): Auswahl aus dem ganzen
/// Kartenpool (Kartenbesitz gibt es noch nicht, siehe #10/#11), Live-Prüfung
/// gegen REGELWERK §2 über [pruefeDeck], Speichern über [DeckRepository].
///
/// Zwei [CoverFlow]s wie im klassischen iTunes: oben das Deck, unten alle
/// Karten. Waagerecht wischen blättert, hoch/runter ziehen hebt eine Karte
/// an. Über dem Deck öffnet sich beim Ziehen eine Lücke, in die die Karte
/// fällt — so wird hinzugefügt und umsortiert. Deck-Karte nach unten in den
/// Pool ziehen nimmt sie heraus. Antippen der mittleren Karte zeigt sie groß.
class DeckbauScreen extends StatefulWidget {
  final Kartenset kartenset;

  /// Eigener Kartenbesitz (docs/SAMMLUNG.md). `null` = alle Karten frei
  /// (freies Spiel ohne Sammlung).
  final Sammlung? sammlung;

  const DeckbauScreen({super.key, required this.kartenset, this.sammlung});

  @override
  State<DeckbauScreen> createState() => _DeckbauScreenState();
}

/// Eine gezogene Karte plus Herkunft: [deckIndex] ist die Position im Deck
/// (umsortieren/entfernen) oder `null` für eine Karte aus dem Pool.
class _Zug {
  final Karte karte;
  final int? deckIndex;
  const _Zug(this.karte, {this.deckIndex});
}

/// Sentinel-Wert für den "Neues Deck…"-Eintrag im Deck-Wechsel-Menü — kann
/// keine echte Deck-ID sein ([DeckRepository] erzeugt IDs aus Zeitstempeln.
const String _neuesDeckSentinel = '__neu__';

class _DeckbauScreenState extends State<DeckbauScreen> {
  late List<Karte> _deck;
  late final List<Karte> _auswaehlbar;
  late List<DeckEintrag> _alleDecks;
  late String _aktiveDeckId;
  Kategorie? _filter;
  _Sortierung _sortierung = _Sortierung.kategorie;
  int _deckSeite = 0;
  int _poolSeite = 0;
  Kategorie? _deckFilter;

  /// Einfüge-Lücke im Deck-Coverflow, solange eine Karte darüber gezogen wird.
  int? _deckLuecke;
  final _deckFlow = GlobalKey<CoverFlowState>();

  DeckEintrag get _aktuellerEintrag =>
      _alleDecks.firstWhere((d) => d.id == _aktiveDeckId, orElse: () => _alleDecks.first);

  @override
  void initState() {
    super.initState();
    final besitz = widget.sammlung;
    _auswaehlbar = widget.kartenset.alleKarten
        .where((k) => k.kategorie != Kategorie.start && (besitz == null || (besitz[k.id] ?? 0) > 0))
        .toList();
    _alleDecks = DeckRepository.alle();
    _aktiveDeckId = DeckRepository.aktiveId() ?? _alleDecks.first.id;
    _deck = List.of(DeckRepository.ladeKarten(_aktuellerEintrag, widget.kartenset.alleKarten));
  }

  void _deckAnsichtZuruecksetzen() {
    _deckFilter = null;
    _deckLuecke = null;
    _deckSeite = 0;
  }

  /// Sichert unsauber gespeicherte Änderungen am aktuellen Deck, bevor die
  /// Ansicht auf ein anderes Deck wechselt — sonst gingen Karten, die man
  /// gerade gezogen aber noch nicht per "Speichern" bestätigt hat, beim
  /// Wechsel stillschweigend verloren. Das Zieldeck wird danach frisch aus
  /// dem Repository geladen statt aus `_alleDecks` — die zwischengespeicherte
  /// Liste kann für genau dieses Deck veraltet sein, wenn es seit dem letzten
  /// Auffrischen (z. B. beim Anlegen) bearbeitet, aber noch nie wieder
  /// verlassen wurde.
  Future<void> _wechseln(String neueId) async {
    await DeckRepository.speichereKarten(_aktiveDeckId, _deck);
    await DeckRepository.setzeAktiv(neueId);
    final alleDecks = DeckRepository.alle();
    final ziel = alleDecks.firstWhere((d) => d.id == neueId, orElse: () => alleDecks.first);
    if (!mounted) return;
    setState(() {
      _alleDecks = alleDecks;
      _aktiveDeckId = ziel.id;
      _deck = List.of(DeckRepository.ladeKarten(ziel, widget.kartenset.alleKarten));
      _deckAnsichtZuruecksetzen();
    });
  }

  Future<void> _deckWechseln(String id) async {
    if (id == _aktiveDeckId) return;
    await _wechseln(id);
  }

  Future<String?> _namensDialog({required String titel, required String startwert, required String knopf}) {
    final controller = TextEditingController(text: startwert);
    return showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(titel),
            content: TextField(controller: controller, autofocus: true),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.abbrechen)),
              FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: Text(knopf)),
            ],
          ),
    );
  }

  Future<void> _neuesDeckAnlegen() async {
    final name = await _namensDialog(
      titel: context.l10n.neuesDeck,
      startwert: context.l10n.deckNameVorschlag(_alleDecks.length + 1),
      knopf: context.l10n.anlegen,
    );
    if (name == null || name.isEmpty) return;
    await DeckRepository.speichereKarten(_aktiveDeckId, _deck);
    final id = await DeckRepository.anlegen(name);
    if (!mounted) return;
    setState(() {
      _alleDecks = DeckRepository.alle();
      _aktiveDeckId = id;
      _deck = [];
      _deckAnsichtZuruecksetzen();
    });
  }

  Future<void> _deckUmbenennen() async {
    final neuerName = await _namensDialog(
      titel: context.l10n.deckUmbenennen,
      startwert: _aktuellerEintrag.name,
      knopf: context.l10n.umbenennen,
    );
    if (neuerName == null || neuerName.isEmpty) return;
    await DeckRepository.umbenennen(_aktiveDeckId, neuerName);
    if (!mounted) return;
    setState(() => _alleDecks = DeckRepository.alle());
  }

  Future<void> _deckLoeschen() async {
    final bestaetigt = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(context.l10n.deckLoeschenFrage),
            content: Text(context.l10n.deckLoeschenText(_aktuellerEintrag.name)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.abbrechen)),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(context.l10n.loeschen)),
            ],
          ),
    );
    if (bestaetigt != true) return;
    await DeckRepository.loeschen(_aktiveDeckId);
    final alleDecks = DeckRepository.alle();
    final aktiveId = DeckRepository.aktiveId() ?? alleDecks.first.id;
    final aktivesEintrag = alleDecks.firstWhere((d) => d.id == aktiveId, orElse: () => alleDecks.first);
    if (!mounted) return;
    setState(() {
      _alleDecks = alleDecks;
      _aktiveDeckId = aktivesEintrag.id;
      _deck = List.of(DeckRepository.ladeKarten(aktivesEintrag, widget.kartenset.alleKarten));
      _deckAnsichtZuruecksetzen();
    });
  }

  /// Filtert [karten] nach [filter] (Kategorie, `null` = alle) und sortiert
  /// nach [sortierung] — `_Sortierung.kategorie` fällt dabei auf
  /// Kategorie-dann-Name zurück.
  List<Karte> _sortiere(List<Karte> karten, _Sortierung sortierung) => List<Karte>.of(karten)..sort((a, b) {
    final wa = sortierung.wertFuer(a);
    final wb = sortierung.wertFuer(b);
    if (wa == null || wb == null) {
      final kat = a.kategorie.index.compareTo(b.kategorie.index);
      return kat != 0 ? kat : a.name.compareTo(b.name);
    }
    // Absteigend: der beste Wert beim gewählten Kriterium zuerst.
    return wa != wb ? wb.compareTo(wa) : a.name.compareTo(b.name);
  });

  List<Karte> get _poolGefiltert => _sortiere(
    _filter == null ? _auswaehlbar : _auswaehlbar.where((k) => k.kategorie == _filter).toList(),
    _sortierung,
  );

  /// Das Deck hat immer **deine** Reihenfolge (Ziehen sortiert um, das
  /// Sortiermenü ordnet einmalig neu). Angezeigt werden die Indizes in
  /// [_deck], die zum Deck-Filter passen.
  List<int> get _deckAnzeige => [
    for (var i = 0; i < _deck.length; i++)
      if (_deckFilter == null || _deck[i].kategorie == _deckFilter) i,
  ];

  int _anzahlImDeck(Karte karte) => _deck.where((k) => k.id == karte.id).length;

  /// Wie oft [karte] ins Deck darf: Deck-Limit, bei eigener Sammlung
  /// höchstens so oft, wie man sie besitzt.
  int _erlaubt(Karte karte) {
    final besitz = widget.sammlung;
    final limit = karte.anzahlImDeckMax;
    if (besitz == null) return limit;
    final n = besitz[karte.id] ?? 0;
    return n < limit ? n : limit;
  }

  bool _kannHinzufuegen(Karte karte) => _anzahlImDeck(karte) < _erlaubt(karte);

  /// Hängt [karte] ans Deck an und blättert das Deck-Karussell dorthin.
  void _hinzufuegen(Karte karte) {
    if (!_kannHinzufuegen(karte)) return;
    setState(() {
      _deck.add(karte);
      if (_deckFilter != null && _deckFilter != karte.kategorie) _deckFilter = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _deckFlow.currentState?.zeige(_deckAnzeige.length - 1));
  }

  void _entfernenBei(int deckIndex) => setState(() => _deck.removeAt(deckIndex));

  /// Legt die gezogene Karte in die Lücke [luecke] (Anzeige-Index) des
  /// Deck-Karussells: aus dem Pool = einfügen, aus dem Deck = umsortieren.
  void _ablegenInLuecke(_Zug zug, int luecke) {
    final anzeige = _deckAnzeige;
    var ziel = luecke < anzeige.length ? anzeige[luecke] : (anzeige.isEmpty ? _deck.length : anzeige.last + 1);
    setState(() {
      _deckLuecke = null;
      final alt = zug.deckIndex;
      if (alt != null) {
        if (alt == ziel || alt + 1 == ziel) return; // bleibt, wo sie ist
        final karte = _deck.removeAt(alt);
        if (alt < ziel) ziel--;
        _deck.insert(ziel, karte);
      } else {
        if (!_kannHinzufuegen(zug.karte)) return;
        if (_deckFilter != null && _deckFilter != zug.karte.kategorie) _deckFilter = null;
        _deck.insert(ziel, zug.karte);
      }
    });
  }

  void _filterSetzen(Kategorie? kategorie) => setState(() => _filter = kategorie);

  void _sortierungSetzen(_Sortierung sortierung) => setState(() => _sortierung = sortierung);

  void _deckFilterSetzen(Kategorie? kategorie) => setState(() => _deckFilter = kategorie);

  /// Ordnet das Deck einmalig nach [sortierung] neu und zeigt den Anfang.
  void _deckSortieren(_Sortierung sortierung) {
    setState(() => _deck = _sortiere(_deck, sortierung));
    _deckFlow.currentState?.zeige(0);
  }

  void _zufaelligFuellen() {
    if (widget.sammlung != null) {
      final zufall = Random();
      final exemplare = [
        for (final k in _auswaehlbar)
          for (var n = 0; n < _erlaubt(k); n++) k,
      ]..shuffle(zufall);
      final evil = <String, Karte>{};
      final rest = <Karte>[];
      for (final k in exemplare) {
        if (k.kategorie == Kategorie.evil) {
          if (evil.length < kEvilAnzahlImDeck) evil[k.id] = k;
        } else if (rest.length < kDeckGroesse - kEvilAnzahlImDeck) {
          rest.add(k);
        }
      }
      setState(() => _deck = [...rest, ...evil.values]);
      return;
    }
    final aufbau = baueZufaelligesDeck(
      id: 'vorschlag',
      name: '',
      alleKarten: widget.kartenset.alleKarten,
      seed: DateTime.now().millisecondsSinceEpoch,
    );
    setState(() => _deck = List.of(aufbau.deck));
  }

  void _leeren() => setState(() => _deck.clear());

  Future<void> _speichern() async {
    await DeckRepository.speichereKarten(_aktiveDeckId, _deck);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.deckGespeichert)));
  }

  Widget _karteVoll(Karte karte) => KartenWidget.handkarte(karte, breite: null, ansicht: KartenAnsicht.voll);

  /// Die gezogene Karte unter dem Finger: leicht gekippt mit Schatten, wie
  /// eine angehobene echte Karte.
  Widget _feedback(Karte karte) => FractionalTranslation(
    translation: const Offset(-0.5, -0.5),
    child: Transform.rotate(
      angle: -0.05,
      child: Material(
        color: Colors.transparent,
        elevation: 12,
        shadowColor: Colors.black,
        child: KartenWidget.handkarte(karte, breite: 150, ansicht: KartenAnsicht.voll),
      ),
    ),
  );

  /// Hoch/runter ziehen hebt die Karte an (`affinity: Axis.vertical`),
  /// waagerecht bleibt fürs Blättern frei — kein langes Drücken nötig.
  Widget _ziehbar(_Zug zug, Widget kind) => Draggable<_Zug>(
    data: zug,
    affinity: Axis.vertical,
    dragAnchorStrategy: pointerDragAnchorStrategy,
    feedback: _feedback(zug.karte),
    childWhenDragging: Opacity(opacity: 0.25, child: kind),
    onDragEnd: (_) {
      if (_deckLuecke != null) setState(() => _deckLuecke = null);
    },
    child: kind,
  );

  Future<void> _gross(Karte karte, {required bool ausDeck, int? deckIndex}) => showDialog<void>(
    context: context,
    builder:
        (context) => Dialog(
          backgroundColor: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: KartenWidget.handkarte(karte, ansicht: KartenAnsicht.voll, breite: 340)),
              const SizedBox(height: 12),
              if (ausDeck)
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    if (deckIndex != null) _entfernenBei(deckIndex);
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                  label: Text(context.l10n.ausDemDeckNehmen),
                )
              else
                FilledButton.icon(
                  onPressed:
                      _kannHinzufuegen(karte)
                          ? () {
                            Navigator.pop(context);
                            _hinzufuegen(karte);
                          }
                          : null,
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(_kannHinzufuegen(karte) ? context.l10n.insDeckLegen : context.l10n.maximumErreicht),
                ),
            ],
          ),
        ),
  );

  @override
  Widget build(BuildContext context) {
    final fehler = [for (final f in pruefeDeckDetail(_deck)) deckFehlerText(context.l10n, f)];
    final evilAnzahl = _deck.where((k) => k.kategorie == Kategorie.evil).length;
    final deckAnzeige = _deckAnzeige;
    final pool = _poolGefiltert;
    final deckMitte = deckAnzeige.isEmpty ? 0 : _deckSeite.clamp(0, deckAnzeige.length - 1);
    final poolMitte = pool.isEmpty ? 0 : _poolSeite.clamp(0, pool.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Text(_aktuellerEintrag.name),
        actions: [
          IconButton(onPressed: _deckUmbenennen, icon: const Icon(Icons.edit_outlined), tooltip: context.l10n.deckUmbenennen),
          IconButton(
            onPressed: _alleDecks.length > 1 ? _deckLoeschen : null,
            icon: const Icon(Icons.delete_outline),
            tooltip: context.l10n.deckLoeschen,
          ),
          PopupMenuButton<String>(
            key: const ValueKey('deck-wechsel-menu'),
            tooltip: context.l10n.deckWechseln,
            icon: const Icon(Icons.folder_open_outlined),
            onSelected: (id) => id == _neuesDeckSentinel ? _neuesDeckAnlegen() : _deckWechseln(id),
            itemBuilder:
                (context) => [
                  for (final d in _alleDecks)
                    CheckedPopupMenuItem(value: d.id, checked: d.id == _aktiveDeckId, child: Text(d.name)),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: _neuesDeckSentinel,
                    child: Row(
                      children: [const Icon(Icons.add), const SizedBox(width: 8), Text(context.l10n.neuesDeckMenu)],
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: Column(
        children: [
          _StatusLeiste(gesamt: _deck.length, evil: evilAnzahl, fehler: fehler, deck: _deck),
          KeyedSubtree(
            key: const ValueKey('deck-filterrow'),
            child: _Kopfzeile(
              titel: context.l10n.deinDeck,
              filter: _KategorieFilter(aktuell: _deckFilter, onGewaehlt: _deckFilterSetzen),
              sortierung: _SortierMenu(key: const ValueKey('deck-sortmenu'), onGewaehlt: _deckSortieren),
            ),
          ),
          Expanded(
            flex: 5,
            child: DragTarget<_Zug>(
              key: const ValueKey('deck-dragtarget'),
              onWillAcceptWithDetails: (d) => d.data.deckIndex != null || _kannHinzufuegen(d.data.karte),
              onMove: (d) {
                final luecke = _deckFlow.currentState?.lueckeBei(d.offset) ?? deckAnzeige.length;
                if (luecke != _deckLuecke) setState(() => _deckLuecke = luecke);
              },
              onLeave: (_) => setState(() => _deckLuecke = null),
              onAcceptWithDetails: (d) => _ablegenInLuecke(d.data, _deckLuecke ?? deckAnzeige.length),
              builder:
                  (context, kandidaten, _) => _Buehne(
                    hervorgehoben: kandidaten.isNotEmpty,
                    child:
                        deckAnzeige.isEmpty && _deckLuecke == null
                            ? _LeerHinweis(
                              context.l10n.deckLeerTitel,
                              context.l10n.deckLeerHinweis,
                            )
                            : CoverFlow(
                              key: _deckFlow,
                              anzahl: deckAnzeige.length,
                              luecke: _deckLuecke,
                              karteBauen: (context, i) => _karteVoll(_deck[deckAnzeige[i]]),
                              interaktion:
                                  (context, i, kind) =>
                                      _ziehbar(_Zug(_deck[deckAnzeige[i]], deckIndex: deckAnzeige[i]), kind),
                              onMitteGeaendert: (i) => setState(() => _deckSeite = i),
                              onMitteAngetippt:
                                  (i) => _gross(_deck[deckAnzeige[i]], ausDeck: true, deckIndex: deckAnzeige[i]),
                            ),
                  ),
            ),
          ),
          _Bildunterschrift(
            key: const ValueKey('deck-mitte'),
            karte: deckAnzeige.isEmpty ? null : _deck[deckAnzeige[deckMitte]],
            position: deckAnzeige.isEmpty ? '' : '${deckMitte + 1} / ${deckAnzeige.length}',
            aktion:
                deckAnzeige.isEmpty
                    ? null
                    : IconButton.filledTonal(
                      key: const ValueKey('deck-entfernen'),
                      tooltip: context.l10n.ausDeckEntfernen,
                      onPressed: () => _entfernenBei(deckAnzeige[deckMitte]),
                      icon: const Icon(Icons.remove),
                    ),
          ),
          const Divider(height: 1),
          KeyedSubtree(
            key: const ValueKey('pool-filterrow'),
            child: _Kopfzeile(
              titel: context.l10n.alleKarten,
              filter: _KategorieFilter(aktuell: _filter, onGewaehlt: _filterSetzen),
              sortierung: _SortierMenu(
                key: const ValueKey('pool-sortmenu'),
                aktuell: _sortierung,
                onGewaehlt: _sortierungSetzen,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: DragTarget<_Zug>(
              key: const ValueKey('pool-dragtarget'),
              onWillAcceptWithDetails: (d) => d.data.deckIndex != null,
              onAcceptWithDetails: (d) => _entfernenBei(d.data.deckIndex!),
              builder:
                  (context, kandidaten, _) => _Buehne(
                    hervorgehoben: kandidaten.isNotEmpty,
                    hinweis: kandidaten.isNotEmpty ? context.l10n.loslassenEntfernen : null,
                    child:
                        pool.isEmpty
                            ? _LeerHinweis(context.l10n.keineKartenKategorie, '')
                            : CoverFlow(
                              key: ValueKey(('pool', _filter, _sortierung)),
                              anzahl: pool.length,
                              karteBauen: (context, i) => _poolKarte(pool[i]),
                              interaktion:
                                  (context, i, kind) =>
                                      _kannHinzufuegen(pool[i]) ? _ziehbar(_Zug(pool[i]), kind) : kind,
                              onMitteGeaendert: (i) => setState(() => _poolSeite = i),
                              onMitteAngetippt: (i) => _gross(pool[i], ausDeck: false),
                            ),
                  ),
            ),
          ),
          _Bildunterschrift(
            key: const ValueKey('pool-mitte'),
            karte: pool.isEmpty ? null : pool[poolMitte],
            position: pool.isEmpty ? '' : '${poolMitte + 1} / ${pool.length}',
            aktion:
                pool.isEmpty
                    ? null
                    : IconButton.filled(
                      key: const ValueKey('pool-hinzufuegen'),
                      tooltip: context.l10n.zumDeckHinzufuegen,
                      onPressed: _kannHinzufuegen(pool[poolMitte]) ? () => _hinzufuegen(pool[poolMitte]) : null,
                      icon: const Icon(Icons.add),
                    ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              TextButton(onPressed: _leeren, child: Text(context.l10n.leeren)),
              TextButton(onPressed: _zufaelligFuellen, child: Text(context.l10n.zufaelligFuellen)),
              const Spacer(),
              FilledButton(onPressed: fehler.isEmpty ? _speichern : null, child: Text(context.l10n.speichern)),
            ],
          ),
        ),
      ),
    );
  }

  /// Pool-Karte mit Zähler „im Deck / erlaubt"; ausgegraut, wenn das
  /// Maximum erreicht ist.
  Widget _poolKarte(Karte karte) {
    final kann = _kannHinzufuegen(karte);
    return Opacity(
      opacity: kann ? 1.0 : 0.45,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _karteVoll(karte),
          Positioned(top: 4, right: 4, child: _Zaehler(anzahl: _anzahlImDeck(karte), max: _erlaubt(karte))),
        ],
      ),
    );
  }
}

/// Dunkle Bühne hinter dem Coverflow — auf Schwarz wirken Spiegelung und
/// Perspektive wie im Original; beim Ziehen leuchtet der Rand als Ziel auf.
class _Buehne extends StatelessWidget {
  final bool hervorgehoben;
  final String? hinweis;
  final Widget child;
  const _Buehne({required this.hervorgehoben, required this.child, this.hinweis});

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2A2F3A), Color(0xFF0B0D12)],
      ),
      border: Border.all(color: hervorgehoben ? Colors.amber : Colors.transparent, width: 3),
    ),
    child: Stack(
      children: [
        Positioned.fill(child: child),
        if (hinweis != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(16)),
                child: Text(hinweis!, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
      ],
    ),
  );
}

class _LeerHinweis extends StatelessWidget {
  final String titel;
  final String text;
  const _LeerHinweis(this.titel, this.text);

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titel, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        if (text.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Icon(Icons.swipe_up_outlined, color: Colors.white54, size: 32),
          const SizedBox(height: 6),
          Text(text, style: const TextStyle(color: Colors.white70)),
        ],
      ],
    ),
  );
}

/// Titelzeile wie in iTunes unter dem Coverflow: Name der Karte in der
/// Mitte, Position im Stapel und die passende Schnellaktion.
class _Bildunterschrift extends StatelessWidget {
  final Karte? karte;
  final String position;
  final Widget? aktion;
  const _Bildunterschrift({super.key, required this.karte, required this.position, this.aktion});

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFF0B0D12),
    padding: const EdgeInsets.fromLTRB(16, 2, 8, 4),
    child: Row(
      children: [
        Expanded(
          child:
              karte == null
                  ? const SizedBox(height: 40)
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        karte!.name,
                        key: const ValueKey('mitte-name'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${karte!.vers.stelle} · $position',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  ),
        ),
        if (aktion != null) aktion!,
      ],
    ),
  );
}

class _Kopfzeile extends StatelessWidget {
  final String titel;
  final Widget filter;
  final Widget sortierung;
  const _Kopfzeile({required this.titel, required this.filter, required this.sortierung});

  @override
  Widget build(BuildContext context) => Container(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    padding: const EdgeInsets.only(left: 12),
    child: Row(
      children: [
        Text(titel, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        Expanded(child: filter),
        sortierung,
      ],
    ),
  );
}

class _StatusLeiste extends StatelessWidget {
  final int gesamt;
  final int evil;
  final List<String> fehler;
  final List<Karte> deck;

  const _StatusLeiste({required this.gesamt, required this.evil, required this.fehler, required this.deck});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: fehler.isEmpty ? Colors.green.withValues(alpha: 0.12) : Colors.orange.withValues(alpha: 0.12),
    padding: const EdgeInsets.all(12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _statusText(context)),
        if (deck.isNotEmpty) _SpaltenProfil(deck: deck),
      ],
    ),
  );

  Widget _statusText(BuildContext context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.deckStatus(gesamt, kDeckGroesse, evil, kEvilAnzahlImDeck),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        if (fehler.isEmpty)
          Text(context.l10n.deckGueltig, style: const TextStyle(color: Colors.green))
        else
          for (final f in fehler) Text(f, style: const TextStyle(color: Colors.deepOrange)),
      ],
    );
}

class _KategorieFilter extends StatelessWidget {
  final Kategorie? aktuell;
  final void Function(Kategorie?) onGewaehlt;

  const _KategorieFilter({required this.aktuell, required this.onGewaehlt});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Row(
      children: [
        _chip(context, null, context.l10n.filterAlle),
        for (final k in Kategorie.values)
          if (k != Kategorie.start) _chip(context, k, kategorieName(context.l10n, k)),
      ],
    ),
  );

  Widget _chip(BuildContext context, Kategorie? kategorie, String label) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: ChoiceChip(label: Text(label), selected: aktuell == kategorie, onSelected: (_) => onGewaehlt(kategorie)),
  );
}

class _Zaehler extends StatelessWidget {
  final int anzahl;
  final int max;

  const _Zaehler({required this.anzahl, required this.max});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: anzahl > 0 ? Colors.blue.shade700 : Colors.black54,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white, width: 1),
    ),
    child: Text('$anzahl/$max', style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
  );
}

/// Sortierkriterium für den Pool. [wertFuer] liefert `null` für die
/// Standardsortierung (Kategorie, dann Name) — die Ausgangsliste ist schon
/// so sortiert, dann wird gar nicht erst neu verglichen —, sonst eine Zahl,
/// bei der der größte Wert zuerst steht.
///
/// "Stärke" (Marginal-Contribution-Analyse aus `tools/simulator/bin/
/// kartenstaerke.dart`) fehlt hier bewusst — dieser Wert wird bisher nur in
/// der Simulation berechnet, nicht als Kartenfeld in der App ausgeliefert,
/// bräuchte also eine eigene Daten-Pipeline statt nur eine Sortierfunktion.
/// Seltenheit dagegen steht schon auf jeder Karte (auch schon farblich am
/// Rahmen zu erkennen, [seltenheitsFarbe]) und kostet hier nur eine Zeile.
enum _Sortierung {
  kategorie,
  seltenheit,
  v1,
  v2,
  s1,
  s2,
  hg1,
  hg2;

  String label(AppLocalizations l) => switch (this) {
    _Sortierung.kategorie => l.sortKategorie,
    _Sortierung.seltenheit => l.sortSeltenheit,
    _Sortierung.v1 => l.sortSlot(l.personVater, 1),
    _Sortierung.v2 => l.sortSlot(l.personVater, 2),
    _Sortierung.s1 => l.sortSlot(l.personSohn, 1),
    _Sortierung.s2 => l.sortSlot(l.personSohn, 2),
    _Sortierung.hg1 => l.sortSlot(l.personGeist, 1),
    _Sortierung.hg2 => l.sortSlot(l.personGeist, 2),
  };

  int? wertFuer(Karte karte) => switch (this) {
    _Sortierung.kategorie => null,
    _Sortierung.seltenheit => _seltenheitSortWert(karte.seltenheit),
    _Sortierung.v1 => _slotSortWert(karte.slots[0]),
    _Sortierung.v2 => _slotSortWert(karte.slots[1]),
    _Sortierung.s1 => _slotSortWert(karte.slots[2]),
    _Sortierung.s2 => _slotSortWert(karte.slots[3]),
    _Sortierung.hg1 => _slotSortWert(karte.slots[4]),
    _Sortierung.hg2 => _slotSortWert(karte.slots[5]),
  };
}

/// Einheitliche Vergleichsgröße für ein Slot-Symbol: ein Loch gilt als das
/// wertvollste Symbol (deckt beliebige Werte darunter auf), danach absteigend
/// nach Farbwert, ein schwarzer Wert zuletzt (zählt immer negativ).
int _slotSortWert(SlotSymbol symbol) => switch (symbol) {
  Loch() => 3,
  Farbig(wert: final w) => w,
  Schwarz() => -1,
};

/// Dieselbe Rangfolge wie [seltenheitsFarbe]: Gold > Violett > Blau > Grau.
int _seltenheitSortWert(String seltenheit) => switch (seltenheit) {
  'einzigartig' => 3,
  'episch' => 2,
  'selten' => 1,
  _ => 0, // haeufig
};

/// Kompaktes Sortiermenü — ein einzelnes Icon statt einer Zeile voller
/// Optionen, damit auf kleinen Bildschirmen kein zusätzlicher Platz für
/// Sortierkriterien reserviert werden muss.
class _SortierMenu extends StatelessWidget {
  /// `null` = einmalige Aktion (Deck umordnen), sonst die aktive Sortierung.
  final _Sortierung? aktuell;
  final ValueChanged<_Sortierung> onGewaehlt;

  const _SortierMenu({super.key, this.aktuell, required this.onGewaehlt});

  @override
  Widget build(BuildContext context) => PopupMenuButton<_Sortierung>(
    onSelected: onGewaehlt,
    icon: const Icon(Icons.sort),
    tooltip: context.l10n.sortieren,
    itemBuilder:
        (context) => [
          for (final s in _Sortierung.values)
            CheckedPopupMenuItem(value: s, checked: aktuell != null && s == aktuell, child: Text(s.label(context.l10n))),
        ],
  );
}

/// Spalten-Profil des Decks (SPIELDESIGN V5): je Slot-Spalte, wie viele
/// Löcher (hell) und wie viele bunte Werte (kräftig) im Deck stecken. Punkte
/// entstehen, wo Löcher über Werten liegen — ein Deck, das beides in
/// denselben Spalten hat, punktet besser.
class _SpaltenProfil extends StatelessWidget {
  final List<Karte> deck;

  const _SpaltenProfil({required this.deck});

  @override
  Widget build(BuildContext context) {
    final loecher = List.filled(6, 0);
    final werte = List.filled(6, 0);
    for (final k in deck) {
      if (k.kategorie == Kategorie.evil) continue;
      for (var i = 0; i < 6; i++) {
        switch (k.slots[i]) {
          case Loch():
            loecher[i]++;
          case Farbig(:final wert):
            werte[i] += wert;
          case Schwarz():
            break;
        }
      }
    }
    final maximum = [...loecher, ...werte].fold(1, (a, b) => b > a ? b : a);
    const hoehe = 40.0;
    return Tooltip(
      message: context.l10n.spaltenProfil,
      child: Row(
        key: const ValueKey('spalten-profil'),
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 6; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (wert, hell) in [(loecher[i], true), (werte[i], false)])
                        Container(
                          width: 6,
                          height: hoehe * wert / maximum,
                          margin: const EdgeInsets.symmetric(horizontal: 0.5),
                          color: personenFarbe(kSlotOrder[i]).withValues(alpha: hell ? 0.35 : 1),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    WertungsAufschluesselung.slotKurz(context.l10n, kSlotOrder[i]),
                    style: const TextStyle(fontSize: 9),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
