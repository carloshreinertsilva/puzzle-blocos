import 'package:flutter/material.dart';

import '../core/eventos.dart';
import '../core/natal.dart';
import '../core/passe.dart';
import '../core/presente_diario.dart';
import '../core/presentes.dart';
import '../l10n/idioma.dart';
import '../main.dart';
import '../services/analytics.dart';
import '../services/avisos.dart';
import '../services/progress_store.dart';
import '../ui/palette.dart';
import '../ui/typography.dart';
import '../ui/widgets.dart';

/// The daily gift: the 7 days, today's highlighted, and a button to take it.
/// The same button takes the Christmas gift ([NatalDoCapi]) and the one for
/// coming back ([PresenteDeVolta]), when there is one.
/// [agora] is only for the tests.
Future<void> showPresente(
  BuildContext context,
  AppServices services, {
  DateTime? agora,
}) {
  Analytics.event('screen_open', {'screen': 'presente'});
  return showDialog(
    context: context,
    builder: (_) => _Presente(services: services, agora: agora),
  );
}

class _Presente extends StatefulWidget {
  const _Presente({required this.services, this.agora});
  final AppServices services;
  final DateTime? agora;

  @override
  State<_Presente> createState() => _PresenteState();
}

class _PresenteState extends State<_Presente> {
  List<Recompensa>? _ganhou;
  bool _pegando = false;

  Future<void> _pegar() async {
    if (_pegando) return;
    _pegando = true;
    final store = widget.services.store;
    final agora = widget.agora ?? DateTime.now();
    final diario = await PresenteDiario.pegar(store, agora);
    final natal = await NatalDoCapi.abrir(store, agora);
    final volta = await PresenteDeVolta.pegar(store, agora);
    if (diario != null) {
      Analytics.event('presente_diario', {
        'dia': PresenteDiario.dia(store, agora) + 1,
      });
    }
    if (natal != null) {
      Analytics.event('natal_presente', {
        'abertos': NatalDoCapi.abertos(store, agora),
      });
    }
    if (volta.isNotEmpty) Analytics.event('presente_volta');
    final tudo = [?diario, ?natal, ...volta];
    if (tudo.isEmpty || !mounted) return;
    widget.services.feedback.praise(3);
    setState(() => _ganhou = tudo);
    await _perguntarLembretes();
  }

