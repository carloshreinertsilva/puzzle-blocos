import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../core/casa.dart';
import '../core/presentes.dart';
import '../core/wardrobe.dart';
import '../l10n/idioma.dart';
import '../main.dart';
import '../services/analytics.dart';
import '../testing/test_bridge.dart';
import '../ui/capi.dart';
import '../ui/capi_arte.dart';
import '../ui/palette.dart';
import '../ui/premio.dart';
import '../ui/typography.dart';
import '../ui/widgets.dart';
import 'presente_dialog.dart';

/// The size of the room's painting (tool/casa_arte.py): every place below
/// and in core/casa.dart is measured on it.
const _sala = Size(1080, 1920);
const _pasta = 'assets/casa';

/// Where the complete tree goes (casa_arte.py prints it).
const _completa = Rect.fromLTRB(240, 424, 847, 1271);
const _estrela = Rect.fromLTWH(476, 462, 130, 124);

/// Under the painting, and around it where it ends.
const _escuro = Color(0xFF17102E);

/// Opens the Casa do Capi. True when the player wants to go and play.
Future<bool?> abrirCasa(BuildContext context, AppServices services) {
  Analytics.event('screen_open', {'screen': 'casa'});
  return Navigator.of(context).push<bool>(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, _, _) => CasaScreen(services: services),
      transitionsBuilder: (_, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
    ),
  );
}

/// The inside of the village's little house, with the Christmas tree to
/// decorate (core/casa.dart). Pops with `true` to go and play.
class CasaScreen extends StatefulWidget {
  const CasaScreen({super.key, required this.services});
  final AppServices services;

  @override
  State<CasaScreen> createState() => _CasaScreenState();
}

class _CasaScreenState extends State<CasaScreen> with TickerProviderStateMixin {
  late final _store = widget.services.store;

