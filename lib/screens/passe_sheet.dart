import 'package:flutter/material.dart';

import '../core/passe.dart';
import '../core/wardrobe.dart';
import '../l10n/idioma.dart';
import '../main.dart';
import '../services/analytics.dart';
import '../services/progress_store.dart';
import '../shop/loja_service.dart';
import '../shop/produtos.dart';
import '../ui/capi.dart';
import '../ui/estrelas_voando.dart';
import '../ui/palette.dart';
import '../ui/recompensa_arte.dart';
import '../ui/typography.dart';
import '../ui/widgets.dart';

/// The Passe do Capi: this season's track, free and premium rewards side by
/// side, every reward visible from the start.
Future<void> showPasse(BuildContext context, AppServices services) {
  Analytics.event('screen_open', {'screen': 'passe'});
  // Almost the whole screen, below the status bar (the sheet itself does
  // not see that padding).
  final tela = MediaQuery.of(context);
  final altura = tela.size.height - tela.padding.top - 12;
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Palette.panel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _Passe(services: services, altura: altura),
  );
}

/// A season item and where on the track it comes from.
typedef _ItemDaTemporada = ({Cosmetic item, String origem});

class _Passe extends StatefulWidget {
  const _Passe({required this.services, required this.altura});
  final AppServices services;
  final double altura;

  @override
  State<_Passe> createState() => _PasseState();
}

class _PasseState extends State<_Passe> {
  bool _comprando = false;
  String? _aviso;

  /// The season item Capi is trying on in the highlight.
  String? _provando;

  ProgressStore get _store => widget.services.store;
  LojaService get _loja => widget.services.loja;

  /// Height of one level on the track: taller with a button to claim.
  static const _alturaNivel = 104.0;
  static const _alturaPronto = 142.0;

  final _saldo = GlobalKey<SaldoEstrelasState>();

  /// Width of the track's middle column (the line, the levels and Capi).
  static const _larguraTrilha = 50.0;

  @override
  void initState() {
    super.initState();
    _loja.addListener(_mudou);
    if (!_loja.disponivel) _loja.iniciar();
  }

  @override
  void dispose() {
    _loja.removeListener(_mudou);
    super.dispose();
  }

  void _mudou() {
    if (mounted) setState(() {});
  }

  Future<void> _pegar(int n, Rect origem, {required bool premium}) async {
    final agora = DateTime.now();
    final ok = await PasseDoCapi.pegar(
      _store,
      agora,
      n,
      trilhaPremium: premium,
    );
    if (!ok || !mounted) return;
    final nivel = PasseDoCapi.trilha(agora)[n - 1];
    _ganhou([premium ? nivel.premium : nivel.gratis], origem);
  }

  Future<void> _pegarTudo(Rect origem) async {
    final premios = await PasseDoCapi.pegarTudo(_store, DateTime.now());
    if (premios.isEmpty || !mounted) return;
    _ganhou(premios, origem);
  }

  /// Shows the prizes big and sends the stars flying to the balance.
  void _ganhou(List<Recompensa> premios, Rect origem) {
    widget.services.feedback.praise(premios.length > 1 ? 3 : 2);
    setState(() {});
    mostrarGanho(context, premios);
    for (final r in premios) {
      if (r.item == null && r.ferramenta == null) {
        _saldo.currentState?.receber(r.quantidade, origem);
      }
    }
  }

  Future<void> _comprar() async {
    if (_comprando) return;
    setState(() => _comprando = true);
    final r = await _loja.comprar(Produto.passeCapi);
    if (!mounted) return;
    if (r == ResultadoCompra.ok) {
      if (_exclusivo case final item?) {
        mostrarGanho(context, [Recompensa.item(item.id)]);
      }
    }
    setState(() {
      _comprando = false;
      _aviso = switch (r) {
        ResultadoCompra.ok => switch (_exclusivo) {
          final item? => tr(
            'Trilha premium liberada! {item} já está no Capi.',
            {'item': item.label},
          ),
          null => tr('Trilha premium liberada! Pegue seus prêmios.'),
        },
        ResultadoCompra.pendente => tr(
          'Pagamento pendente: a trilha libera quando ele for aprovado.',
        ),
        ResultadoCompra.cancelada => null,
        _ => tr('Não deu para comprar agora. Tente de novo mais tarde.'),
      };
    });
  }

