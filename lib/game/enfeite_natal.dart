import 'dart:math';
import 'dart:ui';

/// Christmas trimmings of the board: a string of lights all around it. They
/// stay on the frame and never cover a cell. No snow on the board itself:
/// it made the game hard to read (the snow falls on the landscape).
class EnfeiteNatal {
  EnfeiteNatal(this.painel, this.cell) {
    final gravador = PictureRecorder();
    _desenhar(Canvas(gravador));
    _fixo = gravador.endRecording();
  }

  final RRect painel;
  final double cell;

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
    for (var i = 0; i < n; i++) {
      final p = metrica
          .getTangentForOffset(metrica.length * (i + 0.5) / n)!
          .position;
      final cor = i % cores.length;
      _luzes[cor].add(p);
      canvas.drawCircle(p, cell * 0.095, Paint()..color = cores[cor]);
      canvas.drawCircle(
        p.translate(-cell * 0.025, -cell * 0.03),
        cell * 0.03,
        Paint()..color = const Color(0xCCFFFFFF),
      );
    }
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