  /// Once, after the first gift: would the player like a reminder?
  Future<void> _perguntarLembretes() async {
    final store = widget.services.store;
    if (!Avisos.lembretesSuportados ||
        store.remindersAsked ||
        store.remindersOn) {
      return;
    }
    await store.setRemindersAsked();
    if (!mounted) return;
    final sim = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Palette.panel,
        title: Text(
          tr('Quer um lembrete?'),
          style: displayText(20, color: Palette.text),
        ),
        content: Text(
          tr(
            'Quer que eu te avise do presente do dia, das sequências e '
            'das missões? São até 4 avisos por dia, e você muda em '
            'Configurações.',
          ),
          style: bodyText(14, color: Palette.textDim),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr('Agora não'), style: bodyText(15)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              tr('Quero!'),
              style: displayText(15, color: Palette.accent),
            ),
          ),
        ],
      ),
    );
    Analytics.event('lembretes_pergunta', {
      'aceitou': sim == true ? 1 : 0,
      'origem': 'presente',
    });
    if (sim == true) {
      await store.setLembretesVarios(true);
      await Avisos.lembretes(store, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.services.store;
    final agora = widget.agora ?? DateTime.now();
    final hoje = PresenteDiario.dia(store, agora);
    final pegouDiario = !PresenteDiario.disponivel(store, agora);
    final pegou = !Presentes.disponivel(store, agora);
    final ganhou = _ganhou?.map((r) => r.texto).join(' + ');
    final amanha = (hoje + 1) % PresenteDiario.premios.length;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: CardPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The button below stays on the screen of small phones.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          tr('Presente do dia'),
                          style: displayText(22, color: Palette.text),
                        ),
                      ),
                      if (NatalDoCapi.ativo(agora))
                        _Natal(store: store, agora: agora),
                      if (store.voltaPendente)
                        _Aviso(
                          icon: Icons.favorite_rounded,
                          texto: tr(
                            'O Capi sentiu sua falta! Hoje tem mais: {premios}.',
                            {
                              'premios': PresenteDeVolta.premios
                                  .map((r) => r.texto)
                                  .join(' + '),
                            },
                          ),
                        ),
                      if (Eventos.fimDeSemanaEmDobro(agora))
                        _Aviso(
                          icon: Icons.star_rounded,
                          texto: tr(
                            'Fim de semana em dobro: as fases e o Desafio diário dão o dobro de estrelas!',
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        tr(
                          'Volte todo dia: o presente melhora até o dia 7. '
                          'Se pular um dia, começa de novo.',
                        ),
                        textAlign: TextAlign.center,
                        style: bodyText(12, color: Palette.textDim),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (
                            var i = 0;
                            i < PresenteDiario.premios.length;
                            i++
                          )
                            _Dia(
                              numero: i + 1,
                              premio: PresenteDiario.premios[i],
                              hoje: i == hoje,
                              feito: i < hoje || (i == hoje && pegouDiario),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (ganhou != null)
                Semantics(
                  container: true,
                  liveRegion: true,
                  label: tr('Você ganhou {premio}! Amanhã: {amanha}.', {
                    'premio': ganhou,
                    'amanha': PresenteDiario.premios[amanha].texto,
                  }),
                  excludeSemantics: true,
                  child: Text(
                    tr('Você ganhou {premio}!\nAmanhã: {amanha}.', {
                      'premio': ganhou,
                      'amanha': PresenteDiario.premios[amanha].texto,
                    }),
                    textAlign: TextAlign.center,
                    style: displayText(15, color: Palette.accent),
                  ),
                )
              else if (!pegou)
                ChunkyButton(
                  label: tr('Pegar presente'),
                  semanticLabel: pegouDiario
                      ? tr('Pegar presente')
                      : tr('Pegar o presente do dia {n}: {premio}', {
                          'n': hoje + 1,
                          'premio': PresenteDiario.premios[hoje].texto,
                        }),
                  icon: Icons.card_giftcard_rounded,
                  onTap: _pegar,
                )
              else
                Text(
                  tr('Presente de hoje já pego. Volte amanhã!'),
                  style: bodyText(14, color: Palette.textDim),
                ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  ganhou != null || pegou ? tr('Fechar') : tr('Depois'),
                  style: displayText(16, color: Palette.textDim),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 12 Christmas gifts: the open ones, today's, and the fur on the way.
class _Natal extends StatelessWidget {
  const _Natal({required this.store, required this.agora});
  final ProgressStore store;
  final DateTime agora;

  @override
  Widget build(BuildContext context) {
    final abertos = NatalDoCapi.abertos(store, agora);
    final faltam = NatalDoCapi.abrirParaRoupa - abertos;
    final tem = store.unlockedHats.contains(NatalDoCapi.roupa);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        children: [
          Text(
            tr('Natal do Capi'),
            style: displayText(18, color: Palette.accent),
          ),
          const SizedBox(height: 2),
          Text(
            faltam > 0 && !tem
                ? trN(
                    faltam,
                    'Abra mais {n} presente até 25/12 e ganhe a pelagem Neve. Faltar um dia não zera nada.',
                    'Abra mais {n} presentes até 25/12 e ganhe a pelagem Neve. Faltar um dia não zera nada.',
                  )
                : tr(
                    'Um presente a mais por dia, até 25/12. Faltar um dia não zera nada.',
                  ),
            textAlign: TextAlign.center,
            style: bodyText(12, color: Palette.textDim),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < NatalDoCapi.premios.length; i++)
                _Porta(
                  premio: NatalDoCapi.premio(store, i),
                  aberta: i < abertos,
                  hoje: i == abertos && NatalDoCapi.disponivel(store, agora),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Porta extends StatelessWidget {
  const _Porta({
    required this.premio,
    required this.aberta,
    required this.hoje,
  });
  final Recompensa premio;
  final bool aberta;
  final bool hoje;

  @override
  Widget build(BuildContext context) => Semantics(
    label: premio.texto,
    excludeSemantics: true,
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: hoje
            ? Palette.accent.withValues(alpha: 0.22)
            : const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hoje ? Palette.accent : const Color(0x33FFFFFF),
          width: hoje ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            aberta
                ? Icons.check_circle_rounded
                : premio.item != null
                ? Icons.checkroom_rounded
                : premio.ferramenta != null
                ? Icons.handyman_rounded
                : Icons.star_rounded,
            color: aberta ? Palette.good : Palette.accent,
            size: 22,
          ),
          if (!aberta && premio.item == null)
            Text(
              '${premio.quantidade}',
              style: displayText(11, color: Palette.text),
            ),
        ],
      ),
    ),
  );
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.icon, required this.texto});
  final IconData icon;
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      children: [
        Icon(icon, color: Palette.accent, size: 24),
        const SizedBox(width: 8),
        Expanded(
          child: Text(texto, style: bodyText(13, color: Palette.text)),
        ),
      ],
    ),
  );
}

class _Dia extends StatelessWidget {
  const _Dia({
    required this.numero,
    required this.premio,
    required this.hoje,
    required this.feito,
  });

  final int numero;
  final Recompensa premio;
  final bool hoje;
  final bool feito;

  @override
  Widget build(BuildContext context) => Container(
    width: 80,
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    decoration: BoxDecoration(
      color: hoje
          ? Palette.accent.withValues(alpha: 0.22)
          : const Color(0x14FFFFFF),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: hoje ? Palette.accent : const Color(0x33FFFFFF),
        width: hoje ? 2 : 1,
      ),
    ),
    child: Column(
      children: [
        Text(
          tr('Dia {n}', {'n': numero}),
          style: displayText(12, color: hoje ? Palette.accent : Palette.text),
        ),
        const SizedBox(height: 4),
        Icon(
          feito
              ? Icons.check_circle_rounded
              : premio.ferramenta != null
              ? Icons.handyman_rounded
              : Icons.star_rounded,
          color: feito ? Palette.good : Palette.accent,
          size: numero == 7 ? 30 : 24,
        ),
        const SizedBox(height: 2),
        Text(
          premio.texto,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: bodyText(12, color: Palette.text),
        ),
      ],
    ),
  );
}