  /// The fire, the snow and the lights.
  late final _vida = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  /// The ornament just hung, dropping into place.
  late final _pendurar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );

  /// The complete tree lighting up.
  late final _acender = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  String? _fala;
  Timer? _falaTimer;
  bool _ocupado = false;

  DateTime get _agora => DateTime.now();

  @override
  void initState() {
    super.initState();
    if (!_store.reduzirEfeitos) _vida.repeat();
    if (CasaDoCapi.completa(_store, _agora)) _acender.value = 1;
    if (kTestBridge) TestBridge.instance.screen = 'casa';
    WidgetsBinding.instance.addPostFrameCallback((_) => _receber());
  }

  @override
  void dispose() {
    if (kTestBridge && TestBridge.instance.screen == 'casa') {
      TestBridge.instance.screen = 'home';
    }
    _falaTimer?.cancel();
    _vida.dispose();
    _pendurar.dispose();
    _acender.dispose();
    super.dispose();
  }

  String get _chapeuVisto => 'casa_chapeu_${CasaDoCapi.temporada(_agora)}';

  /// The first time: the little house is a gift, or its stars come back.
  Future<void> _receber() async {
    final r = await CasaDoCapi.entrar(_store);
    if (!mounted) return;
    setState(() {});
    switch (r) {
      case BoasVindas.ganhou:
        mostrarPremio(
          context,
          tr('A casinha da vila é sua, de presente!'),
          icon: Icons.cottage_rounded,
        );
      case BoasVindas.devolvida:
        mostrarPremio(
          context,
          tr('A casinha virou presente: {n} ★ de volta!', {
            'n': CasaDoCapi.devolucao,
          }),
          icon: Icons.star_rounded,
        );
      case null:
        break;
    }
    final completa = CasaDoCapi.completa(_store, _agora);
    if (r != null) {
      // After the card about the little house.
      await Future<void>.delayed(const Duration(milliseconds: 2800));
      if (!mounted) return;
      // Already decorating: the invitation comes too late.
      if (!completa && CasaDoCapi.pendurados(_store, _agora) > 0) return;
    }
    _dizer(
      r != null
          ? tr('Que bom que você veio! Vamos enfeitar a árvore?')
          : completa
          ? tr('Nossa árvore ficou linda!')
          : tr('Oi! Entra, está quentinho aqui.'),
    );
    // The star (the last thing missing) came with a match, out there.
    if (completa && !_store.hasSeen(_chapeuVisto)) await _mostrarChapeu();
  }

  void _dizer(String fala) {
    _falaTimer?.cancel();
    setState(() => _fala = fala);
    _falaTimer = Timer(const Duration(milliseconds: 3800), () {
      if (mounted) setState(() => _fala = null);
    });
  }

  Future<void> _pendurarEnfeite() async {
    if (_ocupado) return;
    _ocupado = true;
    final ok = await CasaDoCapi.pendurar(_store, _agora);
    _ocupado = false;
    if (!mounted || !ok) return;
    widget.services.feedback.place();
    setState(() {});
    unawaited(_pendurar.forward(from: 0));
    if (CasaDoCapi.completa(_store, _agora)) return _festa();
    widget.services.feedback.praise(1);
    const falas = [
      'Ficou lindo aí!',
      'Que capricho!',
      'A árvore está ganhando vida!',
      'Esse combinou demais!',
    ];
    _dizer(tr(falas[CasaDoCapi.pendurados(_store, _agora) % falas.length]));
  }

  /// The last thing the tree was missing: the lights go on and the hat is
  /// the player's.
  Future<void> _festa() async {
    _ocupado = true;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    widget.services.feedback.win();
    await _acender.forward(from: 0);
    _ocupado = false;
    if (mounted) await _mostrarChapeu();
  }

  Future<void> _mostrarChapeu() async {
    await _store.markSeen(_chapeuVisto);
    if (!mounted) return;
    final chapeu = Wardrobe.byId(CasaDoCapi.roupa)!;
    final vestir = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: CardPanel(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(child: OutlinedTitle(tr('Árvore completa!'))),
                  const SizedBox(height: 60),
                  Capi(
                    size: 140,
                    mood: CapiMood.cheer,
                    look: CapiLook.of(_store).wearing(chapeu),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr('{item} é seu!', {'item': chapeu.label}),
                    textAlign: TextAlign.center,
                    style: displayText(20, color: Palette.accent),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'E tem um presentinho na árvore por dia até 6 de '
                      'janeiro.',
                    ),
                    textAlign: TextAlign.center,
                    style: bodyText(14, color: Palette.textDim),
                  ),
                  const SizedBox(height: 14),
                  ChunkyButton(
                    label: tr('Vestir agora'),
                    icon: Icons.checkroom_rounded,
                    onTap: () => Navigator.of(ctx).pop(true),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text(tr('Depois'), style: bodyText(15)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (vestir == true) await Wardrobe.equip(_store, chapeu);
    if (mounted) setState(() {});
  }

  Future<void> _presenteDaArvore() async {
    final p = await CasaDoCapi.pegarPresente(_store, _agora);
    if (p == null || !mounted) return;
    widget.services.feedback.praise(3);
    mostrarPremio(context, '+ ${p.texto}');
    setState(() {});
  }

  /// The gifts under the tree: the daily one and Christmas's.
  Future<void> _presentes() async {
    widget.services.feedback.pick();
    if (CasaDoCapi.presenteDisponivel(_store, _agora)) {
      return _presenteDaArvore();
    }
    if (!Presentes.disponivel(_store, _agora)) {
      return _dizer(tr('Os de hoje você já abriu. Amanhã tem mais!'));
    }
    await showPresente(context, widget.services);
    if (mounted) setState(() {});
  }

  Future<void> _salvar() async {
    if (_ocupado) return;
    _ocupado = true;
    // Where there are no videos the rescue is on the house.
    final ads = widget.services.ads;
    final ok =
        !ads.hasVideoAds ||
        await ads.rewarded(context, RewardPlacement.casaSequencia);
    final salvou = ok && await CasaDoCapi.salvar(_store, _agora);
    _ocupado = false;
    if (!mounted) return;
    setState(() {});
    if (!salvou) return;
    widget.services.feedback.praise(3);
    mostrarPremio(context, tr('Sequência salva!'), icon: Icons.star_rounded);
    if (CasaDoCapi.completa(_store, _agora)) await _festa();
  }

  void _jogar() => Navigator.of(context).pop(true);

  void _cumprimentar() {
    widget.services.feedback.pick();
    const falas = [
      'Adoro o cheirinho de pinheiro!',
      'Quer um chocolate quente?',
      'Uma partida por dia acende a Estrela de Natal.',
      'Os presentes ficam embaixo da árvore. Toque neles!',
    ];
    _dizer(tr(falas[Random().nextInt(falas.length)]));
  }

  // --- Screen ---

  @override
  Widget build(BuildContext context) {
    final margem = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: _escuro,
      body: Stack(
        children: [
          // The panel is as tall as what it says; the room gets the rest.
          Positioned.fill(
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, box) => _cena(box.biggest, margem.top + 56),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: menuMaxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      12,
                      0,
                      12,
                      max(12, margem.bottom),
                    ),
                    child: _painel(),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                child: Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      label: tr('Voltar'),
                      onTap: () => Navigator.of(context).pop(false),
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: OutlinedTitle(tr('Casa do Capi'), size: 28),
                      ),
                    ),
                    StarCount(stars: _store.stars),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The room, framed so that the whole tree, Capi and the gifts show
  /// between the title (down to [topo]) and the panel, on any screen.
  Widget _cena(Size area, double topo) {
    const alto = 455.0, baixo = 1530.0;
    final util = max(80.0, area.height - topo);
    var k = min(area.width / _sala.width, util / (baixo - alto));
    // A phone is never left with thin bars on the sides, nor a tall one
    // with a bar under the room.
    if (k * _sala.width > area.width * 0.8) k = area.width / _sala.width;
    if (area.width < 600) k = max(k, area.height / _sala.height);
    final w = _sala.width * k, h = _sala.height * k;
    final cabe = (baixo - alto) * k <= util;
    // With no room for everything, the floor matters more than the top.
    final double y =
        (cabe
                ? topo + (util - (baixo - alto) * k) / 2 - alto * k
                : area.height - baixo * k)
            .clamp(min(area.height - h, 0.0), 0.0);
    final x = (area.width - w) / 2;
    Rect noLugar(Rect r) =>
        Rect.fromLTWH(x + r.left * k, y + r.top * k, r.width * k, r.height * k);
    final agora = _agora;
    final n = CasaDoCapi.pendurados(_store, agora);
    final filhotes = min(2, _store.pupsSaved);
    return ClipRect(
      child: Stack(
        children: [
          // On a wide screen, the same room goes on in the dark.
          if (w < area.width - 1)
            Positioned.fill(
              child: Image.asset(
                '$_pasta/sala.webp',
                fit: BoxFit.cover,
                color: _escuro.withValues(alpha: 0.8),
                colorBlendMode: BlendMode.srcATop,
                excludeFromSemantics: true,
              ),
            ),
          Positioned.fromRect(
            rect: noLugar(Offset.zero & _sala),
            child: _imagem('sala', BoxFit.fill),
          ),
          for (var i = 0; i < n; i++) _enfeite(i, i == n - 1, noLugar, k),
          if (CasaDoCapi.temEstrela(_store, agora))
            Positioned.fromRect(
              rect: noLugar(_estrela),
              child: _imagem('estrela'),
            ),
          Positioned.fromRect(
            rect: noLugar(_completa),
            child: FadeTransition(
              opacity: _acender,
              child: _imagem('completa', BoxFit.fill),
            ),
          ),
          Positioned.fromRect(
            rect: noLugar(Offset.zero & _sala),
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _Vida(_vida, _acender)),
              ),
            ),
          ),
          for (var i = 0; i < filhotes; i++)
            Positioned.fromRect(
              rect: noLugar(
                i == 0
                    ? const Rect.fromLTWH(850, 1345, 160, 180)
                    : const Rect.fromLTWH(660, 1395, 140, 155),
              ),
              child: CustomPaint(painter: _Filhote()),
            ),
          Positioned.fromRect(
            rect: noLugar(const Rect.fromLTRB(570, 1190, 900, 1500)),
            child: Semantics(
              button: true,
              label: tr('Presentes embaixo da árvore'),
              onTap: _presentes,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: _presentes,
              ),
            ),
          ),
          Positioned(
            left: x + 10 * k,
            bottom: area.height - (y + 1515 * k),
            child: Semantics(
              button: true,
              label: 'Capi',
              excludeSemantics: true,
              onTap: _cumprimentar,
              child: GestureDetector(
                onTap: _cumprimentar,
                child: Capi(
                  size: 400 * k,
                  mood: CasaDoCapi.completa(_store, agora)
                      ? CapiMood.cheer
                      : CapiMood.happy,
                  look: CapiLook.of(_store),
                ),
              ),
            ),
          ),
          // Into the panel, without a hard line.
          const Positioned(
            left: 0,
            right: 0,
            bottom: -1,
            height: 40,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x0017102E), _escuro],
                  ),
                ),
              ),
            ),
          ),
          if (_fala case final fala?) _balao(fala, area, x, y, k),
        ],
      ),
    );
  }

  Widget _imagem(String nome, [BoxFit fit = BoxFit.contain]) => Image.asset(
    '$_pasta/$nome.webp',
    fit: fit,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );

  /// What Capi says, beside him and under the tree: never over the
  /// ornament just hung.
  Widget _balao(String fala, Size area, double x, double y, double k) {
    final left = x + 335 * k;
    return Positioned(
      left: left,
      top: y + 1245 * k,
      child: IgnorePointer(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 13),
              child: CustomPaint(
                size: const Size(8, 12),
                painter: _PontaBalao(),
              ),
            ),
            Container(
              key: const ValueKey('casa_fala'),
              constraints: BoxConstraints(
                maxWidth: min(230, area.width - left - 18),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                fala,
                style: bodyText(14, color: const Color(0xFF2A1458)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _enfeite(int i, bool ultimo, Rect Function(Rect) noLugar, double k) {
    final e = CasaDoCapi.enfeites[i];
    final imagem = _imagem('enfeite_${e.arte}');
    return Positioned.fromRect(
      key: ValueKey('casa_enfeite_$i'),
      rect: noLugar(Rect.fromCenter(center: e.lugar, width: 72, height: 72)),
      child: !ultimo
          ? imagem
          : AnimatedBuilder(
              animation: _pendurar,
              builder: (_, child) {
                final falta = 1 - Curves.bounceOut.transform(_pendurar.value);
                return Transform.translate(
                  offset: Offset(0, -160 * k * falta),
                  child: Transform.scale(scale: 1 + 0.7 * falta, child: child),
                );
              },
              child: imagem,
            ),
    );
  }

  // --- The panel ---

  Widget _painel() {
    final agora = _agora;
    final seq = CasaDoCapi.sequencia(_store, agora);
    final tem = CasaDoCapi.temEstrela(_store, agora);
    final salvar = CasaDoCapi.paraSalvar(_store, agora);
    final video = widget.services.ads.hasVideoAds;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: Palette.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Palette.panelEdge, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(tr('Estrela de Natal'), style: displayText(17)),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    tem
                        ? tr('Conquistada!')
                        : tr('{n} de 7 dias seguidos', {'n': seq}),
                    style: bodyText(13, color: Palette.textDim),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (var d = 1; d <= CasaDoCapi.diasDaEstrela; d++)
                Expanded(child: _dia(d, d <= seq)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _recado(agora, seq, salvar, tem),
            textAlign: TextAlign.center,
            style: bodyText(13),
          ),
          if (salvar > 0)
            TextButton.icon(
              onPressed: _salvar,
              icon: Icon(
                video ? Icons.play_circle_rounded : Icons.favorite_rounded,
                color: Palette.accent,
              ),
              label: Text(
                video
                    ? tr('Ver vídeo e salvar a sequência')
                    : tr('Salvar a sequência'),
                style: bodyText(15, color: Palette.accent, weight: 700),
              ),
            ),
          const Divider(color: Color(0x22FFFFFF), height: 14),
          ..._enfeites(agora),
        ],
      ),
    );
  }

  Widget _dia(int d, bool aceso) => Semantics(
    label: aceso ? tr('Dia {n}, aceso', {'n': d}) : tr('Dia {n}', {'n': d}),
    excludeSemantics: true,
    child: Column(
      children: [
        Icon(
          aceso ? Icons.star_rounded : Icons.star_border_rounded,
          size: 28,
          color: aceso ? Palette.accent : const Color(0xFF8F8BD4),
          shadows: aceso
              ? const [Shadow(color: Color(0xAAFFC94D), blurRadius: 10)]
              : null,
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            tr('Dia {n}', {'n': d}),
            style: bodyText(12, color: aceso ? Palette.text : Palette.textDim),
          ),
        ),
      ],
    ),
  );

  String _recado(DateTime agora, int seq, int salvar, bool tem) {
    if (tem) return tr('A estrela é sua! Ela brilha no topo da árvore.');
    if (salvar > 0) {
      return tr('Faltou um dia! Salve os seus {n} dias, uma vez só.', {
        'n': salvar,
      });
    }
    if (!CasaDoCapi.daTempo(_store, agora)) {
      return tr(
        'A estrela fica para o próximo Natal. Os enfeites continuam aqui!',
      );
    }
    if (CasaDoCapi.hojeConta(_store, agora)) {
      return tr('Hoje já valeu! Volte amanhã para o dia {n}.', {'n': seq + 1});
    }
    return tr('Termine uma partida hoje para acender o dia {n}.', {
      'n': seq + 1,
    });
  }

  List<Widget> _enfeites(DateTime agora) {
    final proximo = CasaDoCapi.proximo(_store, agora);
    final hoje = CasaDoCapi.restamHoje(_store, agora);
    final completa = CasaDoCapi.completa(_store, agora);
    final falta = proximo == null ? 0 : proximo.preco - _store.stars;
    final lado = completa
        ? tr('Até 6 de janeiro')
        : proximo == null
        ? null
        : hoje > 0
        ? tr('Hoje: mais {n}', {'n': hoje})
        : tr('Mais enfeites amanhã');
    final total = tr('{n} de {total} enfeites', {
      'n': CasaDoCapi.pendurados(_store, agora),
      'total': CasaDoCapi.enfeites.length,
    });
    // On a short screen the button goes beside the ornament, to leave the
    // height for the tree.
    final baixa = MediaQuery.sizeOf(context).height < 720;
    final linha = [
      if (proximo == null)
        const Icon(Icons.park_rounded, size: 36, color: Palette.good)
      else
        SizedBox.square(
          dimension: 38,
          child: _imagem('enfeite_${proximo.arte}'),
        ),
      const SizedBox(width: 10),
      Expanded(
        flex: baixa ? 2 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              completa
                  ? tr('Árvore completa!')
                  : proximo?.nome ?? tr('Só falta a estrela!'),
              style: displayText(16),
            ),
            Text(
              baixa && proximo != null && hoje == 0 ? lado! : total,
              style: bodyText(13, color: Palette.textDim),
            ),
          ],
        ),
      ),
    ];
    final botao = _botao(agora, proximo, hoje > 0 ? falta : 0);
    if (baixa) {
      return [
        Row(
          children: [
            ...linha,
            const SizedBox(width: 8),
            Expanded(flex: 2, child: botao),
          ],
        ),
      ];
    }
    return [
      Row(
        children: [
          ...linha,
          if (lado != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                lado,
                textAlign: TextAlign.right,
                style: bodyText(13, color: Palette.textDim),
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      botao,
    ];
  }

  /// What to do now: open the day's gift, hang the ornament or go and play
  /// ([falta]: the stars missing for the ornament).
  Widget _botao(DateTime agora, Enfeite? proximo, int falta) {
    if (CasaDoCapi.presenteDisponivel(_store, agora)) {
      return ChunkyButton(
        label: tr('Abrir presente de hoje'),
        icon: Icons.card_giftcard_rounded,
        onTap: _presenteDaArvore,
      );
    }
    if (CasaDoCapi.podePendurar(_store, agora)) {
      return ChunkyButton(
        label: tr('Pendurar · {n} ★', {'n': proximo!.preco}),
        semanticLabel: tr('Pendurar {item}', {'item': proximo.nome}),
        color: Palette.good,
        textColor: const Color(0xFF0B3B16),
        onTap: _pendurarEnfeite,
      );
    }
    return ChunkyButton(
      label: falta > 0 ? tr('Faltam {n} ★ · Jogar', {'n': falta}) : tr('Jogar'),
      semanticLabel: tr('Jogar'),
      icon: falta > 0 ? null : Icons.play_arrow_rounded,
      onTap: _jogar,
    );
  }
}

/// The balloon's tip, pointing left at Capi.
class _PontaBalao extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(size.width + 1, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width + 1, size.height)
      ..close(),
    Paint()..color = Colors.white,
  );

  @override
  bool shouldRepaint(_PontaBalao old) => false;
}

