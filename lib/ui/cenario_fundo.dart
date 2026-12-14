import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/cenario.dart';
import 'menu_widgets.dart';
import 'palette.dart';

/// What is behind the menu and the game: the usual gradient or, in the
/// Christmas look, a winter night with falling snow.
class FundoCenario extends StatelessWidget {
  const FundoCenario({
    super.key,
    required this.parado,
    this.blocos = false,
    required this.child,
  });

  /// Less motion (Settings): the landscape stays, the snow does not fall.
  final bool parado;

  /// The menu's drifting blocks, which the snow replaces.
  final bool blocos;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final natal = Cenarios.atual == Cenario.natal;
    return DecoratedBox(
      decoration: natal ? _ceuDeInverno : backgroundGradient,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (natal) ...[
            RepaintBoundary(
              child: CustomPaint(painter: _NoiteDeInverno(discreta: !blocos)),
            ),
            if (!parado) const IgnorePointer(child: Neve()),
          ] else if (blocos)
            const FloatingBlocks(),
          child,
        ],
      ),
    );
  }
}

const _ceuDeInverno = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF101B4A), Color(0xFF1F3B78), Color(0xFF37619B)],
    stops: [0, 0.6, 1],
  ),
);

/// Stars, snowy hills and pines: dark and low contrast, so that the pieces
/// in front stay easy to read.
class _NoiteDeInverno extends CustomPainter {
  const _NoiteDeInverno({required this.discreta});

  /// During a game: darker, as the pieces sit over the hills.
  final bool discreta;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rng = Random(12);
    for (var i = 0; i < 46; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * w, rng.nextDouble() * h * 0.55),
        0.6 + rng.nextDouble() * 1.1,
        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.25 + rng.nextDouble() * 0.5,
          ),
      );
    }

    Color tom(int cor) => discreta
        ? Color.lerp(Color(cor), const Color(0xFF14224F), 0.5)!
        : Color(cor);

    void colina(double y, double onda, double fase, Color topo, Color base) {
      final p = Path()..moveTo(0, h);
      for (var i = 0; i <= 24; i++) {
        final x = i / 24;
        p.lineTo(
          x * w,
          h * (y + onda * sin(x * pi * 2 + fase) + onda * 0.4 * sin(x * 9)),
        );
      }
      p
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, h * (y - onda)),
            Offset(0, h),
            [topo, base],
          ),
      );
    }

    double chao(double x, double y, double onda, double fase) =>
        h * (y + onda * sin(x * pi * 2 + fase) + onda * 0.4 * sin(x * 9));

    void pinheiro(double x, double pe, double alt, Color cor) {
      for (var i = 0; i < 3; i++) {
        final topo = pe - alt * (1 - i * 0.24);
        final baixo = pe - alt * (0.58 - i * 0.25);
        final meia = alt * (0.17 + i * 0.07);
        canvas.drawPath(
          Path()
            ..moveTo(x, topo)
            ..lineTo(x + meia, baixo)
            ..quadraticBezierTo(x, baixo + alt * 0.06, x - meia, baixo)
            ..close(),
          Paint()..color = cor,
        );
        // Snow resting on each layer.
        canvas.drawPath(
          Path()
            ..moveTo(x, topo)
            ..lineTo(x + meia * 0.5, topo + (baixo - topo) * 0.5)
            ..quadraticBezierTo(
              x + meia * 0.15,
              topo + (baixo - topo) * 0.36,
              x,
              topo + (baixo - topo) * 0.55,
            )
            ..quadraticBezierTo(
              x - meia * 0.2,
              topo + (baixo - topo) * 0.36,
              x - meia * 0.5,
              topo + (baixo - topo) * 0.5,
            )
            ..close(),
          Paint()
            ..color = const Color(0xFFBFD6F5)
                .withValues(alpha: discreta ? 0.28 : 0.6),
        );
      }
    }

    colina(0.80, 0.025, 0.6, tom(0xFF4470AC), tom(0xFF2C5189));
    for (final (x, a) in [
      (0.05, 0.10),
      (0.16, 0.075),
      (0.30, 0.06),
      (0.70, 0.06),
      (0.83, 0.085),
      (0.95, 0.11),
    ]) {
      pinheiro(x * w, chao(x, 0.805, 0.025, 0.6), a * h, tom(0xFF1D4468));
    }
    colina(0.90, 0.02, 3.4, tom(0xFF7FA6D6), tom(0xFF3D679F));
  }

  @override
  bool shouldRepaint(_NoiteDeInverno old) => old.discreta != discreta;
}

/// Snow drifting down, in three depths. One drawing call for each depth,
/// whatever the number of flakes.
class Neve extends StatefulWidget {
  const Neve({super.key});

  @override
  State<Neve> createState() => _NeveState();
}

class _NeveState extends State<Neve> with SingleTickerProviderStateMixin {
  late final AnimationController _relogio = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  )..repeat();

  @override
  void dispose() {
    _relogio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(painter: _NevePainter(_relogio), size: Size.infinite),
  );
}

class _NevePainter extends CustomPainter {
  _NevePainter(this.relogio) : super(repaint: relogio);

  final Animation<double> relogio;

  static final _camadas = () {
    final rng = Random(25);
    return [
      for (final (n, raio, alfa, voltas) in [
        (34, 1.3, 0.45, 2),
        (24, 2.2, 0.6, 3),
        (13, 3.6, 0.75, 4),
      ])
        (
          raio: raio,
          alfa: alfa,
          flocos: [
            for (var i = 0; i < n; i++)
              (
                x: rng.nextDouble(),
                y: rng.nextDouble(),
                // Whole turns of the clock, so that it repeats with no jump.
                voltas: voltas + rng.nextInt(2),
                fase: rng.nextDouble() * pi * 2,
              ),
          ],
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = relogio.value;
    for (final c in _camadas) {
      final pontos = Float32List(c.flocos.length * 2);
      for (var i = 0; i < c.flocos.length; i++) {
        final f = c.flocos[i];
        pontos[i * 2] =
            f.x * size.width +
            sin(t * pi * 2 * f.voltas * 2 + f.fase) * 5 * c.raio;
        pontos[i * 2 + 1] = ((f.y + t * f.voltas) % 1) * (size.height + 16) - 8;
      }
      canvas.drawRawPoints(
        ui.PointMode.points,
        pontos,
        Paint()
          ..color = Colors.white.withValues(alpha: c.alfa)
          ..strokeWidth = c.raio * 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_NevePainter old) => false;
}
