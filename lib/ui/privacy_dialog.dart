import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../services/plataforma.dart';
import 'palette.dart';
import 'typography.dart';
import 'widgets.dart';

/// Shows the in-app Privacy Policy dialog.
/// Works offline on any mobile device, ensuring full transparency and compliance
/// for Google Play and App Store reviewers and players.
Future<void> showPrivacyDialog(
  BuildContext context, {
  VoidCallback? onOpenWeb,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Palette.panel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _PrivacySheet(onOpenWeb: onOpenWeb),
  );
}

class _PrivacySheet extends StatelessWidget {
  const _PrivacySheet({this.onOpenWeb});
  final VoidCallback? onOpenWeb;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top drag bar indicator
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Palette.textDim.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedTitle(tr('Privacidade'), size: 26),
                  Semantics(
                    button: true,
                    label: tr('Fechar'),
                    excludeSemantics: true,
                    onTap: () => Navigator.of(context).pop(),
                    child: IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Palette.textDim,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Palette.bgTop.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Palette.panelEdge),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('CapiBlocks: Blocos e Capivaras'),
                          style: displayText(18, color: Palette.accent),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(
                            'Desenvolvido por CHS TECNOLOGIA\nÚltima atualização: Dezembro de 2026',
                          ),
                          style: bodyText(12, color: Palette.textDim),
                        ),
                        const SizedBox(height: 14),
                        _section(
                          '1. Compromisso e Jogo Offline',
                          'O CapiBlocks foi feito para respeitar sua privacidade. O jogo funciona sem internet e não pede cadastro, senha nem e-mail. No ranking você aparece com um nome automático, que pode trocar por um apelido.',
                        ),
                        _section(
                          '2. Dados Pessoais',
                          'Não coletamos nem vendemos dados pessoais identificáveis (como nome completo, CPF, e-mail ou localização física). O nome automático (ou o apelido que você escolher) e as suas pontuações ficam no ranking do jogo (Google Firebase), visíveis aos outros jogadores e ligados a um identificador anônimo.',
                        ),
                        _section(
                          '3. Onde Fica seu Progresso',
                          noIPhone
                              ? 'Seu progresso (fases, estrelas, itens da Vila do Capi, recordes e preferências) fica no armazenamento do seu aparelho.'
                              : 'Seu progresso (fases, estrelas, itens da Vila do Capi, recordes e preferências) fica no armazenamento do seu aparelho. Se você entrar no Google Play Games, uma cópia também fica nos Jogos salvos da sua conta Google, numa pasta oculta do Google Drive que só o CapiBlocks usa, para você recuperar o progresso em outro celular.',
                        ),
                        _section(
                          '4. Serviços Opcionais',
                          noIPhone
                              ? '• Anúncios: os anúncios do Google AdMob podem usar o identificador de publicidade (só se você permitir no pedido de rastreamento do iPhone) e dados de diagnóstico, conforme as políticas do Google.\n• Estatísticas de uso: o Google Firebase Analytics registra de forma anônima como o jogo é usado (fases, modos, ferramentas), para sabermos o que melhorar. Dá para desligar em Configurações → Estatísticas de uso.\n• Compras: o pagamento é todo da App Store; não recebemos dados de cartão. Nada é vendido por sorteio.\n• Game Center: se você entrar, suas melhores pontuações aparecem nos placares com o seu apelido do Game Center. Não recebemos seu e-mail nem dados da sua conta Apple.'
                              : '• Anúncios: no Android, os anúncios do Google AdMob podem usar identificadores de publicidade e dados de diagnóstico, conforme as políticas do Google.\n• Estatísticas de uso: no Android, o Google Firebase Analytics registra de forma anônima como o jogo é usado (fases, modos, ferramentas), para sabermos o que melhorar. Dá para desligar em Configurações → Estatísticas de uso.\n• Compras: o pagamento é todo do Google Play; não recebemos dados de cartão. Nada é vendido por sorteio.\n• Notificações: no Android, lembretes diários (se você aceitar) e avisos de novidades pelo Firebase Cloud Messaging, que usa um identificador do aparelho só para entregar a mensagem. Dá para desligar em Configurações ou no Android.\n• Google Play Games: no Android, se você entrar, suas melhores pontuações aparecem nos placares com o nome e o avatar do seu perfil Play Games, e o progresso é salvo na nuvem. Não recebemos seu e-mail nem dados da sua conta Google.',
                        ),
                        _section(
                          '5. Seus Direitos e Exclusão (LGPD)',
                          noIPhone
                              ? 'Você tem controle total. Para apagar os dados do aparelho, desinstale o jogo. Suas pontuações nos placares podem ser apagadas em Ajustes → Game Center. Passo a passo em capiblocks.vercel.app/excluir-dados'
                              : 'Você tem controle total. Para apagar os dados do aparelho, limpe os dados do app nas configurações ou desinstale o jogo. Os placares e o progresso na nuvem podem ser apagados pelo app Google Play Games ou pelo Google Drive. Passo a passo em capiblocks.vercel.app/excluir-dados',
                        ),
                        _section(
                          '6. Contato e Suporte Oficial',
                          'Em caso de dúvidas sobre privacidade, suporte ou conformidade legal, entre em contato conosco:\n• E-mail: contato@chstech.dev.br\n• Website: https://www.chstech.dev.br',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (onOpenWeb != null) ...[
                    Expanded(
                      child: ChunkyButton(
                        label: tr('Ver na Web'),
                        color: Palette.panelEdge,
                        textColor: Palette.text,
                        onTap: onOpenWeb,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: ChunkyButton(
                      label: tr('Entendido'),
                      color: Palette.good,
                      textColor: const Color(0xFF0B3B16),
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr(title), style: displayText(15, color: Palette.text)),
          const SizedBox(height: 4),
          Text(
            tr(content),
            style: bodyText(13, color: Palette.textDim, weight: 400),
          ),
        ],
      ),
    );
  }
}
