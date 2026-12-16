import 'dart:async';

import 'package:flutter/material.dart';

import '../core/passe.dart';
import '../core/wardrobe.dart';
import '../l10n/idioma.dart';
import 'capi.dart';
import 'estrelas_voando.dart';
import 'palette.dart';
import 'tool_painter.dart';
import 'typography.dart';
import 'widgets.dart';

/// What a reward looks like: the tool itself, the stars, or Capi wearing
/// the item.
class ArteRecompensa extends StatelessWidget {
  const ArteRecompensa(this.recompensa, {super.key, this.size = 48});
  final Recompensa recompensa;
  final double size;

  @override
  Widget build(BuildContext context) {
    final item = switch (recompensa.item) {
      final id? => Wardrobe.byId(id),
      null => null,
    };
    if (item != null) {
      final look = const CapiLook().wearing(item);
      return CustomPaint(
        size: Size.square(size),
        painter: CapiPainter(
          mood: CapiMood.happy,
          t: 0,
          hat: look.hat,
          look: look,
        ),
      );
    }
    return switch (recompensa.ferramenta) {
      // The tools' art has a wide margin around it.
      final f? => Transform.scale(
        scale: 1.3,
        child: ToolIcon(tool: f, size: size),
      ),
      null => PilhaEstrelas(quantidade: recompensa.quantidade, size: size),
    };
  }
}

/// "You got it!": a card in the middle of the screen with the prizes
/// themselves, big. Never blocks touches, gone after a couple of seconds.
void mostrarGanho(BuildContext context, List<Recompensa> premios) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null || premios.isEmpty) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Ganho(
      premios: premios,
      aoFim: () {
        if (entry.mounted) entry.remove();
      },
    ),
  );
  overlay.insert(entry);
}

class _Ganho extends StatefulWidget {
  const _Ganho({required this.premios, required this.aoFim});
  final List<Recompensa> premios;
  final VoidCallback aoFim;

  @override
  State<_Ganho> createState() => _GanhoState();
}

class _GanhoState extends State<_Ganho> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  )..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2300), () async {
      if (!mounted) return;
      await _c.reverse();
      widget.aoFim();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final varios = widget.premios.length > 1;
    final lista = widget.premios.map((r) => r.texto).join(', ');
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: FadeTransition(
            opacity: _c,
            child: ScaleTransition(
              scale: CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
              child: Semantics(
                container: true,
                liveRegion: true,
                label: tr('Você ganhou: {premio}!', {'premio': lista}),
                excludeSemantics: true,
                child: Material(
                  type: MaterialType.transparency,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF3B2F86), Palette.panel],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Palette.accent, width: 3),
                      boxShadow: const [
                        BoxShadow(color: Color(0x88FFC94D), blurRadius: 40),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedTitle(tr('Você ganhou!'), size: 30),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 14,
                          runSpacing: 12,
                          children: [
                            for (final r in widget.premios)
                              SizedBox(
                                width: varios ? 82 : 200,
                                child: Column(
                                  children: [
                                    ArteRecompensa(r, size: varios ? 64 : 120),
                                    const SizedBox(height: 4),
                                    Text(
                                      r.texto,
                                      textAlign: TextAlign.center,
                                      style: displayText(
                                        varios ? 15 : 22,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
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
    );
  }
}