  /// This month's item that comes with the premium track, if any.
  Cosmetic? get _exclusivo => switch (PasseDoCapi.tema(DateTime.now())) {
    TemaTemporada(naCompra: final id?) => Wardrobe.byId(id),
    _ => null,
  };

  /// The season's items, with where each one comes from.
  List<_ItemDaTemporada> _itensDaTemporada(DateTime agora) {
    final tema = PasseDoCapi.tema(agora);
    if (tema == null) return const [];
    final out = <_ItemDaTemporada>[];
    if (tema.naCompra case final id?) {
      if (Wardrobe.byId(id) case final c?) {
        out.add((item: c, origem: tr('na hora, com o premium')));
      }
    }
    for (final MapEntry(key: n, value: id) in tema.premium.entries) {
      if (Wardrobe.byId(id) case final c?) {
        out.add((item: c, origem: tr('nível {n} premium', {'n': n})));
      }
    }
    for (final MapEntry(key: n, value: id) in tema.gratis.entries) {
      if (Wardrobe.byId(id) case final c?) {
        out.add((item: c, origem: tr('nível {n} grátis', {'n': n})));
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final agora = DateTime.now();
    final tema = PasseDoCapi.tema(agora);
    final temporada = PasseDoCapi.temporada(agora);
    final nivel = PasseDoCapi.nivel(_store, agora);
    final pontos = PasseDoCapi.pontos(_store, agora);
    final premium = PasseDoCapi.premium(_store, agora);
    final porNivel = PasseDoCapi.pontosPorNivel;
    final dentro = nivel >= PasseDoCapi.niveis ? porNivel : pontos % porNivel;
    final itens = _itensDaTemporada(agora);

    final prontas = PasseDoCapi.prontas(_store, agora);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.altura),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.military_tech_rounded,
                    color: Palette.accent,
                    size: 30,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Semantics(
                      header: true,
                      label: tr('Passe do Capi'),
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          tr('Passe do Capi'),
                          style: displayText(24),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Always on screen: the claimed stars fly to it.
                  SaldoEstrelas(key: _saldo, services: widget.services),
                  Semantics(
                    button: true,
                    label: tr('Fechar'),
                    excludeSemantics: true,
                    onTap: () => Navigator.of(context).pop(),
                    child: IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Palette.text,
                        size: 28,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
              // Everything else scrolls. Not a lazy list: every level is
              // built, so the screen reader (and the browser tests) can
              // find any of them.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _contagem(agora, tema, temporada),
                      const SizedBox(height: 6),
                      _progresso(nivel, dentro, porNivel),
                      if (itens.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _destaque(itens),
                      ],
                      const SizedBox(height: 10),
                      premium ? _premiumAtivo() : _premiumCta(agora),
                      if (_aviso != null) ...[
                        const SizedBox(height: 6),
                        _texto(_aviso!, bodyText(15, color: Palette.good)),
                      ],
                      const SizedBox(height: 12),
                      _cabecalhoTrilha(premium),
                      const SizedBox(height: 6),
                      for (var n = 1; n <= PasseDoCapi.niveis; n++)
                        _linha(n, nivel, premium),
                    ],
                  ),
                ),
              ),
              // Prizes waiting anywhere on the track: one button, always
              // in reach.
              if (prontas > 0) ...[
                const SizedBox(height: 8),
                Builder(
                  builder: (botao) => ChunkyButton(
                    label: trN(
                      prontas,
                      'Resgatar {n} prêmio',
                      'Resgatar {n} prêmios',
                    ),
                    icon: Icons.redeem_rounded,
                    color: Palette.good,
                    textColor: const Color(0xFF0B3D1A),
                    onTap: () => _pegarTudo(retanguloDe(botao)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Text the screen reader (and the browser tests) can find.
  Widget _texto(String text, TextStyle style) => Semantics(
    container: true,
    label: text,
    excludeSemantics: true,
    child: Text(text, textAlign: TextAlign.center, style: style),
  );

  /// The season's name and how long it still runs (hours on its last day).
  Widget _contagem(DateTime agora, TemaTemporada? tema, int temporada) {
    final ultimoDia = PasseDoCapi.ultimoDia(agora);
    final String texto;
    if (ultimoDia) {
      final h = PasseDoCapi.horasRestantes(agora);
      texto = tema != null
          ? trN(
              h,
              'Temporada {tema} · termina em {n} hora',
              'Temporada {tema} · termina em {n} horas',
              {'tema': tema.nome},
            )
          : trN(
              h,
              'Temporada {t} · termina em {n} hora',
              'Temporada {t} · termina em {n} horas',
              {'t': temporada},
            );
    } else {
      final dias = PasseDoCapi.diasRestantes(agora);
      texto = tema != null
          ? trN(
              dias,
              'Temporada {tema} · termina em {n} dia',
              'Temporada {tema} · termina em {n} dias',
              {'tema': tema.nome},
            )
          : trN(
              dias,
              'Temporada {t} · termina em {n} dia',
              'Temporada {t} · termina em {n} dias',
              {'t': temporada},
            );
    }
    final cor = ultimoDia ? Palette.accentDeep : Palette.text;
    return Semantics(
      container: true,
      label: texto,
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.timer_outlined, size: 16, color: cor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bodyText(14, color: cor),
            ),
          ),
        ],
      ),
    );
  }

