import 'dart:math';
import 'dart:ui';

/// Christmas trimmings of the board: snow on its top edge and a string of
/// lights around it. They stay on the frame and never cover a cell.
class EnfeiteNatal {
  EnfeiteNatal(this.painel, this.cell, {required this.acima}) {
    final gravador = PictureRecorder();
    _desenhar(Canvas(gravador));
    _fixo = gravador.endRecording();
  }

  final RRect painel;
  final double cell;

  /// Free height over the board, up to the counters at the top. The snow
  /// gets lower where there is little, and with next to none (tablets)
  /// there is none.
  final double acima;
  late final Picture _fixo;
  final _luzes = <List<Offset>>[for (final _ in cores) []];

  static const cores = [
    Color(0xFFFF5D5D),
    Color(0xFFFFD43B),
    Color(0xFF5BE37D),
    Color(0xFF5CC8FF),
  ];

  void _desenhar(Canvas canvas) {
    final contorno = Path()..addRRect(painel);
    canvas.drawPath(
      contorno,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, cell * 0.045)
        ..color = const Color(0xFF17452F),
    );
    final metrica = contorno.computeMetrics().first;
    // A multiple of the colors, so the string closes without a repeat.
    final n =
        (metrica.length / (cell * 0.95) / cores.length).round() * cores.length;
    final alto = (acima / (cell * 0.23)).clamp(0.0, 1.0);
    final temNeve = alto >= 0.6;
    // No lights along the top: the snow is there, or the counters.
    final neve = painel.top + cell * 0.1;
    for (var i = 0; i < n; i++) {
      final p = metrica
          .getTangentForOffset(metrica.length * (i + 0.5) / n)!
          .position;
      if (p.dy < neve) continue;
      final cor = i % cores.length;
      _luzes[cor].add(p);
      canvas.drawCircle(p, cell * 0.095, Paint()..color = cores[cor]);
      canvas.drawCircle(
        p.translate(-cell * 0.025, -cell * 0.03),
        cell * 0.03,
        Paint()..color = const Color(0xCCFFFFFF),
      );
    }

    if (!temNeve) return;
    // Snow: a pile with round ends, whose drops end before the first row.
    final esq = painel.left + cell * 0.05, dir = painel.right - cell * 0.05;
    final y = painel.top;
    const ondas = 6, gotas = 11;
    final passo = (dir - esq) / ondas, g = (dir - esq) / gotas;
    final neveP = Path()
      ..moveTo(esq, y + cell * 0.12)
      ..quadraticBezierTo(esq - cell * 0.16, y, esq, y - cell * 0.1 * alto);
    for (var i = 0; i < ondas; i++) {
      neveP.quadraticBezierTo(
        esq + passo * (i + 0.5),
        y - cell * (i.isEven ? 0.36 : 0.28) * alto,
        esq + passo * (i + 1),
        y - cell * 0.1 * alto,
      );
    }
    neveP.quadraticBezierTo(dir + cell * 0.16, y, dir, y + cell * 0.12);
    for (var i = gotas; i > 0; i--) {
      neveP.quadraticBezierTo(
        esq + g * (i - 0.5),
        y + cell * (i % 3 == 0 ? 0.27 : 0.19),
        esq + g * (i - 1),
        y + cell * (i == 1 ? 0.12 : 0.08),
      );
    }
    neveP.close();
    canvas.drawPath(
      neveP.shift(Offset(0, cell * 0.05)),
      Paint()..color = const Color(0x40000000),
    );
    canvas.drawPath(
      neveP,
      Paint()
        ..shader = Gradient.linear(
          Offset(0, y - cell * 0.25),
          Offset(0, y + cell * 0.2),
          const [Color(0xFFFFFFFF), Color(0xFFCFE2FA)],
        ),
    );
  }

  /// [relogio] in seconds; with [parado] the lights stay on.
  void render(Canvas canvas, double relogio, {required bool parado}) {
    for (var i = 0; i < cores.length; i++) {
      final brilho = parado
          ? 0.3
          : 0.12 + 0.28 * (0.5 + 0.5 * sin(relogio * 1.8 + i * pi / 2));
      // Three rings, each fainter: a soft glow with no blur to pay for.
      for (final raio in const [0.27, 0.2, 0.14]) {
        canvas.drawPoints(
          PointMode.points,
          _luzes[i],
          Paint()
            ..color = cores[i].withValues(alpha: brilho * 0.5)
            ..strokeWidth = cell * raio * 2
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    canvas.drawPicture(_fixo);
  }

  void dispose() => _fixo.dispose();
}