class _Filhote extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => pintarFilhoteArte(canvas, size);
  @override
  bool shouldRepaint(_Filhote old) => false;
}

/// What moves in the room: the fire's light and sparks, the snow outside
/// the window and the lights, on the garland and on the complete tree.
class _Vida extends CustomPainter {
  _Vida(this.t, this.acesa) : super(repaint: t);
  final Animation<double> t;
  final Animation<double> acesa;

  static const _fogo = Offset(62, 1190);
  static const _janela = Offset(930, 850);

  /// The bulbs, on the painting.
  static const _guirlanda = [
    Offset(188, 432),
    Offset(258, 462),
    Offset(310, 435),
    Offset(418, 375),
    Offset(492, 318),
    Offset(600, 345),
    Offset(670, 362),
    Offset(745, 250),
    Offset(815, 220),
    Offset(873, 257),
    Offset(972, 263),
    Offset(1027, 168),
  ];
  static const _luzes = [
    Offset(466, 642),
    Offset(501, 678),
    Offset(573, 703),
    Offset(664, 742),
    Offset(675, 778),
    Offset(380, 866),
    Offset(420, 892),
    Offset(493, 898),
    Offset(568, 884),
    Offset(530, 1016),
    Offset(690, 1022),
    Offset(322, 1078),
    Offset(398, 1163),
    Offset(502, 1173),
    Offset(602, 1160),
    Offset(744, 1074),
  ];

