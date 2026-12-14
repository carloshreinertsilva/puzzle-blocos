import 'dart:math';

import 'package:flutter/material.dart';

import '../core/cenario.dart';
import '../l10n/idioma.dart';
import 'palette.dart';
import 'typography.dart';

// The menu's buttons. Yellow is only for "Jogar"; all the others share one
// dark surface and say their name, with nothing under it: what is going on
// there is a mark (a dot or a word) and the hint read by screen readers.

bool get _natal => Cenarios.atual == Cenario.natal;

Color get _superficie =>
    _natal ? const Color(0xFF17265C) : const Color(0xFF1B2158);
Color get _contorno =>
    _natal ? const Color(0xFF6F93D2) : const Color(0xFF454D99);

/// Snow resting on a button's top edge, round its corners ([raio]). Nothing
/// outside the Christmas look.
class NeveNoBotao extends CustomPainter {
  NeveNoBotao({required this.raio, this.forca = 1, this.semente = 1})
    : natal = _natal;

  final double raio;

  /// Thickness: 1 on the large buttons.
  final double forca;
  final int semente;
  final bool natal;

  @override
  void paint(Canvas canvas, Size size) {
    if (!natal) return;
    final w = size.width, rng = Random(semente);
    // How far down the corners it goes.
    const desce = pi * 0.3;
    final borda = Path();
    if (raio > 0) {
      borda
        ..addArc(
          Rect.fromCircle(center: Offset(raio, raio), radius: raio),
          pi * 1.5 - desce,
          desce,
        )
        ..lineTo(w - raio, 0)
        ..arcTo(
          Rect.fromCircle(center: Offset(w - raio, raio), radius: raio),
          pi * 1.5,
          desce,
          false,
        );
    } else {
      borda
        ..moveTo(0, 0)
        ..lineTo(w, 0);
    }
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8 * forca
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cheio = Paint();

    // Mounds over the edge and drops under it, all in one shape.
    final esq = raio * 0.45, dir = w - raio * 0.45;
    final monte = Path()..moveTo(esq, 0);
    final n = max(2, ((dir - esq) / 46).round());
    final passo = (dir - esq) / n;
    for (var i = 0; i < n; i++) {
      monte.quadraticBezierTo(
        esq + passo * (i + 0.5),
        -(9 + rng.nextDouble() * 5) * forca,
        esq + passo * (i + 1),
        i == n - 1 ? 0 : -3 * forca,
      );
    }
    final gotas = max(3, ((dir - esq) / 22).round());
    final g = (dir - esq) / gotas;
    for (var i = gotas; i > 0; i--) {
      monte.quadraticBezierTo(
        esq + g * (i - 0.5),
        (8 + rng.nextDouble() * 9) * forca,
        esq + g * (i - 1),
        (i == 1 ? 0 : 3) * forca,
      );
    }
    monte.close();

    for (final (desvio, cor) in const [
      (Offset(0, 2), Color(0x33000000)),
      (Offset.zero, Color(0xFFF3F8FF)),
    ]) {
      canvas
        ..drawPath(borda.shift(desvio), traco..color = cor)
        ..drawPath(monte.shift(desvio), cheio..color = cor);
    }
  }

  @override
  bool shouldRepaint(NeveNoBotao old) =>
      old.natal != natal || old.raio != raio || old.forca != forca;
}

/// The candy cane around "Jogar" at Christmas.
class _Bengala extends CustomPainter {
  const _Bengala(this.raio);
  final double raio;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, _r(raio)))
      ..drawColor(Colors.white, BlendMode.src);
    final listras = Path();
    for (var x = -h; x < size.width + h; x += 22) {
      listras.addPolygon([
        Offset(x, h),
        Offset(x + 11, h),
        Offset(x + 11 + h * 0.6, 0),
        Offset(x + h * 0.6, 0),
      ], true);
    }
    canvas
      ..drawPath(listras, Paint()..color = const Color(0xFFE5394B))
      ..restore();
  }

  static Radius _r(double raio) => Radius.circular(raio);

  @override
  bool shouldRepaint(_Bengala old) => old.raio != raio;
}

/// The one big yellow button: "Jogar", with the level under it.
class BotaoJogar extends StatefulWidget {
  const BotaoJogar({
    super.key,
    required this.fase,
    required this.onTap,
    this.altura = 80,
  });
  final int fase;
  final VoidCallback onTap;
  final double altura;

  @override
  State<BotaoJogar> createState() => _BotaoJogarState();
}

class _BotaoJogarState extends State<BotaoJogar> {
  bool _apertado = false;

  static const _beirada = 6.0;
  static const _tinta = Color(0xFF3A2200);

  void _apertar(bool v) => setState(() => _apertado = v);

