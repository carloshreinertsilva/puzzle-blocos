import 'dart:async';

import 'package:flutter/material.dart';

import 'palette.dart';
import 'typography.dart';

OverlayEntry? _atual;

/// A short message at the bottom of the screen, above everything (also
/// above a bottom sheet, where a snack bar would stay hidden behind it).
/// It does not take taps and goes away by itself.
void avisoFlutuante(
  BuildContext context,
  String texto, {
  Duration duracao = const Duration(seconds: 4),
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  if (_atual case final anterior? when anterior.mounted) anterior.remove();
  late final OverlayEntry entrada;
  entrada = OverlayEntry(
    builder: (_) => _Aviso(
      texto: texto,
      duracao: duracao,
      onFim: () {
        if (identical(_atual, entrada)) _atual = null;
        if (entrada.mounted) entrada.remove();
      },
    ),
  );
  _atual = entrada;
  overlay.insert(entrada);
}

class _Aviso extends StatefulWidget {
  const _Aviso({
    required this.texto,
    required this.duracao,
    required this.onFim,
  });

  final String texto;
  final Duration duracao;
  final VoidCallback onFim;

  @override
  State<_Aviso> createState() => _AvisoState();
}

class _AvisoState extends State<_Aviso> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duracao, widget.onFim);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: 16,
    right: 16,
    bottom: 24,
    child: SafeArea(
      top: false,
      child: IgnorePointer(
        child: Center(
          child: Material(
            color: const Color(0xFF141938),
            elevation: 8,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Palette.accent.withValues(alpha: 0.8),
                ),
              ),
              child: Text(
                widget.texto,
                textAlign: TextAlign.center,
                style: bodyText(15, color: Palette.text),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
