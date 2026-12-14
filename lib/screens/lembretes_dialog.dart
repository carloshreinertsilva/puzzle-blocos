import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../services/analytics.dart';
import '../services/avisos.dart';
import '../services/progress_store.dart';
import '../ui/capi.dart';

/// Capi asking, in his own voice, whether he may remind the player of the
/// daily gift (core/lembretes.dart, [PerguntaLembretes]). Only on "Sim!"
/// does the phone's own permission request come. Once in a player's life:
/// a "no" is not asked again here (the settings keep the switch).
Future<void> perguntarLembretes(
  BuildContext context,
  ProgressStore store, {
  required String origem,
}) async {
  await store.setRemindersAsked();
  if (!context.mounted) return;
  final sim = await mostrarPerguntaLembretes(context);
  Analytics.event('lembretes_pergunta', {
    'aceitou': sim ? 1 : 0,
    'origem': origem,
  });
  if (sim) {
    await store.setLembretesVarios(true);
    await Avisos.lembretes(store, true);
  }
}

/// To whoever had said yes to one a day: may Capi call more often? Once.
Future<void> perguntarMaisLembretes(
  BuildContext context,
  ProgressStore store,
) async {
  await store.markSeen('lembretes_mais');
  if (!context.mounted) return;
  final sim = await mostrarPerguntaLembretes(context, mais: true);
  Analytics.event('lembretes_pergunta', {
    'aceitou': sim ? 1 : 0,
    'origem': 'mais',
  });
  if (!sim) return;
  await store.setLembretesVarios(true);
  await Avisos.lembretes(store, true);
}

/// Just the card: true on "Sim!", false on "Agora não" or a tap outside.
Future<bool> mostrarPerguntaLembretes(
  BuildContext context, {
  bool mais = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (_) => PerguntaLembretesDialog(mais: mais),
  );
  return r == true;
}

class PerguntaLembretesDialog extends StatelessWidget {
  const PerguntaLembretesDialog({super.key, this.mais = false});

  /// The question to whoever already gets one a day.
  final bool mais;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: CapiSays(
        text: mais
            ? tr(
                'Posso te chamar mais vezes? Presente, sequências e missões: '
                'até 4 avisos por dia, nunca de madrugada.',
              )
            : tr(
                'Quer que eu te avise do presente do dia, das sequências e '
                'das missões? São até 4 avisos por dia, e você muda em '
                'Configurações.',
              ),
        mood: CapiMood.happy,
        capiSize: 96,
        action: tr('Sim!'),
        onAction: () => Navigator.of(context).pop(true),
        secondary: tr('Agora não'),
        onSecondary: () => Navigator.of(context).pop(false),
      ),
    ),
  );
}
