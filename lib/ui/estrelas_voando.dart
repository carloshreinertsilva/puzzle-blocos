import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../main.dart';
import 'palette.dart';
import 'typography.dart';

/// Where a widget is on the screen: what the stars fly out of.
Rect retanguloDe(BuildContext context) {
  final caixa = context.findRenderObject();
  if (caixa is! RenderBox || !caixa.hasSize) return Rect.zero;
  return caixa.localToGlobal(Offset.zero) & caixa.size;
}

/// The game's star, gold with a brown outline like the tools' art.
abstract final class EstrelaArte {
  /// A star of radius 1 around the origin.
  static final Path _forma = () {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? 0.86 : 0.44;
      final a = -pi / 2 + i * pi / 5;
      final ponto = Offset(cos(a) * r, sin(a) * r);
      i == 0 ? p.moveTo(ponto.dx, ponto.dy) : p.lineTo(ponto.dx, ponto.dy);
    }
    return p..close();
  }();

  static Paint _traco(Color cor, double largura) => Paint()
    ..color = cor
    ..style = PaintingStyle.stroke
    ..strokeWidth = largura
    ..strokeJoin = StrokeJoin.round;

  static final _contorno = _traco(const Color(0xFF7A4A00), 0.36);
  static final _borda = _traco(Palette.accent, 0.16);
  static final _miolo = Paint()..color = Palette.accent;
  static final _brilho = Paint()..color = const Color(0xFFFFE9A8);

  static void desenhar(
    Canvas canvas,
    Offset centro,
    double raio, [
    double giro = 0,
  ]) {
    canvas
      ..save()
      ..translate(centro.dx, centro.dy)
      ..rotate(giro)
      ..scale(raio)
      ..drawPath(_forma, _contorno)
      ..drawPath(_forma, _borda)
      ..drawPath(_forma, _miolo)
      ..translate(-0.06, -0.1)
      ..scale(0.5)
      ..drawPath(_forma, _brilho)
      ..restore();
  }
}

/// A pile of stars: the more it stands for, the bigger the pile.
class PilhaEstrelas extends StatelessWidget {
  const PilhaEstrelas({super.key, required this.quantidade, this.size = 48});
  final int quantidade;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _Pilha(quantidade));
}

class _Pilha extends CustomPainter {
  const _Pilha(this.quantidade);
  final int quantidade;

  /// Center, radius and turn of each star, in a square of side 1.
  static const _uma = [(0.5, 0.52, 0.44, 0.0)];
  static const _tres = [
    (0.27, 0.66, 0.26, -0.25),
    (0.73, 0.66, 0.26, 0.25),
    (0.5, 0.4, 0.34, 0.0),
  ];
  static const _cinco = [
    (0.3, 0.3, 0.22, -0.3),
    (0.7, 0.3, 0.22, 0.3),
    (0.21, 0.7, 0.24, -0.2),
    (0.79, 0.7, 0.24, 0.2),
    (0.5, 0.54, 0.35, 0.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final estrelas = quantidade < 5
        ? _uma
        : quantidade < 15
        ? _tres
        : _cinco;
    for (final (x, y, r, giro) in estrelas) {
      EstrelaArte.desenhar(
        canvas,
        Offset(x * size.width, y * size.height),
        r * size.width,
        giro,
      );
    }
  }

  @override
  bool shouldRepaint(_Pilha old) => old.quantidade != quantidade;
}

/// A number that counts up (or down) to its new value instead of jumping.
class NumeroVivo extends StatelessWidget {
  const NumeroVivo(this.valor, {super.key, required this.style});
  final int valor;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: valor.toDouble()),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => Text(formatInt(v.round()), style: style),
  );
}

/// The player's stars at the top of a screen that gives some: they fly out
/// of the button ([receber]) and the number goes up as each one lands.
/// The store already has them: only what is shown waits.
class SaldoEstrelas extends StatefulWidget {
  const SaldoEstrelas({super.key, required this.services});
  final AppServices services;

  @override
  State<SaldoEstrelas> createState() => SaldoEstrelasState();
}