  static double _onda(double t, int voltas, double fase) =>
      0.5 + 0.5 * sin((t * voltas + fase) * 2 * pi);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _sala.width);
    final v = t.value;
    // The fire: never the same light twice in a row.
    final luz =
        0.5 * _onda(v, 19, 0) + 0.3 * _onda(v, 31, 0.3) + 0.2 * _onda(v, 47, 0);
    _brilho(canvas, _fogo, 330, const Color(0xFFFF9A3D), 0.10 + 0.16 * luz);
    _brilho(canvas, _fogo, 120, const Color(0xFFFFD27A), 0.12 + 0.22 * luz);
    for (var i = 0; i < 9; i++) {
      final p = (v * (5 + i % 3) + i / 9) % 1;
      canvas.drawCircle(
        Offset(
          _fogo.dx + (i * 37 % 90) - 45 + 12 * sin((p * 2 + i) * pi),
          _fogo.dy + 30 - 150 * p,
        ),
        3.2 * (1 - p) + 0.8,
        Paint()..color = const Color(0xFFFFB347).withValues(alpha: 1 - p),
      );
    }
    // The snow, seen through the round window only.
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: _janela, radius: 118)),
    );
    final floco = Paint()..color = const Color(0xD9FFFFFF);
    for (var i = 0; i < 26; i++) {
      final p = (v * (1 + i % 3) + i * 0.137) % 1;
      canvas.drawCircle(
        Offset(
          _janela.dx - 118 + (i * 71 % 236) + 8 * sin((p * 3 + i) * pi),
          _janela.dy - 124 + 248 * p,
        ),
        1.6 + (i % 4) * 0.7,
        floco,
      );
    }
    canvas.restore();
    const amarelo = Color(0xFFFFE08A);
    for (final (i, l) in _guirlanda.indexed) {
      _brilho(canvas, l, 30, amarelo, 0.55 * _onda(v, 6, i * 0.31));
    }
    final a = acesa.value;
    if (a == 0) return;
    for (final (i, l) in _luzes.indexed) {
      _brilho(canvas, l, 40, amarelo, a * 0.75 * _onda(v, 7, i * 0.27));
    }
    _brilho(
      canvas,
      _estrela.center,
      150,
      amarelo,
      a * (0.3 + 0.2 * _onda(v, 4, 0)),
    );
  }

  void _brilho(Canvas canvas, Offset c, double r, Color cor, double alfa) =>
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: [
              cor.withValues(alpha: alfa),
              cor.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );

  @override
  bool shouldRepaint(_Vida old) => false;
}