  /// The level reached and the points toward the next one.
  Widget _progresso(int nivel, int dentro, int porNivel) {
    final completo = nivel >= PasseDoCapi.niveis;
    return Column(
      children: [
        _texto(
          tr('Nível {n} de {total}', {'n': nivel, 'total': PasseDoCapi.niveis}),
          displayText(20, color: Palette.accent),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            height: 22,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LinearProgressIndicator(
                  value: dentro / porNivel,
                  backgroundColor: const Color(0x33FFFFFF),
                  color: Palette.accentDeep,
                ),
                Center(
                  child: Text(
                    completo ? tr('Completo!') : '$dentro / $porNivel',
                    style: displayText(14, shadows: textDrop),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          completo
              ? tr('Passe completo nesta temporada!')
              : tr('Ganhe estrelas jogando para subir de nível!'),
          textAlign: TextAlign.center,
          style: bodyText(14, color: Palette.text),
        ),
      ],
    );
  }

  /// The season's items, Capi trying on the one picked (the rarest first).
  Widget _destaque(List<_ItemDaTemporada> itens) {
    final escolhido = itens.firstWhere(
      (e) => e.item.id == _provando,
      orElse: () => itens.reduce(
        (a, b) => b.item.raridade.index >= a.item.raridade.index ? b : a,
      ),
    );
    final item = escolhido.item;
    final tem = _store.unlockedHats.contains(item.id);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: item.raridade.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: item.raridade.color, width: 1.6),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Capi(
                size: 84,
                mood: CapiMood.cheer,
                look: CapiLook.of(_store).wearing(item),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      container: true,
                      label: tr('{item}, {raridade}: {origem}', {
                        'item': item.label,
                        'raridade': item.raridade.label.toLowerCase(),
                        'origem': escolhido.origem,
                      }),
                      excludeSemantics: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: displayText(19, color: item.raridade.color),
                          ),
                          Text(
                            tem
                                ? tr('{raridade} · já é seu', {
                                    'raridade': item.raridade.label,
                                  })
                                : '${item.raridade.label} · ${escolhido.origem}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: bodyText(14, color: Palette.text),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final e in itens) _miniatura(e, e.item == item),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            tr('Só neste mês. Depois, é seu para sempre.'),
            textAlign: TextAlign.center,
            style: bodyText(14, color: Palette.text),
          ),
        ],
      ),
    );
  }

  /// One season item to try on Capi.
  Widget _miniatura(_ItemDaTemporada e, bool escolhido) {
    void provar() {
      setState(() => _provando = e.item.id);
      Analytics.event('passe_provar', {'item': e.item.id});
    }

    return Semantics(
      button: true,
      selected: escolhido,
      label: tr('Ver {item} no Capi', {'item': e.item.label}),
      excludeSemantics: true,
      onTap: provar,
      child: GestureDetector(
        onTap: provar,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: escolhido
                ? e.item.raridade.color.withValues(alpha: 0.3)
                : const Color(0x14FFFFFF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: e.item.raridade.color,
              width: escolhido ? 2 : 1,
            ),
          ),
          child: CustomPaint(
            painter: CapiPainter(
              mood: CapiMood.happy,
              t: 0,
              hat: const CapiLook().wearing(e.item).hat,
              look: const CapiLook().wearing(e.item),
            ),
          ),
        ),
      ),
    );
  }

  /// What the premium track gives every day, while it is on.
  Widget _vantagens() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _vantagem(
        Icons.lightbulb_rounded,
        trN(
          PasseDoCapi.dicasExtras,
          '+{n} dica grátis em cada partida',
          '+{n} dicas grátis em cada partida',
        ),
      ),
      _vantagem(
        Icons.calendar_today_rounded,
        tr('Estrelas em dobro no Desafio diário'),
      ),
    ],
  );

  Widget _vantagem(IconData icone, String texto) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      children: [
        Icon(icone, size: 18, color: Palette.accent),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            texto,
            maxLines: 2,
            style: bodyText(14, color: Palette.text),
          ),
        ),
      ],
    ),
  );

  Widget _premiumAtivo() => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: Palette.accent.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Palette.accent.withValues(alpha: 0.6)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Premium ativo nesta temporada'),
          style: displayText(16, color: Palette.accent),
        ),
        _vantagens(),
      ],
    ),
  );

  Widget _premiumCta(DateTime agora) {
    if (!_loja.existe) {
      return Text(
        tr('A trilha premium sai no app Android (Google Play).'),
        textAlign: TextAlign.center,
        style: bodyText(14, color: Palette.text),
      );
    }
    final preco = _loja.preco(Produto.passeCapi);
    final naHora = PasseDoCapi.naHora(_store, agora);
    final total = PasseDoCapi.totalPremium(agora);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Palette.accent.withValues(alpha: 0.18),
            Palette.accentDeep.withValues(alpha: 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Palette.accent.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // What comes the moment it is bought: the premium rewards of the
          // levels already reached and the month's item.
          _texto(
            naHora.vazio
                ? tr('Premium na temporada: {premios}.', {
                    'premios': total.texto,
                  })
                : tr('Comprando agora, você recebe na hora: {premios}.', {
                    'premios': naHora.texto,
                  }),
            displayText(16, color: Palette.accent),
          ),
          const SizedBox(height: 4),
          _vantagens(),
          const SizedBox(height: 6),
          // The store was slow (App Review's sandbox, a bad connection): the
          // button still buys, asking the store again first.
          if (!_loja.disponivel)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                _loja.carregando
                    ? tr('Conectando à loja...')
                    : tr(
                        'A loja não respondeu agora. Toque no botão para '
                        'tentar de novo.',
                      ),
                textAlign: TextAlign.center,
                style: bodyText(14, color: Palette.text),
              ),
            ),
          ChunkyButton(
            label: _comprando
                ? tr('Abrindo…')
                : PasseDoCapi.precoLancamento(agora)
                ? tr('Premium · {preco} (lançamento)', {'preco': preco})
                : tr('Liberar premium · {preco}', {'preco': preco}),
            semanticLabel: tr('Liberar a trilha premium do Passe por {preco}', {
              'preco': preco,
            }),
            icon: Icons.workspace_premium_rounded,
            onTap: _comprando ? null : _comprar,
          ),
        ],
      ),
    );
  }

  Widget _cabecalhoTrilha(bool premium) => Row(
    children: [
      Expanded(
        child: Text(
          tr('Grátis'),
          textAlign: TextAlign.center,
          style: displayText(16, color: Palette.text),
        ),
      ),
      const SizedBox(width: _larguraTrilha),
      Expanded(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!premium) ...[
              const Icon(Icons.lock_rounded, size: 17, color: Palette.accent),
              const SizedBox(width: 3),
            ],
            Text(tr('Premium'), style: displayText(16, color: Palette.accent)),
          ],
        ),
      ),
    ],
  );

  /// One level: the free reward, the track with the level (Capi stands on
  /// the one being worked toward) and the premium reward.
  Widget _linha(int n, int nivel, bool premium) {
    final alcancado = n <= nivel;
    final aqui = n == nivel + 1;
    final nivelPasse = PasseDoCapi.trilha(DateTime.now())[n - 1];
    final hoje = DateTime.now();
    final alta =
        PasseDoCapi.podePegar(_store, hoje, n, trilhaPremium: false) ||
        PasseDoCapi.podePegar(_store, hoje, n, trilhaPremium: true);
    final altura = alta ? _alturaPronto : _alturaNivel;
    const linhaFeita = Palette.accent;
    const linhaFalta = Color(0x33FFFFFF);
    return SizedBox(
      height: altura,
      child: Row(
        children: [
          Expanded(
            child: _celula(n, nivelPasse.gratis, premium: false, aberta: true),
          ),
          SizedBox(
            width: _larguraTrilha,
            child: ExcludeSemantics(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // The track line: above the level, then below it.
                  Positioned(
                    top: 0,
                    bottom: altura / 2,
                    child: Container(
                      width: 4,
                      color: n == 1
                          ? Colors.transparent
                          : (alcancado ? linhaFeita : linhaFalta),
                    ),
                  ),
                  Positioned(
                    top: altura / 2,
                    bottom: 0,
                    child: Container(
                      width: 4,
                      color: n == PasseDoCapi.niveis
                          ? Colors.transparent
                          : (n < nivel ? linhaFeita : linhaFalta),
                    ),
                  ),
                  if (aqui)
                    const Capi(size: 50, mood: CapiMood.cheer)
                  else
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: alcancado ? Palette.accent : Palette.panel,
                        border: Border.all(
                          color: alcancado ? Palette.accent : linhaFalta,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        '$n',
                        style: displayText(
                          17,
                          color: alcancado
                              ? const Color(0xFF3A2200)
                              : Palette.text,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _celula(
              n,
              nivelPasse.premium,
              premium: true,
              aberta: premium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _celula(
    int n,
    Recompensa r, {
    required bool premium,
    required bool aberta,
  }) {
    final agora = DateTime.now();
    final temporada = PasseDoCapi.temporada(agora);
    final pegou = _store.passClaimed(temporada, n, premium: premium);
    final pode = PasseDoCapi.podePegar(
      _store,
      agora,
      n,
      trilhaPremium: premium,
    );
    final item = r.item == null ? null : Wardrobe.byId(r.item!);
    final estado = pegou
        ? tr('já pego')
        : pode
        ? tr('pegar')
        : !aberta
        ? tr('bloqueado')
        : tr('nível {n}', {'n': n});
    final borda = pode
        ? Palette.good
        : item?.raridade.color ??
              (premium
                  ? Palette.accent.withValues(alpha: 0.5)
                  : const Color(0x33FFFFFF));
    final fundo = pode
        ? Palette.good.withValues(alpha: 0.2)
        : premium
        ? Palette.accent.withValues(alpha: 0.1)
        : const Color(0x18FFFFFF);

    // The prize itself, big; its name; and, once reached, the button.
    final celula = Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borda, width: pode ? 2.5 : 1.5),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: pegou ? 0.45 : 1,
                  child: ArteRecompensa(r, size: 54),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    r.texto,
                    maxLines: 1,
                    style: displayText(
                      15,
                      color: pegou ? Palette.textDim : Colors.white,
                    ),
                  ),
                ),
                if (pode) ...[
                  const SizedBox(height: 5),
                  Container(
                    height: 34,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Palette.good,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Palette.darken(Palette.good, 0.45),
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tr('Resgatar'),
                        style: displayText(17, color: const Color(0xFF0B3D1A)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (pegou)
            const Positioned(
              top: 0,
              right: 0,
              child: Icon(
                Icons.check_circle_rounded,
                color: Palette.good,
                size: 28,
              ),
            )
          else if (!aberta)
            const Positioned(
              top: 0,
              right: 0,
              child: Icon(Icons.lock_rounded, color: Palette.accent, size: 20),
            ),
        ],
      ),
    );

    return Builder(
      builder: (caixa) {
        void pegar() => _pegar(n, retanguloDe(caixa), premium: premium);
        return Semantics(
          button: pode,
          label: premium
              ? tr('Nível {n} premium: {premio}, {estado}', {
                  'n': n,
                  'premio': r.texto,
                  'estado': estado,
                })
              : tr('Nível {n} grátis: {premio}, {estado}', {
                  'n': n,
                  'premio': r.texto,
                  'estado': estado,
                }),
          excludeSemantics: true,
          onTap: pode ? pegar : null,
          child: GestureDetector(
            onTap: pode ? pegar : null,
            child: RepaintBoundary(child: celula),
          ),
        );
      },
    );
  }
}
