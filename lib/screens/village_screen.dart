import '../core/wardrobe.dart';

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/casa.dart';
import '../core/modo_vila.dart';
import '../core/village.dart';
import '../services/avaliacao.dart';
import '../services/analytics.dart';
import '../shop/loja_service.dart';
import '../shop/produtos.dart';
import '../l10n/idioma.dart';
import '../main.dart';
import '../testing/test_bridge.dart';
import '../ui/palette.dart';
import '../ui/typography.dart';
import '../ui/widgets.dart';
import '../village/scene.dart';
import 'casa_screen.dart';
import 'obra_screen.dart';

/// Capi's village: a floating island that fills up with things built with
/// the stars earned in the levels. Pops with `true` when the player wants to
/// go play for more stars.
///
/// With [onJogar] it is the app's first screen (a new player on the
/// iPhone, see ModoVila): no way back, and "Jogar" calls it instead.
class VillageScreen extends StatefulWidget {
  const VillageScreen({super.key, required this.services, this.onJogar});
  final AppServices services;
  final VoidCallback? onJogar;

  @override
  State<VillageScreen> createState() => _VillageScreenState();
}

class _VillageScreenState extends State<VillageScreen>
    with SingleTickerProviderStateMixin {
  final _rng = Random();
  final _clock = ValueNotifier<double>(0);
  final _model = VillageModel();
  final _cache = VillageCache();
  late final Ticker _ticker;

  /// Set when an item is built: the next tick starts its drop. The ticker
  /// is muted while the obra covers the village, so [_clock] is stale right
  /// after it closes (and jumps on the next tick).
  Completer<void>? _dropStart;
  late String _line = _idleLine();
  Timer? _lineTimer;

  /// What Capi says when an item is tapped (Portuguese; translated when
  /// said, like the other lines below).
  static const _remarks = {
    'flores': 'As borboletas não largam essas flores!',
    'cerca': 'Cerquinha branquinha, pintada por mim!',
    'banco': 'Melhor lugar pra ver o pôr do sol.',
    'arvore': 'Acerola fresquinha! Quer uma?',
    'barco': 'Bora dar uma volta na lagoa?',
    'horta': 'Cenoura e repolho: almoço garantido!',
    'poste': 'De noite os vaga-lumes vêm brincar aqui.',
    'pier': 'Daqui eu pulo na água. Tchibum!',
    'casinha': 'Lar, doce lar! Até a chaminé funciona.',
    'balanco': 'Uiii! Mais alto, mais alto!',
    'fonte': 'Dizem que quem joga uma moeda volta sempre.',
    'roda': 'Lá de cima dá pra ver as nuvens!',
  };

  static const _pupLines = [
    'Esse filhote você salvou de um bloco! Olha a alegria dele.',
    'Os filhotes adoram brincar perto da lagoa.',
    'Os filhotes que você salva vêm brincar aqui!',
  ];

  static const _capiLines = [
    'Ei, isso faz cócegas!',
    'Bora construir mais coisa?',
    'Cada estrela vira um tijolinho!',
    'Essa ilha tá ficando um charme.',
  ];

  @override
  void initState() {
    super.initState();
    _model
      ..built = _built.toSet()
      ..selected = Village.suggestion(_built)?.id
      ..pups = widget.services.store.pupsSaved
      ..look = CapiLook.of(widget.services.store);
    VillageSprites.load().then((sprites) {
      if (mounted) setState(() => _model.sprites = sprites);
    });
    _ticker = createTicker((elapsed) {
      _clock.value = elapsed.inMicroseconds / 1e6;
      final start = _dropStart;
      if (start != null) {
        _dropStart = null;
        _model.buildStart = _clock.value;
        start.complete();
      }
    })..start();
    if (kTestBridge) {
      TestBridge.instance
        ..screen = 'village'
        ..villageDrop = () => _model.building == null
            ? null
            : ((_clock.value - _model.buildStart) / VillageModel.buildTime)
                  .clamp(0.0, 1.0);
    }
  }

  @override
  void dispose() {
    // The next screen may already have opened (the game, on "Jogar").
    if (kTestBridge && TestBridge.instance.screen == 'village') {
      TestBridge.instance
        ..screen = 'home'
        ..villageDrop = null;
    }
    _lineTimer?.cancel();
    _ticker.dispose();
    _clock.dispose();
    _cache.dispose();
    for (final image in _model.sprites.values) {
      image.dispose();
    }
    super.dispose();
  }

  List<String> get _built => widget.services.store.villageItems;

  /// What [item] costs now (the first ones are free on the iPhone).
  int _custo(VillageItem item) => ModoVila.custo(item, widget.services.store);

  bool get _comeco => widget.onJogar != null;

  void _jogar() {
    final onJogar = widget.onJogar;
    if (onJogar != null) return onJogar();
    Navigator.of(context).pop(true);
  }

  /// The item picked in the market.
  VillageItem? get _selected {
    final id = _model.selected;
    return id == null || _built.contains(id) ? null : Village.byId(id);
  }

  void _select(VillageItem item) {
    if (_model.building != null) return;
    widget.services.feedback.click();
    setState(() => _model.selected = item.id);
    _say(_lineFor(item), hold: const Duration(seconds: 4));
  }

  String _lineFor(VillageItem item) {
    final missing = _custo(item) - _stars;
    if (_custo(item) == 0) {
      return tr(
        'Essa é por minha conta! Toque em Construir e monte a obra de '
        '{item}.',
        {'item': item.nameInline},
      );
    }
    return missing > 0
        ? trN(
            missing,
            'Faltam {n} estrela para {item}. Bora jogar?',
            'Faltam {n} estrelas para {item}. Bora jogar?',
            {'item': item.nameInline},
          )
        : tr(
            'Já dá para construir {item}! Toque em '
            'Construir e monte a obra.',
            {'item': item.nameInline},
          );
  }

  int get _stars => widget.services.store.stars;

  String _idleLine() {
    final next = _selected ?? Village.suggestion(_built);
    if (next == null) return tr('A vila ficou linda! Obrigado, construtor!');
    if (_built.isEmpty && ModoVila.ativo) {
      return tr(
        'Oi, eu sou o Capi! Bora construir a minha vila? Cada coisa nasce '
        'de uma obra: encaixe as peças no desenho. A primeira é por minha '
        'conta!',
      );
    }
    if (_comeco && _built.length >= ModoVila.gratis) {
      return tr(
        'A vila já tem cara de lar! As próximas obras custam estrelas: '
        'bora ganhar nas fases?',
      );
    }
    if (_built.isEmpty) {
      return tr(
        'Bem-vindo à minha ilha! Escolha no mercado o que a gente '
        'constrói primeiro.',
      );
    }
    return _lineFor(next);
  }

  /// Shows [line] for a while, then goes back to the idle line.
  void _say(String line, {Duration hold = const Duration(seconds: 3)}) {
    _lineTimer?.cancel();
    setState(() => _line = line);
    _lineTimer = Timer(hold, () {
      if (mounted) setState(() => _line = _idleLine());
    });
  }

  Future<void> _build(VillageItem item) async {
    final store = widget.services.store;
    final custo = _custo(item);
    if (_model.building != null || store.stars < custo) return;
    // First the obra: the item's drawing, filled with pieces. The stars
    // are only spent once it is done.
    widget.services.feedback.click();
    final done = await Navigator.of(context).push<bool>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, _, _) =>
            ObraScreen(services: widget.services, item: item),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
    if (done != true || !mounted) {
      if (mounted) setState(() => _line = _idleLine());
      return;
    }
    if (!await store.spendStars(custo)) return;
    await store.addVillageItem(item.id);
    if (!mounted) return;
    // Let the obra fade out first, so the drop is seen from the top.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    final started = _dropStart = Completer<void>();
    _model
      ..built = _built.toSet()
      ..selected = Village.suggestion(_built)?.id
      ..building = item.id
      ..buildStart = double.infinity;
    await started.future;
    if (!mounted) return;
    const cheers = [
      'Ficou lindo!',
      'Uhul! A vila tá crescendo!',
      'Que obra caprichada!',
      'Valeu, parceiro de obra!',
    ];
    final cheer = tr(cheers[_rng.nextInt(cheers.length)]);
    final now = tr('Agora a vila tem: {item}.', {'item': item.nameInline});
    _say('$cheer $now', hold: const Duration(milliseconds: 5000));
    // It lands with a thud, then the fanfare.
    await Future<void>.delayed(const Duration(milliseconds: 560));
    widget.services.feedback.place();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    widget.services.feedback.win();
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() => _model.building = null);
    // A new item in the village: a good moment for the store's rating.
    unawaited(Avaliacao.talvezPedirNaVila(store));
  }

  void _tap(Offset at, Size size) {
    final id = VillageLayout(size).hit(at, _model, _clock.value);
    if (id == null) return;
    _model.pokes[id] = _clock.value;
    widget.services.feedback.pick();
    if (_model.building != null) return;
    if (id == CasaDoCapi.casinha && CasaDoCapi.aberta(DateTime.now())) {
      unawaited(_entrarNaCasa());
      return;
    }
    _say(
      tr(
        id == 'capi'
            ? _capiLines[_rng.nextInt(_capiLines.length)]
            : id.startsWith('pup')
            ? _pupLines[_rng.nextInt(_pupLines.length)]
            : _remarks[id] ?? '',
      ),
    );
  }

  /// The little house's door: the Casa do Capi, open at Christmas.
  Future<void> _entrarNaCasa() async {
    final jogar = await abrirCasa(context, widget.services);
    if (!mounted) return;
    if (kTestBridge) TestBridge.instance.screen = 'village';
    if (jogar == true) return _jogar();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final next = _selected;
    final left = Village.toBuild(_built);
    return Scaffold(
      body: DecoratedBox(
        decoration: backgroundGradient,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                child: Row(
                  children: [
                    if (_comeco)
                      const SizedBox(width: 48)
                    else
                      RoundIconButton(
                        icon: Icons.arrow_back_rounded,
                        label: tr('Voltar'),
                        onTap: () => Navigator.of(context).pop(false),
                      ),
                    Expanded(
                      child: Center(
                        child: OutlinedTitle(tr('Vila do Capi'), size: 28),
                      ),
                    ),
                    StarCount(stars: _stars),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      children: [
                        Positioned.fill(child: _scene()),
                        Positioned(
                          left: 10,
                          right: 10,
                          top: 10,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: menuMaxWidth,
                              ),
                              child: _Bubble(text: _line),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: menuMaxWidth),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                    child: left.isEmpty ? _done() : _mercado(left, next),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scene() => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      return Semantics(
        label: tr('Ilha do Capi com {n} de {total} construções', {
          'n': _built.length,
          'total': Village.items.length,
        }),
        excludeSemantics: true,
        // Pinch to zoom in on the island and look around.
        child: InteractiveViewer(
          maxScale: 2.5,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _tap(d.localPosition, size),
            child: RepaintBoundary(
              child: CustomPaint(
                size: size,
                painter: VillagePainter(
                  clock: _clock,
                  model: _model,
                  cache: _cache,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  /// The village market: everything left to build, cheapest first. The
  /// player picks one (its spot glows on the island), then builds it.
  Widget _mercado(List<VillageItem> left, VillageItem? sel) {
    final canBuild = sel != null && _stars >= _custo(sel);
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: Palette.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Palette.panelEdge, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.storefront_rounded,
                color: Palette.accent,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(tr('Mercado da vila'), style: displayText(17)),
              const Spacer(),
              Text(
                tr('{n} de {total} prontos', {
                  'n': _built.length,
                  'total': Village.items.length,
                }),
                style: bodyText(13, color: Palette.textDim),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 118,
            // Only a dozen items: all built, so each can be found and read.
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (i, item) in left.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    _ItemCard(
                      item: item,
                      custo: _custo(item),
                      selected: item.id == sel?.id,
                      affordable: _stars >= _custo(item),
                      onTap: () => _select(item),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (sel == null)
            Text(
              tr('Toque num item para escolher o que construir.'),
              style: bodyText(14, color: Palette.textDim),
            )
          else if (canBuild)
            ChunkyButton(
              label: _custo(sel) == 0
                  ? tr('Construir · grátis')
                  : tr('Construir · {n} ★', {'n': _custo(sel)}),
              semanticLabel: tr('Construir {item}', {'item': sel.name}),
              icon: Icons.construction_rounded,
              color: Palette.good,
              textColor: const Color(0xFF0B3B16),
              onTap: _model.building == null ? () => _build(sel) : null,
            )
          else ...[
            ChunkyButton(
              label: tr('Faltam {n} ★ · Jogar', {'n': _custo(sel) - _stars}),
              semanticLabel: tr('Jogar'),
              icon: Icons.play_arrow_rounded,
              onTap: _jogar,
            ),
            if (!_comeco)
              if (_pacotePara(_custo(sel) - _stars) case final pacote?)
                _completar(pacote),
          ],
        ],
      ),
    );
  }

  /// The smallest star pack that covers [faltam], when the shop is open.
  Produto? _pacotePara(int faltam) {
    if (!widget.services.loja.disponivel) return null;
    for (final p in const [
      Produto.estrelas150,
      Produto.estrelas400,
      Produto.estrelas1000,
    ]) {
      if (p.estrelas >= faltam) return p;
    }
    return null;
  }

  bool _comprando = false;

  /// Below "Jogar": the stars that are missing, bought at once.
  Widget _completar(Produto pacote) {
    final preco = widget.services.loja.preco(pacote);
    final rotulo = tr('Ou complete agora: {n} ★ por {preco}', {
      'n': formatInt(pacote.estrelas),
      'preco': preco,
    });
    return Semantics(
      button: true,
      label: rotulo,
      excludeSemantics: true,
      onTap: _comprando ? null : () => _comprarPacote(pacote),
      child: TextButton.icon(
        onPressed: _comprando ? null : () => _comprarPacote(pacote),
        icon: const Icon(Icons.star_rounded, color: Palette.accent, size: 18),
        label: Text(
          _comprando ? tr('Abrindo…') : rotulo,
          style: bodyText(13, color: Palette.accent, weight: 700),
        ),
      ),
    );
  }

  Future<void> _comprarPacote(Produto pacote) async {
    widget.services.feedback.click();
    Analytics.event('oferta', {'tipo': 'vila', 'produto': pacote.id});
    setState(() => _comprando = true);
    final r = await widget.services.loja.comprar(pacote);
    if (!mounted) return;
    setState(() => _comprando = false);
    if (r == ResultadoCompra.ok) {
      widget.services.feedback.praise(3);
      _say(tr('Oba! Agora dá para construir.'));
    } else if (r == ResultadoCompra.pendente) {
      _say(
        tr('Pagamento pendente. Assim que for aprovado, entregamos na hora.'),
      );
    } else if (r != ResultadoCompra.cancelada) {
      // Never a silent tap: the store did not answer or the purchase failed.
      _say(tr('Não deu para comprar agora. Tente de novo mais tarde.'));
    }
  }

  Widget _done() => CardPanel(
    child: Text(
      tr('Vila completa! Novas áreas chegam em breve.'),
      textAlign: TextAlign.center,
      style: displayText(18, color: Palette.accent),
    ),
  );
}

/// Capi's line over the scene.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 220),
    transitionBuilder: (child, anim) => ScaleTransition(
      scale: Tween(
        begin: 0.85,
        end: 1.0,
      ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
      child: FadeTransition(opacity: anim, child: child),
    ),
    child: Container(
      key: ValueKey(text),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: bodyText(15, color: const Color(0xFF2A1458), weight: 600),
      ),
    ),
  );
}

/// One item in the village market: its picture, name and price.
class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.custo,
    required this.selected,
    required this.affordable,
    required this.onTap,
  });

  final VillageItem item;
  final int custo;
  final bool selected;
  final bool affordable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: custo == 0
        ? tr('{item}, grátis', {'item': item.name})
        : tr('{item}, {n} estrelas', {'item': item.name, 'n': custo}),
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 96,
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
        decoration: BoxDecoration(
          color: selected
              ? Palette.accent.withValues(alpha: 0.18)
              : const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Palette.accent : const Color(0x33FFFFFF),
            width: selected ? 2.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(child: VillageItemIcon(item: item, size: 56)),
            const SizedBox(height: 2),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bodyText(12, color: Palette.text, weight: 700),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.star_rounded,
                  size: 15,
                  color: affordable ? Palette.accent : Palette.textDim,
                ),
                const SizedBox(width: 2),
                Text(
                  custo == 0 ? tr('Grátis') : '$custo',
                  style: displayText(
                    14,
                    color: affordable ? Palette.accent : Palette.textDim,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
