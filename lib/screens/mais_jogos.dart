import 'package:flutter/material.dart';

import '../core/mais_jogos.dart';
import '../l10n/idioma.dart';
import '../main.dart';
import '../services/analytics.dart';
import '../services/web_url.dart';
import '../ui/palette.dart';
import '../ui/typography.dart';
import '../ui/widgets.dart';

/// The name of the sheet's button: without games to show (iPhone), only the
/// social networks are in it.
String get rotuloMaisJogos =>
    MaisJogos.disponiveis.isEmpty ? tr('Siga o Capi') : tr('Mais jogos');

/// The other games and the social networks.
Future<void> mostrarMaisJogos(BuildContext context, AppServices services) {
  Analytics.event('mais_jogos_visto', {'jogo': 'todos', 'onde': 'menu'});
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Palette.panel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => ComFechar(child: _MaisJogos(services)),
  );
}

void _abrirJogo(AppServices services, OutroJogo jogo, String onde) {
  Analytics.event('mais_jogos_toque', {'jogo': jogo.name, 'onde': onde});
  services.store.addMaisJogosTocado(jogo.name);
  openExternalUrl(jogo.link);
}

class _MaisJogos extends StatelessWidget {
  const _MaisJogos(this.services);
  final AppServices services;

  void _rede(String nome, String url) {
    services.feedback.click();
    Analytics.event('mais_jogos_toque', {'jogo': nome, 'onde': 'menu'});
    openExternalUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final jogos = MaisJogos.disponiveis;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (jogos.isNotEmpty) ...[
              Text(
                tr('Já conhece nossos outros jogos?'),
                textAlign: TextAlign.center,
                style: displayText(24),
              ),
              const SizedBox(height: 14),
              for (final j in jogos) ...[
                _CartaoJogo(
                  j,
                  onTap: () {
                    services.feedback.click();
                    _abrirJogo(services, j, 'menu');
                  },
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
            ],
            Text(tr('Siga o Capi'), style: displayText(20)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ChunkyButton(
                    label: 'Instagram',
                    color: Palette.panelEdge,
                    textColor: Palette.text,
                    onTap: () => _rede('instagram', MaisJogos.instagram),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChunkyButton(
                    label: 'TikTok',
                    color: Palette.panelEdge,
                    textColor: Palette.text,
                    onTap: () => _rede('tiktok', MaisJogos.tiktok),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Icone extends StatelessWidget {
  const _Icone(this.jogo, this.lado);
  final OutroJogo jogo;
  final double lado;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(lado * 0.22),
    child: Image.asset(jogo.icone, width: lado, height: lado),
  );
}

/// One game: icon, name, what it is, and the button to its store page.
class _CartaoJogo extends StatelessWidget {
  const _CartaoJogo(this.jogo, {required this.onTap});
  final OutroJogo jogo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Palette.panelEdge.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        ExcludeSemantics(child: _Icone(jogo, 60)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(jogo.nome, style: displayText(19)),
              Text(jogo.frase, style: bodyText(14, color: Palette.textDim)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 92,
          child: ChunkyButton(
            label: tr('Baixar'),
            semanticLabel: tr('Baixar {jogo}', {'jogo': jogo.nome}),
            onTap: onTap,
          ),
        ),
      ],
    ),
  );
}

/// The card with one game, after a win (the rules are in
/// [MaisJogos.paraConvidar]). "Agora não" and a tap outside are a no.
Future<void> mostrarConviteJogo(
  BuildContext context,
  AppServices services,
  OutroJogo jogo,
) async {
  final store = services.store;
  await store.setMaisJogosMostrado(jogo.name, DateTime.now());
  Analytics.event('mais_jogos_visto', {'jogo': jogo.name, 'onde': 'resultado'});
  if (!context.mounted) return;
  final quer = await showDialog<bool>(
    context: context,
    builder: (ctx) => Center(
      child: SingleChildScrollView(
        child: Material(
          type: MaterialType.transparency,
          child: CardPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr('Já conhece nossos outros jogos?'),
                  textAlign: TextAlign.center,
                  style: displayText(24),
                ),
                const SizedBox(height: 16),
                ExcludeSemantics(child: _Icone(jogo, 112)),
                const SizedBox(height: 12),
                Text(jogo.nome, style: displayText(22, color: Palette.accent)),
                const SizedBox(height: 4),
                Text(
                  jogo.frase,
                  textAlign: TextAlign.center,
                  style: bodyText(16, color: Palette.text),
                ),
                const SizedBox(height: 18),
                ChunkyButton(
                  big: true,
                  label: tr('Conhecer'),
                  onTap: () => Navigator.of(ctx).pop(true),
                ),
                const SizedBox(height: 10),
                ChunkyButton(
                  label: tr('Agora não'),
                  color: Palette.panelEdge,
                  textColor: Palette.text,
                  onTap: () => Navigator.of(ctx).pop(false),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  if (quer == true) {
    _abrirJogo(services, jogo, 'resultado');
  } else {
    Analytics.event('mais_jogos_nao', {'jogo': jogo.name, 'onde': 'resultado'});
    await store.setMaisJogosNaoEm(DateTime.now());
  }
}
