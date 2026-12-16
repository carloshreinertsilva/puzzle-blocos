import 'package:flutter/material.dart';

import '../core/daily_missions.dart';
import '../core/passe.dart';
import '../core/presente_diario.dart';
import '../core/presentes.dart';
import '../core/wardrobe.dart';
import '../l10n/idioma.dart';
import '../main.dart';
import '../ads/ad_service.dart';
import '../services/progress_store.dart';
import '../ui/palette.dart';
import '../ui/typography.dart';
import '../ui/bau_abertura.dart';
import '../ui/estrelas_voando.dart';
import '../ui/widgets.dart';
import '../ui/premio.dart';
import 'passe_sheet.dart';
import 'presente_dialog.dart';
import 'wardrobe_screen.dart';

/// Modal dialog showing the daily 3 missions, progress tracking, and the daily chest.
/// Stars in the daily bonus chest.
const bauBonusEstrelas = 5;

class DailyMissionsDialog extends StatefulWidget {
  const DailyMissionsDialog({super.key, required this.services});
  final AppServices services;

  static Future<void> show(BuildContext context, AppServices services) {
    return showDialog(
      context: context,
      builder: (_) => DailyMissionsDialog(services: services),
    );
  }

  @override
  State<DailyMissionsDialog> createState() => _DailyMissionsDialogState();
}

