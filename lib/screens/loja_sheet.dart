import 'package:flutter/material.dart';

import '../core/hats.dart';
import '../core/ofertas.dart';
import '../core/passe.dart';
import '../l10n/idioma.dart';
import '../main.dart';
import '../services/plataforma.dart';
import '../services/analytics.dart';
import '../services/progress_store.dart';
import '../shop/loja_service.dart';
import '../shop/produtos.dart';
import '../ui/aviso_flutuante.dart';
import '../ui/capi.dart';
import '../ui/ofertas_do_dia.dart';
import '../ui/palette.dart';
import '../ui/restaurar_compras.dart';
import '../ui/typography.dart';
import '../ui/widgets.dart';
import 'passe_sheet.dart';

/// The shop: the starter pack (first days only), removing ads, star packs
/// and the tool kit. Payment is all Google Play's; nothing is random.
Future<void> showLoja(BuildContext context, AppServices services) {
  Analytics.event('screen_open', {'screen': 'loja'});
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Palette.panel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => ComFechar(child: _Loja(services: services)),
  );
}

class _Loja extends StatefulWidget {
  const _Loja({required this.services});
  final AppServices services;

  @override
  State<_Loja> createState() => _LojaState();
}

class _LojaState extends State<_Loja> {
  Produto? _comprando;
  bool _restaurando = false;

  LojaService get _loja => widget.services.loja;
  ProgressStore get _store => widget.services.store;

  @override
  void initState() {
    super.initState();
    _loja.addListener(_mudou);
    // The store did not answer at the opening: ask again now.
    if (!_loja.disponivel) _loja.iniciar();
    _comecarBoasVindas();
  }

  /// The welcome offer starts on the menu, with Capi telling about it, but
  /// only once the store answered there. A player who opens the shop first
  /// (or when the store was slow on the menu) finds it here all the same.
  Future<void> _comecarBoasVindas() async {
    final agora = DateTime.now();
    if (!OfertaBoasVindas.podeComecar(
      _store,
      agora,
      pacoteInicialNoAr: Entrega.mostraPacoteInicial(_store, agora),
    )) {
      return;
    }
    await _store.comecarOfertaBoasVindas(agora);
    Analytics.event('oferta', {'tipo': 'boas_vindas'});
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _loja.removeListener(_mudou);
    super.dispose();
  }

  void _mudou() {
    if (mounted) setState(() {});
  }

  Future<void> _comprar(Produto produto) async {
    if (_comprando != null) return;
    widget.services.feedback.click();
    setState(() => _comprando = produto);
    final resultado = await _loja.comprar(produto);
    if (!mounted) return;
    setState(() => _comprando = null);
    final aviso = switch (resultado) {
      ResultadoCompra.ok => tr('Pronto! {produto} é seu.', {
        'produto': produto.nome,
      }),
      ResultadoCompra.pendente => tr(
        'Pagamento pendente. Assim que for aprovado, entregamos na hora.',
      ),
      ResultadoCompra.erro => tr('Não deu certo agora. Tente de novo.'),
      ResultadoCompra.indisponivel => tr(
        'A loja não está disponível agora. Tente mais tarde.',
      ),
      ResultadoCompra.cancelada => null,
    };
    if (resultado == ResultadoCompra.ok) widget.services.feedback.praise(3);
    // Above the sheet: a snack bar would stay hidden behind it.
    if (aviso != null) avisoFlutuante(context, aviso);
  }

  Future<void> _restaurar() async {
    if (_restaurando) return;
    setState(() => _restaurando = true);
    await restaurarCompras(context, widget.services);
    if (mounted) setState(() => _restaurando = false);
  }

