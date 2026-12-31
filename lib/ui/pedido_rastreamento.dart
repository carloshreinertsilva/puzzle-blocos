import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../services/rastreamento.dart';
import 'capi.dart';
import 'palette.dart';
import 'typography.dart';
import 'widgets.dart';

/// Before the system's tracking question, Capi explains in the game's own
/// look why it matters. Nothing when the question was already answered (or
/// off the iPhone).
///
/// Apple's rules for this screen (Human Interface Guidelines, Privacy): a
/// single button that leads to the question, named "Continuar" and never
/// "Permitir", no way to close it, no reward for saying yes and no picture
/// of the system's question. Breaking them gets the app rejected.
Future<void> pedirRastreamento(BuildContext? Function() contexto) async {
  if (!await Rastreamento.precisaPedir()) return;
  final context = contexto();
  if (context == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PedidoRastreamento(),
  );
  await Rastreamento.pedir();
}

class PedidoRastreamento extends StatelessWidget {
  const PedidoRastreamento({super.key});

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: CardPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Capi(size: MediaQuery.sizeOf(context).height < 700 ? 76 : 110),
                const SizedBox(height: 8),
                OutlinedTitle(tr('Uma ajudinha para a equipe?'), size: 22),
                const SizedBox(height: 10),
                Text(
                  tr(
                    'O CapiBlocks é grátis, e os anúncios ajudam a nossa '
                    'equipe a continuar melhorando o jogo.',
                  ),
                  textAlign: TextAlign.center,
                  style: bodyText(16, color: Palette.text),
                ),
                const SizedBox(height: 10),
                Text(
                  tr(
                    'A Apple vai perguntar sobre rastreamento. Com a sua '
                    'permissão, nossos parceiros usam dados deste aparelho '
                    'para mostrar anúncios mais relevantes, que rendem mais '
                    'para o jogo.',
                  ),
                  textAlign: TextAlign.center,
                  style: bodyText(16, color: Palette.text),
                ),
                const SizedBox(height: 10),
                Text(
                  tr(
                    'Você não verá mais anúncios por isso, e a escolha é '
                    'sempre sua.',
                  ),
                  textAlign: TextAlign.center,
                  style: bodyText(14, color: Palette.textDim),
                ),
                const SizedBox(height: 16),
                ChunkyButton(
                  label: tr('Continuar'),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