  @override
  Widget build(BuildContext context) {
    final natal = _natal;
    final h = widget.altura;
    final raio = h / 2.6;
    final moldura = natal ? 6.0 : 0.0;
    final raioDentro = (h - moldura * 2) / 2.6;
    return Semantics(
      container: true,
      button: true,
      label: tr('Jogar · Fase {n}', {'n': widget.fase}),
      excludeSemantics: true,
      onTap: widget.onTap,
      child: GestureDetector(
        onTapDown: (_) => _apertar(true),
        onTapCancel: () => _apertar(false),
        onTapUp: (_) => _apertar(false),
        onTap: widget.onTap,
        child: SizedBox(
          height: h + _beirada,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                top: _beirada,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: natal
                        ? const Color(0xFF8E1F2E)
                        : Palette.darken(Palette.accent, 0.35),
                    borderRadius: BorderRadius.circular(raio),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 60),
                left: 0,
                right: 0,
                top: _apertado ? _beirada - 1 : 0,
                height: h,
                child: CustomPaint(
                  painter: natal ? _Bengala(raio) : null,
                  child: Padding(
                    padding: EdgeInsets.all(moldura),
                    child: CustomPaint(
                      foregroundPainter: NeveNoBotao(
                        raio: raioDentro,
                        semente: 4,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Palette.lighten(Palette.accent, 0.25),
                              Palette.accent,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(raioDentro),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            12,
                            natal ? 12 : 4,
                            12,
                            4,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  tr('Jogar'),
                                  style: displayText(
                                    30,
                                    color: _tinta,
                                  ).copyWith(height: 1.05),
                                ),
                                Text(
                                  tr('Fase {n}', {'n': widget.fase}),
                                  style: bodyText(
                                    17,
                                    color: _tinta,
                                    weight: 700,
                                  ).copyWith(height: 1.1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Something to see there: a dot, or a short word or count.
class MarcaBotao extends StatelessWidget {
  const MarcaBotao(this.texto, {super.key});

  /// Empty for a plain dot.
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    height: texto.isEmpty ? 15 : 22,
    width: texto.isEmpty ? 15 : null,
    constraints: BoxConstraints(minWidth: texto.isEmpty ? 0 : 22),
    padding: EdgeInsets.symmetric(horizontal: texto.isEmpty ? 0 : 6),
    decoration: BoxDecoration(
      // White on it reads at 4.5:1.
      color: const Color(0xFFDC2F3C),
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: _superficie, width: 2),
    ),
    child: texto.isEmpty
        ? null
        : Center(
            widthFactor: 1,
            child: Text(
              texto,
              maxLines: 1,
              textScaler: TextScaler.noScaling,
              style: bodyText(
                13,
                color: Colors.white,
                weight: 700,
              ).copyWith(height: 1),
            ),
          ),
  );
}

/// A square button with its name under it: the ones around "Jogar" and by
/// the road.
class BotaoIcone extends StatelessWidget {
  const BotaoIcone({
    super.key,
    required this.icon,
    required this.nome,
    required this.rotulo,
    required this.onTap,
    this.dica,
    this.marca,
    this.cor = Colors.white,
    this.lado = 58,
  });

  final IconData icon;

  /// The short name on the screen.
  final String nome;

  /// The full name, for screen readers (and the browser tests).
  final String rotulo;

  /// What is going on there, read after the name.
  final String? dica;

  /// Null for none, empty for a dot.
  final String? marca;
  final Color cor;
  final double lado;
  final VoidCallback onTap;

  /// Room the name takes at most on each side of the square.
  static const _folga = 10.0;

  /// The whole button, name included.
  static double largura(double lado) => lado + _folga * 2;
  static double altura(double lado) => lado + 24;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: rotulo,
    hint: dica,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: largura(lado),
        height: altura(lado),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  foregroundPainter: NeveNoBotao(
                    raio: 20,
                    forca: 0.8,
                    semente: rotulo.length,
                  ),
                  child: Container(
                    width: lado,
                    height: lado,
                    padding: EdgeInsets.only(top: _natal ? 5 : 0),
                    decoration: BoxDecoration(
                      color: _superficie,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _contorno, width: 2),
                    ),
                    child: Icon(icon, size: lado * 0.52, color: cor),
                  ),
                ),
                if (marca case final m?)
                  Positioned(
                    top: m.isEmpty ? -5 : -10,
                    right: m.isEmpty ? -5 : -8,
                    child: MarcaBotao(m),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Expanded(child: _Nome(nome, sombra: true)),
          ],
        ),
      ),
    ),
  );
}

class _Nome extends StatelessWidget {
  const _Nome(this.texto, {this.sombra = false});
  final String texto;
  final bool sombra;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      texto,
      maxLines: 1,
      style: bodyText(15, color: Colors.white, weight: 700).copyWith(
        height: 1.1,
        shadows: sombra
            ? const [Shadow(color: Color(0xAA000000), blurRadius: 4)]
            : null,
      ),
    ),
  );
}

/// The bar at the bottom of the menu, across the whole screen. Its places
/// ([ItemBarra]) share the width, whatever how many are open yet.
class BarraMenu extends StatelessWidget {
  const BarraMenu({super.key, required this.baixa, required this.children});

  /// Short screens: a little less air.
  final bool baixa;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final natal = _natal;
    return CustomPaint(
      foregroundPainter: NeveNoBotao(raio: 0, semente: 9),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: _superficie,
          border: natal
              ? null
              : Border(top: BorderSide(color: _contorno, width: 2)),
        ),
        padding: EdgeInsets.only(
          top: natal ? 12 : 4,
          bottom: max(baixa ? 4 : 10, MediaQuery.paddingOf(context).bottom),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(children: children),
            ),
          ),
        ),
      ),
    );
  }
}

/// One place of [BarraMenu].
class ItemBarra extends StatelessWidget {
  const ItemBarra({
    super.key,
    required this.icon,
    required this.nome,
    required this.rotulo,
    required this.onTap,
    this.dica,
    this.marcado = false,
  });
  final IconData icon;
  final String nome;
  final String rotulo;
  final String? dica;

  /// A dot: something new there.
  final bool marcado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: rotulo,
    hint: dica,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 31, color: Colors.white),
                if (marcado)
                  const Positioned(top: -3, right: -6, child: MarcaBotao('')),
              ],
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 20,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _Nome(nome),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