  @override
  Widget build(BuildContext context) {
    final agora = DateTime.now();
    final pacote = Entrega.mostraPacoteInicial(_store, agora);
    final boasVindas = !pacote && OfertaBoasVindas.noAr(_store, agora);
    final semAnuncios = _store.adsRemoved;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // Room above to tap outside and close.
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedTitle(tr('Loja do Capi'), size: 28),
              const SizedBox(height: 6),
              if (!_loja.disponivel) _semResposta(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star_rounded, color: Palette.accent),
                  const SizedBox(width: 4),
                  Text(
                    tr('Você tem {n} estrelas', {'n': formatInt(_store.stars)}),
                    style: bodyText(14, color: Palette.textDim),
                  ),
                ],
              ),
              // Restoring one-time purchases (a new phone, the app
              // reinstalled): at the top, where it is found without scrolling.
              Semantics(
                button: true,
                label: tr('Restaurar compras'),
                excludeSemantics: true,
                onTap: _restaurando ? null : _restaurar,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    onPressed: _restaurando ? null : _restaurar,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Palette.text,
                      side: const BorderSide(color: Palette.accent, width: 1.5),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(
                      Icons.restore_rounded,
                      size: 20,
                      color: Palette.accent,
                    ),
                    label: Text(
                      _restaurando
                          ? tr('Verificando…')
                          : tr('Restaurar compras'),
                      style: displayText(16, color: Palette.text),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              if (pacote) ...[
                _Destaque(
                  produto: Produto.pacoteInicial,
                  preco: _loja.preco(Produto.pacoteInicial),
                  etiqueta: _restante(agora),
                  chapeu: CapiHat.fundador,
                  comprando: _comprando == Produto.pacoteInicial,
                  onComprar: () => _comprar(Produto.pacoteInicial),
                ),
                const SizedBox(height: 12),
              ],
              if (boasVindas) ...[
                _Destaque(
                  produto: Produto.ofertaBoasVindas,
                  preco: _loja.preco(Produto.ofertaBoasVindas),
                  etiqueta: _acabaEm(OfertaBoasVindas.restante(_store, agora)),
                  chapeu: null,
                  comprando: _comprando == Produto.ofertaBoasVindas,
                  onComprar: () => _comprar(Produto.ofertaBoasVindas),
                ),
                const SizedBox(height: 12),
              ],
              _Cofrinho(
                guardadas: _store.cofrinho,
                preco: _loja.preco(Produto.cofrinho),
                comprando: _comprando == Produto.cofrinho,
                onQuebrar: () => _comprar(Produto.cofrinho),
              ),
              const SizedBox(height: 12),
              // Today's offers: the legendary item of the day on top.
              OfertasDoDia(services: widget.services),
              const SizedBox(height: 12),
              if (!semAnuncios)
                _Destaque(
                  produto: Produto.removerAnuncios,
                  preco: _loja.preco(Produto.removerAnuncios),
                  chapeu: CapiHat.vip,
                  comprando: _comprando == Produto.removerAnuncios,
                  onComprar: () => _comprar(Produto.removerAnuncios),
                )
              else
                // Bought (alone or in the starter pack): named after the
                // product, so it is still found in the list.
                _Linha(
                  icone: Icons.check_circle_rounded,
                  cor: Palette.good,
                  titulo: tr('{produto}: já é seu', {
                    'produto': Produto.removerAnuncios.nome,
                  }),
                  subtitulo:
                      _store.owns(Produto.pacoteInicial.id) &&
                          !_store.owns(Produto.removerAnuncios.id)
                      ? tr(
                          'Veio no Pacote Inicial: sem anúncios entre fases. '
                          'Obrigado por apoiar o CapiBlocks!',
                        )
                      : tr(
                          'Sem anúncios entre fases. Obrigado por apoiar o '
                          'CapiBlocks!',
                        ),
                ),
              const SizedBox(height: 10),
              // The pass has its own screen, with every reward shown.
              Semantics(
                button: true,
                label: tr('Abrir o Passe do Capi'),
                excludeSemantics: true,
                onTap: _abrirPasse,
                child: GestureDetector(
                  onTap: _abrirPasse,
                  child: _Linha(
                    icone: Icons.military_tech_rounded,
                    cor: Palette.accent,
                    titulo: tr('Passe do Capi'),
                    subtitulo: PasseDoCapi.premium(_store, DateTime.now())
                        ? tr(
                            'Premium liberado nesta temporada. Toque para ver.',
                          )
                        : tr(
                            'Trilha premium da temporada: {preco}. '
                            'Toque para ver.',
                            {'preco': _loja.preco(Produto.passeCapi)},
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(tr('Estrelas'), style: displayText(20)),
              ),
              const SizedBox(height: 8),
              for (final p in [
                Produto.estrelas150,
                Produto.estrelas400,
                Produto.estrelas1000,
              ])
                _Item(
                  produto: p,
                  icone: Icons.star_rounded,
                  cor: Palette.accent,
                  preco: _loja.preco(p),
                  comprando: _comprando == p,
                  onComprar: () => _comprar(p),
                ),
              _Item(
                produto: Produto.kitFerramentas,
                icone: Icons.handyman_rounded,
                cor: Palette.blocks[4],
                preco: _loja.preco(Produto.kitFerramentas),
                comprando: _comprando == Produto.kitFerramentas,
                onComprar: () => _comprar(Produto.kitFerramentas),
              ),
              const SizedBox(height: 8),
              Text(
                noIPhone
                    ? tr(
                        'O pagamento é feito pela App Store. Nada aqui é '
                        'sorteio: você sempre sabe o que está comprando.',
                      )
                    : noAndroid
                    ? tr(
                        'O pagamento é feito pelo Google Play. Nada aqui é '
                        'sorteio: você sempre sabe o que está comprando.',
                      )
                    // The browser tests' simulated shop names no store.
                    : tr(
                        'Nada aqui é sorteio: você sempre sabe o que está '
                        'comprando.',
                      ),
                textAlign: TextAlign.center,
                style: bodyText(12, color: Palette.textDim),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The store has not answered: the items stay listed, with our prices,
  /// and the player can ask again.
  Widget _semResposta() {
    final carregando = _loja.carregando;
    final texto = carregando
        ? tr('Conectando à loja...')
        : noIPhone
        ? tr(
            'A App Store não respondeu agora. Confira a internet e tente de novo.',
          )
        : tr(
            'O Google Play não respondeu agora. Confira a internet e tente de novo.',
          );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Semantics(
            container: true,
            label: texto,
            excludeSemantics: true,
            child: Text(
              texto,
              textAlign: TextAlign.center,
              style: bodyText(13, color: Palette.textDim),
            ),
          ),
          if (!carregando)
            TextButton(
              onPressed: () {
                widget.services.feedback.click();
                _loja.iniciar();
              },
              child: Text(
                tr('Tentar de novo'),
                style: displayText(16, color: Palette.accent),
              ),
            ),
        ],
      ),
    );
  }

  void _abrirPasse() {
    final services = widget.services;
    final nav = Navigator.of(context);
    nav.pop();
    showPasse(nav.context, services);
  }

  String _restante(DateTime agora) {
    final inicio = _store.firstOpenAt ?? agora;
    final falta = inicio.add(ofertaPacoteInicial).difference(agora);
    // The phone's date set back before the install: never more than the
    // offer's whole length.
    return _acabaEm(falta > ofertaPacoteInicial ? ofertaPacoteInicial : falta);
  }

  /// How long a limited offer still lasts. Not named after the welcome
  /// offer: on the starter pack that read as if it were the other product.
  static String _acabaEm(Duration falta) {
    final horas = falta.inHours;
    return horas >= 24
        ? tr('Oferta por tempo limitado: acaba em {n} dias', {
            'n': (horas / 24).ceil(),
          })
        : tr('Oferta por tempo limitado: acaba em {n} h', {
            'n': horas < 1 ? 1 : horas,
          });
  }
}

/// A big card: the starter pack or removing ads, with Capi wearing the hat
/// that comes with it.
class _Destaque extends StatelessWidget {
  const _Destaque({
    required this.produto,
    required this.preco,
    required this.chapeu,
    required this.comprando,
    required this.onComprar,
    this.etiqueta,
  });

  final Produto produto;
  final String preco;
  final CapiHat? chapeu;
  final bool comprando;
  final VoidCallback onComprar;
  final String? etiqueta;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF3B2A7A), Color(0xFF241B55)],
      ),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Palette.accent.withValues(alpha: 0.6)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (etiqueta != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              etiqueta!,
              style: bodyText(12, color: Palette.accent, weight: 700),
            ),
          ),
        Row(
          children: [
            Capi(size: 72, hat: chapeu),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(produto.nome, style: displayText(22)),
                  const SizedBox(height: 2),
                  Text(
                    produto.descricao,
                    style: bodyText(13, color: Palette.textDim),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          button: true,
          label: tr('Comprar {item} por {preco}', {
            'item': produto.nome,
            'preco': preco,
          }),
          excludeSemantics: true,
          onTap: comprando ? null : onComprar,
          child: ChunkyButton(
            label: comprando ? tr('Abrindo…') : preco,
            icon: Icons.shopping_bag_rounded,
            onTap: comprando ? null : onComprar,
          ),
        ),
      ],
    ),
  );
}