class _DailyMissionsDialogState extends State<DailyMissionsDialog> {
  final DateTime _today = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (!widget.services.store.isBonusChestClaimed(_today)) {
      widget.services.ads.offered(RewardPlacement.bonusChest);
    }
  }

  final _saldo = GlobalKey<SaldoEstrelasState>();
  final _bau = GlobalKey();

  Future<void> _claimMission(DailyMission m, Rect origem) async {
    widget.services.feedback.praise(2);
    final ok = await DailyMissionsManager.claimMission(
      widget.services.store,
      m,
      _today,
    );
    if (!ok || !mounted) return;
    setState(() {});
    _saldo.currentState?.receber(m.rewardStars, origem);
  }

  Future<void> _claimChest() async {
    final unlocked = await DailyMissionsManager.claimChest(
      widget.services.store,
      _today,
    );
    if (!mounted) return;
    setState(() {});
    // The stars wait until the chest's own show is over.
    const estrelas = DailyMissionsManager.chestStarsReward;
    _saldo.currentState?.segurar(estrelas);
    await showBauAbertura(
      context,
      widget.services,
      item: unlocked,
      estrelas: estrelas,
    );
    if (!mounted) return;
    _saldo.currentState?.lancar(estrelas, _retangulo(_bau));
  }

  Rect _retangulo(GlobalKey chave) => switch (chave.currentContext) {
    final c? => retanguloDe(c),
    null => Rect.zero,
  };

  void _abrirPresente() {
    final services = widget.services;
    final nav = Navigator.of(context);
    nav.pop();
    showPresente(nav.context, services);
  }

  /// One short line, with the full list a tap away.
  Widget _chestPoolLine(ProgressStore store) {
    final pool = Wardrobe.chestPool(store);
    if (pool.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          tr('Você já tem todos os itens do baú: ele dá 5 estrelas.'),
          textAlign: TextAlign.center,
          style: bodyText(14, color: Palette.text),
        ),
      );
    }
    return TextButton(
      onPressed: () => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1E1B4B),
          title: Text(
            tr('O que pode sair no baú'),
            style: displayText(17, color: Palette.text),
          ),
          content: SingleChildScrollView(
            child: Text(
              '${tr('Um destes itens que você ainda não tem, escolhido pelo dia. '
              'O baú é grátis e não se compra.')}\n\n'
              '${pool.map((c) => '• ${c.label} (${c.raridade.label})').join('\n')}',
              style: bodyText(15, color: Palette.text),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                tr('Ok'),
                style: displayText(14, color: Palette.accent),
              ),
            ),
          ],
        ),
      ),
      child: Text(
        tr('Pode sair 1 de {n} itens · Ver lista', {'n': pool.length}),
        style: bodyText(14, color: Palette.accent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    final store = services.store;
    final missions = DailyMissionsManager.missionsFor(store, _today);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 460),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        decoration: BoxDecoration(
          color: Palette.panel,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Palette.panelEdge, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 30,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cabecalho(),
            const SizedBox(height: 4),
            // The balance stays on screen: the claimed stars fly to it.
            Row(
              children: [
                SaldoEstrelas(key: _saldo, services: services),
                const Spacer(),
                _sequencia(store.missionsStreak(_today)),
              ],
            ),
            const SizedBox(height: 10),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The daily gift, if not taken yet today.
                    if (Presentes.disponivel(store, DateTime.now())) ...[
                      _presente(store),
                      const SizedBox(height: 8),
                    ],
                    for (final m in missions) ...[
                      _buildMissionCard(m, store),
                      const SizedBox(height: 8),
                    ],
                    _bauDoDia(store, missions),
                    if (services.ads.hasVideoAds) ...[
                      const SizedBox(height: 8),
                      _bauBonus(store),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            _atalhos(store),
          ],
        ),
      ),
    );
  }

  Widget _cabecalho() => Row(
    children: [
      const Icon(
        Icons.assignment_turned_in_rounded,
        color: Color(0xFF9DA5FF),
        size: 30,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Semantics(
          header: true,
          label: tr('Missões Diárias'),
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(tr('Missões Diárias'), style: displayText(24)),
          ),
        ),
      ),
      // Its own node: merged into the dialog's, it would lose its name.
      Semantics(
        container: true,
        button: true,
        label: tr('Fechar'),
        excludeSemantics: true,
        onTap: () => Navigator.of(context).pop(),
        child: IconButton(
          icon: const Icon(Icons.close_rounded, color: Palette.text, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    ],
  );

  Widget _sequencia(int dias) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(
        Icons.local_fire_department_rounded,
        color: Palette.accentDeep,
        size: 24,
      ),
      const SizedBox(width: 4),
      Text(
        trN(dias, '{n} dia', '{n} dias'),
        semanticsLabel: trN(
          dias,
          '{n} dia de sequência',
          '{n} dias de sequência',
        ),
        style: displayText(17),
      ),
    ],
  );

  Widget _presente(ProgressStore store) => Semantics(
    button: true,
    label: tr('Abrir o presente do dia'),
    excludeSemantics: true,
    onTap: _abrirPresente,
    child: GestureDetector(
      onTap: _abrirPresente,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          color: const Color(0x33FFC94D),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Palette.accent, width: 2),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.card_giftcard_rounded,
              color: Palette.accent,
              size: 30,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                tr('Presente do dia {n} esperando!', {
                  'n': PresenteDiario.dia(store, DateTime.now()) + 1,
                }),
                style: displayText(16),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 40,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Palette.accent,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Palette.darken(Palette.accent, 0.35),
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                tr('Abrir'),
                style: displayText(17, color: const Color(0xFF3A2200)),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// The day's chest: one step lit per mission done, then a big button.
  Widget _bauDoDia(ProgressStore store, List<DailyMission> missions) {
    final pronto = DailyMissionsManager.isChestAvailable(store, _today);
    final aberto = DailyMissionsManager.isChestClaimed(store, _today);
    final feitas = missions
        .where((m) => DailyMissionsManager.isCompleted(store, m, _today))
        .length;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: pronto ? const Color(0x33FFC94D) : const Color(0xFF1B2050),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: pronto ? Palette.accent : Palette.panelEdge,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CustomPaint(
                key: _bau,
                size: const Size.square(76),
                painter: BauPainter(
                  tampa: aberto ? 1 : 0,
                  brilho: pronto ? 0.8 : 0,
                  cor: Palette.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('Baú do Capi'), style: displayText(20)),
                    const SizedBox(height: 2),
                    Text(
                      aberto
                          ? tr('Aberto! Volte amanhã')
                          : pronto
                          ? tr('Pronto para abrir! (+5★ e um item)')
                          : tr('Complete as 3 missões ({n}/3)', {'n': feitas}),
                      style: bodyText(
                        15,
                        color: aberto
                            ? Palette.good
                            : pronto
                            ? Palette.accent
                            : Palette.text,
                      ),
                    ),
                    if (!aberto && !pronto) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (var i = 0; i < missions.length; i++)
                            Expanded(
                              child: Container(
                                height: 10,
                                margin: EdgeInsets.only(left: i == 0 ? 0 : 5),
                                decoration: BoxDecoration(
                                  color: i < feitas
                                      ? Palette.good
                                      : const Color(0x33FFFFFF),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (aberto)
                const Icon(
                  Icons.check_circle_rounded,
                  color: Palette.good,
                  size: 34,
                ),
            ],
          ),
          if (pronto) ...[
            const SizedBox(height: 10),
            ChunkyButton(
              label: tr('Abrir!'),
              semanticLabel: tr('Abrir Baú do Capi'),
              icon: Icons.lock_open_rounded,
              onTap: _claimChest,
            ),
          ],
          // No surprises: the chest shows every item it can give.
          if (!aberto) _chestPoolLine(store),
        ],
      ),
    );
  }

  /// Where the prizes go: the Passe and the wardrobe, always in reach.
  Widget _atalhos(ProgressStore store) {
    final prontas = PasseDoCapi.prontas(store, DateTime.now());
    return Row(
      children: [
        Expanded(
          child: _Atalho(
            icone: Icons.military_tech_rounded,
            texto: tr('Passe'),
            cor: Palette.darken(Palette.blocks[6], 0.2),
            rotulo: prontas > 0
                ? tr('Passe do Capi, {n} prêmios para pegar', {'n': prontas})
                : tr('Passe do Capi'),
            prontas: prontas,
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              showPasse(nav.context, widget.services);
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Atalho(
            icone: Icons.checkroom_rounded,
            texto: tr('Guarda-Roupa'),
            cor: Palette.blocks[5],
            rotulo: tr('Guarda-Roupa'),
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              WardrobeScreen.show(nav.context, widget.services);
            },
          ),
        ),
      ],
    );
  }

  /// Once a day, a short video gives a few stars. What it gives is shown
  /// up front: nothing random.
  Widget _bauBonus(ProgressStore store) {
    final aberto = store.isBonusChestClaimed(_today);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2050),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.panelEdge, width: 2),
      ),
      child: Row(
        children: [
          // The chest with its star: what is inside, before the video.
          SizedBox.square(
            dimension: 60,
            child: CustomPaint(
              painter: BauPainter(
                tampa: aberto ? 1 : 0,
                brilho: 0,
                cor: Palette.accent,
              ),
              child: aberto
                  ? null
                  : const Align(
                      alignment: Alignment(1.3, 1.2),
                      child: PilhaEstrelas(quantidade: 1, size: 34),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              container: true,
              label: aberto ? tr('Baú bônus aberto. Volte amanhã') : null,
              excludeSemantics: aberto,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Baú bônus'), style: displayText(18)),
                  const SizedBox(height: 2),
                  Text(
                    aberto ? tr('Aberto! Volte amanhã') : tr('Veja um vídeo'),
                    style: bodyText(
                      15,
                      color: aberto ? Palette.good : Palette.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (aberto)
            const Icon(
              Icons.check_circle_rounded,
              color: Palette.good,
              size: 34,
            )
          else
            SizedBox(
              key: _bonus,
              width: 112,
              child: ChunkyButton(
                label: '+$bauBonusEstrelas ★',
                semanticLabel: tr('Abrir baú bônus: +{n} estrelas com vídeo', {
                  'n': bauBonusEstrelas,
                }),
                icon: Icons.smart_display_rounded,
                color: Palette.good,
                textColor: const Color(0xFF0B3D1A),
                onTap: _abrirBauBonus,
              ),
            ),
        ],
      ),
    );
  }

  final _bonus = GlobalKey();
  bool _abrindoBonus = false;

  Future<void> _abrirBauBonus() async {
    final store = widget.services.store;
    if (_abrindoBonus || store.isBonusChestClaimed(_today)) return;
    _abrindoBonus = true;
    final origem = _retangulo(_bonus);
    try {
      final ok = await widget.services.ads.rewarded(
        context,
        RewardPlacement.bonusChest,
      );
      if (!ok || !mounted) return;
      await store.setBonusChestClaimed(_today);
      await store.addStars(bauBonusEstrelas);
      widget.services.feedback.praise(3);
      if (mounted) {
        _saldo.currentState?.receber(bauBonusEstrelas, origem);
        mostrarPremio(
          context,
          tr('+{n} ★ do baú extra!', {'n': bauBonusEstrelas}),
          icon: Icons.star_rounded,
        );
        setState(() {});
      }
    } finally {
      _abrindoBonus = false;
    }
  }

  Widget _buildMissionCard(DailyMission m, ProgressStore store) {
    final pronta = DailyMissionsManager.isCompleted(store, m, _today);
    final pega = DailyMissionsManager.isClaimed(store, m, _today);
    final resgatar = pronta && !pega;
    final (icone, cor) = switch (m.type) {
      DailyMissionType.clearLines => (
        Icons.table_rows_rounded,
        Palette.blocks[4],
      ),
      DailyMissionType.makeCombos => (Icons.bolt_rounded, Palette.blocks[1]),
      DailyMissionType.playLevels => (Icons.flag_rounded, Palette.blocks[3]),
      DailyMissionType.playEndless => (
        Icons.all_inclusive_rounded,
        Palette.blocks[6],
      ),
      DailyMissionType.playBlitz => (Icons.timer_rounded, Palette.blocks[0]),
      DailyMissionType.playTower => (
        Icons.location_city_rounded,
        Palette.blocks[5],
      ),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: resgatar
            ? const Color(0x3351CF66)
            : pega
            ? const Color(0x11FFFFFF)
            : const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: resgatar ? Palette.good : const Color(0x1FFFFFFF),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: pega ? Palette.darken(cor, 0.55) : cor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icone,
                  color: pega ? Colors.white60 : Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  m.description,
                  style: displayText(
                    17,
                    color: pega ? Palette.textDim : Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (pega)
                Semantics(
                  label: tr('Concluída'),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Palette.good,
                    size: 34,
                  ),
                )
              else if (!resgatar) ...[
                // What it pays, next to what it asks.
                Text(
                  '+${m.rewardStars}',
                  style: displayText(20, color: Palette.accent),
                ),
                const SizedBox(width: 3),
                const PilhaEstrelas(quantidade: 1, size: 26),
              ],
            ],
          ),
          if (resgatar) ...[
            const SizedBox(height: 10),
            Builder(
              builder: (botao) => ChunkyButton(
                label: tr('Resgatar +{n}', {'n': m.rewardStars}),
                semanticLabel: tr('Resgatar {n} estrelas', {
                  'n': m.rewardStars,
                }),
                icon: Icons.star_rounded,
                color: Palette.good,
                textColor: const Color(0xFF0B3D1A),
                onTap: () => _claimMission(m, retanguloDe(botao)),
              ),
            ),
          ] else if (!pega) ...[
            const SizedBox(height: 10),
            _barra(store.dailyMissionProgress(_today, m.index), m.target, cor),
          ],
        ],
      ),
    );
  }

  /// The progress, with the count written over the bar.
  Widget _barra(int feito, int alvo, Color cor) => ClipRRect(
    borderRadius: BorderRadius.circular(11),
    child: SizedBox(
      height: 22,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0x66000000)),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: (feito / alvo).clamp(0.0, 1.0),
            child: ColoredBox(color: Palette.darken(cor, 0.15)),
          ),
          Center(
            child: Text(
              '${formatInt(feito)} / ${formatInt(alvo)}',
              style: displayText(14, color: Colors.white, shadows: textDrop),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A shortcut at the bottom; a badge counts the rewards waiting.
class _Atalho extends StatelessWidget {
  const _Atalho({
    required this.icone,
    required this.texto,
    required this.rotulo,
    required this.cor,
    required this.onTap,
    this.prontas = 0,
  });
  final IconData icone;
  final String texto;

  /// What a screen reader says.
  final String rotulo;
  final Color cor;
  final int prontas;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      ChunkyButton(
        label: texto,
        semanticLabel: rotulo,
        icon: icone,
        color: cor,
        textColor: Colors.white,
        onTap: onTap,
      ),
      if (prontas > 0)
        Positioned(
          top: -8,
          right: -4,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Container(
                constraints: const BoxConstraints(minWidth: 28),
                height: 28,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFD63031),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  '$prontas',
                  style: displayText(15, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