class SaldoEstrelasState extends State<SaldoEstrelas>
    with SingleTickerProviderStateMixin {
  /// How many fly: fewer would hardly be seen, more would be a blur. The
  /// number only ever goes up by what was given.
  static const _minimoVoando = 6, _maximoVoando = 12;

  /// Stars in the store that have not landed here yet.
  int _aCaminho = 0;
  final _alvo = GlobalKey();

  late final AnimationController _pulo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );

  @override
  void dispose() {
    _pulo.dispose();
    super.dispose();
  }

  /// Keeps [n] stars just given out of the number, until [lancar].
  void segurar(int n) => setState(() => _aCaminho += n);

  /// [n] stars just given fly here from [origem].
  void receber(int n, Rect origem) {
    if (n <= 0) return;
    segurar(n);
    lancar(n, origem);
  }

  /// The [n] stars held by [segurar] fly here from [origem].
  void lancar(int n, Rect origem) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (n <= 0) return;
    if (overlay == null || widget.services.store.reduzirEfeitos) {
      _chegou(n);
      return;
    }
    final voando = n.clamp(_minimoVoando, _maximoVoando);
    var nota = 0;
    late final OverlayEntry voo;
    voo = OverlayEntry(
      builder: (_) => _Voo(
        origem: origem,
        alvo: _alvo,
        quantas: voando,
        aoChegar: (i) {
          if (!mounted) return;
          _chegou((n * (i + 1) ~/ voando) - (n * i ~/ voando));
          final nova = 1 + i * 5 ~/ voando;
          if (nova != nota) widget.services.feedback.estrela(nota = nova);
        },
        aoFim: () {
          if (voo.mounted) voo.remove();
        },
      ),
    );
    overlay.insert(voo);
  }

  void _chegou(int n) {
    setState(() => _aCaminho = max(0, _aCaminho - n));
    _pulo.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.services.store.stars;
    return Semantics(
      container: true,
      label: trN(total, '{n} estrela', '{n} estrelas'),
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _pulo,
        builder: (context, child) => Transform.scale(
          scale: 1 + 0.14 * sin(pi * _pulo.value),
          child: child,
        ),
        child: Container(
          height: 40,
          padding: const EdgeInsets.fromLTRB(8, 0, 14, 0),
          decoration: BoxDecoration(
            color: const Color(0x33FFC94D),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Palette.accent, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PilhaEstrelas(key: _alvo, quantidade: 1, size: 26),
              const SizedBox(width: 6),
              Text(
                formatInt(max(0, total - _aCaminho)),
                style: displayText(20, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The stars in the air: they burst out of the button, then each one
/// curves up to the balance. One painter, one controller.
class _Voo extends StatefulWidget {
  const _Voo({
    required this.origem,
    required this.alvo,
    required this.quantas,
    required this.aoChegar,
    required this.aoFim,
  });
  final Rect origem;
  final GlobalKey alvo;
  final int quantas;
  final void Function(int) aoChegar;
  final VoidCallback aoFim;

  @override
  State<_Voo> createState() => _VooState();
}

class _VooState extends State<_Voo> with SingleTickerProviderStateMixin {
  static const _cada = 680, _intervalo = 55;

  late final int _total = _cada + _intervalo * (widget.quantas - 1);
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _total),
  );
  late final List<(Offset, Offset)> _saidas;
  Offset _destino = Offset.zero;
  int _chegaram = 0;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    final centro = widget.origem.center;
    _destino = centro;
    _saidas = [
      for (var i = 0; i < widget.quantas; i++)
        (
          centro +
              Offset(
                (rng.nextDouble() - 0.5) * widget.origem.width * 0.6,
                (rng.nextDouble() - 0.5) * widget.origem.height * 0.4,
              ),
          // Where the curve bends: sideways and a little down first.
          centro +
              Offset(
                (i.isEven ? -1 : 1) * (40 + rng.nextDouble() * 90),
                30 + rng.nextDouble() * 50,
              ),
        ),
    ];
    _c
      ..addListener(_andou)
      ..forward().whenComplete(widget.aoFim);
  }

  /// How far along star [i] is (0 to 1).
  double _de(int i) =>
      ((_c.value * _total - i * _intervalo) / _cada).clamp(0.0, 1.0);

  void _andou() {
    while (_chegaram < widget.quantas &&
        (_c.isCompleted || _de(_chegaram) >= 1)) {
      widget.aoChegar(_chegaram++);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(child: CustomPaint(painter: _VooPainter(this))),
      ),
    ),
  );
}

class _VooPainter extends CustomPainter {
  _VooPainter(this.voo) : super(repaint: voo._c);
  final _VooState voo;

  @override
  void paint(Canvas canvas, Size size) {
    if (voo.widget.alvo.currentContext case final alvo? when alvo.mounted) {
      voo._destino = retanguloDe(alvo).center;
    }
    for (var i = 0; i < voo.widget.quantas; i++) {
      final t = voo._de(i);
      if (t <= 0 || t >= 1) continue;
      final (de, curva) = voo._saidas[i];
      // Slow out of the button, fast into the balance.
      final k = Curves.easeInOutSine.transform(t);
      final p =
          de * ((1 - k) * (1 - k)) +
          curva * (2 * k * (1 - k)) +
          voo._destino * (k * k);
      final raio = 15 * (t < 0.25 ? 0.4 + t * 3.2 : 1.2 - (t - 0.25) * 0.5);
      EstrelaArte.desenhar(canvas, p, raio, (1 - t) * (i.isEven ? 3 : -3));
    }
  }

  @override
  bool shouldRepaint(_VooPainter old) => old.voo != voo;
}