/// A row in the list: a star pack or the tool kit.
class _Item extends StatelessWidget {
  const _Item({
    required this.produto,
    required this.icone,
    required this.cor,
    required this.preco,
    required this.comprando,
    required this.onComprar,
  });

  final Produto produto;
  final IconData icone;
  final Color cor;
  final String preco;
  final bool comprando;
  final VoidCallback onComprar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      button: true,
      label: tr('Comprar {item} por {preco}', {
        'item': produto.nome,
        'preco': preco,
      }),
      excludeSemantics: true,
      onTap: comprando ? null : onComprar,
      child: Material(
        color: Palette.emptyCell,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: comprando ? null : onComprar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icone, color: cor, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(produto.nome, style: displayText(17)),
                      if (produto.descricao.isNotEmpty)
                        Text(
                          produto.descricao,
                          style: bodyText(12, color: Palette.textDim),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Palette.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    comprando ? '…' : preco,
                    style: displayText(15, color: const Color(0xFF3A2200)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.icone,
    required this.cor,
    required this.titulo,
    required this.subtitulo,
  });

  final IconData icone;
  final Color cor;
  final String titulo;
  final String subtitulo;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Palette.emptyCell,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(icone, color: cor, size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: displayText(16)),
              Text(subtitulo, style: bodyText(12, color: Palette.textDim)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Capi's piggy bank: how full it is, and breaking it open once it holds
/// enough.
class _Cofrinho extends StatelessWidget {
  const _Cofrinho({
    required this.guardadas,
    required this.preco,
    required this.comprando,
    required this.onQuebrar,
  });

  final int guardadas;
  final String preco;
  final bool comprando;
  final VoidCallback onQuebrar;

  @override
  Widget build(BuildContext context) {
    final pode = guardadas >= Cofrinho.minimo;
    final cheio = guardadas >= Cofrinho.capacidade;
    final quebrar = pode && !comprando ? onQuebrar : null;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Palette.emptyCell,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: pode ? Palette.accent : Palette.panelEdge,
          width: pode ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.savings_rounded,
                color: Color(0xFFFF9EC4),
                size: 40,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Produto.cofrinho.nome, style: displayText(20)),
                    Text(
                      cheio
                          ? tr('Cheio! Quebre para levar tudo.')
                          : tr(
                              'Cada estrela que você ganha jogando, o Capi '
                              'guarda outra aqui.',
                            ),
                      style: bodyText(12, color: Palette.textDim),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: guardadas / Cofrinho.capacidade,
              minHeight: 12,
              backgroundColor: Palette.panel,
              color: Palette.accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tr('{n} de {max} estrelas guardadas', {
              'n': formatInt(guardadas),
              'max': formatInt(Cofrinho.capacidade),
            }),
            style: bodyText(13, color: Palette.textDim),
          ),
          if (!pode)
            Text(
              trN(
                Cofrinho.minimo - guardadas,
                'Falta {n} estrela para poder quebrar (mínimo {min}).',
                'Faltam {n} estrelas para poder quebrar (mínimo {min}).',
                {'min': formatInt(Cofrinho.minimo)},
              ),
              style: bodyText(13, color: Palette.text, weight: 700),
            ),
          const SizedBox(height: 10),
          Semantics(
            button: true,
            label: pode
                ? tr('Quebrar o cofrinho por {preco}', {'preco': preco})
                : trN(
                    Cofrinho.minimo - guardadas,
                    'Cofrinho do Capi, {preco}: falta {n} estrela para '
                        'quebrar',
                    'Cofrinho do Capi, {preco}: faltam {n} estrelas para '
                        'quebrar',
                    {'preco': preco},
                  ),
            excludeSemantics: true,
            onTap: quebrar,
            child: ChunkyButton(
              label: comprando
                  ? tr('Abrindo…')
                  : pode
                  ? tr('Quebrar: {n} ★ por {preco}', {
                      'n': formatInt(guardadas),
                      'preco': preco,
                    })
                  : tr('Quebrar por {preco} com {n} ★', {
                      'preco': preco,
                      'n': formatInt(Cofrinho.minimo),
                    }),
              icon: Icons.savings_rounded,
              // Not yet: grey, so it doesn't look like a button that fails.
              color: pode ? Palette.accent : Palette.panelEdge,
              textColor: pode ? const Color(0xFF3A2200) : Palette.textDim,
              onTap: quebrar,
            ),
          ),
        ],
      ),
    );
  }
}
