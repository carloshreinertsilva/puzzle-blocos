import 'dart:math';

/// Where a piece of news takes the player ("Ver agora").
enum DestinoNovidade {
  ranking,
  torre,
  missoes,
  guardaRoupa,
  passe,
  loja,
  blitz,
  duelo,
  convites,
  configuracoes,
  modos,
  infinito,
  maisJogos,
  casa,
  lembretes,
}

/// One thing that is new in the game, in Portuguese (shown through `tr`).
class Novidade {
  const Novidade(this.titulo, this.texto, this.destino);
  final String titulo;
  final String texto;
  final DestinoNovidade destino;
}

/// What is new, told to the player on the menu the first time the game
/// opens after an update ("O que há de novo"), with a dot on each thing
/// until it is opened.
///
/// Every change the player can see adds a line here, in a new edition
/// (the next number), together with the stores' notes
/// (`distribution/whatsnew/`). See CLAUDE.md.
abstract final class Novidades {
  static const edicoes = <int, List<Novidade>>{
    1: [
      Novidade(
        'Ranking de todo mundo',
        'Android e iPhone agora disputam o mesmo ranking. Veja a sua '
            'posição na semana!',
        DestinoNovidade.ranking,
      ),
      Novidade(
        'Torre do Capi nova',
        'A subida agora vai até a Lua, com o Capi torcendo por você.',
        DestinoNovidade.torre,
      ),
    ],
    2: [
      Novidade(
        'Blitz com tempo extra',
        'Jogadas grandes dão segundos a mais e, quando o tempo acaba, um '
            'vídeo dá +10 segundos.',
        DestinoNovidade.blitz,
      ),
    ],
    3: [
      Novidade(
        'Cofrinho do Capi',
        'Cada estrela que você ganha jogando, o Capi guarda outra no '
            'cofrinho. Quando encher, quebre e leve todas!',
        DestinoNovidade.loja,
      ),
    ],
    4: [
      Novidade(
        'Placar dos duelos',
        'Quando um amigo joga o seu desafio, você fica sabendo se ele passou '
            'você. E o placar com cada amigo fica guardado.',
        DestinoNovidade.duelo,
      ),
    ],
    5: [
      Novidade(
        'Você foi desafiado!',
        'Ao abrir o link de um amigo, você vê quem desafiou e quantos pontos '
            'precisa bater antes de começar.',
        DestinoNovidade.duelo,
      ),
    ],
    6: [
      Novidade(
        'Revanche com aviso',
        'Seu amigo passou você? Peça revanche no mesmo tabuleiro. Se '
            'vencer, ele recebe um aviso no celular. E você fica sabendo na '
            'hora quando alguém joga o seu desafio.',
        DestinoNovidade.duelo,
      ),
    ],
    7: [
      Novidade(
        'Duelo de 30 peças',
        'Agora cada duelo tem 30 peças para cada um, sem ferramentas, e o '
            'contador mostra quantas faltam. Quem fizer mais pontos vence.',
        DestinoNovidade.duelo,
      ),
    ],
    8: [
      Novidade(
        'Roleta na Torre',
        'Pare a seta antes do vídeo e continue a subida com o bloco até 3x maior!',
        DestinoNovidade.torre,
      ),
      Novidade(
        'Passe do Capi turbinado',
        'Níveis mais rápidos, e o premium agora dá +1 dica grátis por partida e estrelas em dobro no Desafio diário.',
        DestinoNovidade.passe,
      ),
      Novidade(
        'Dobre as estrelas em todos os modos',
        'No Desafio diário, no Infinito, no Blitz e na Torre, um vídeo dobra as estrelas da partida.',
        DestinoNovidade.blitz,
      ),
      Novidade(
        'Atalhos no fim da fase',
        'Ao vencer uma fase, você já vê o modo que acabou de liberar, quanto '
            'falta para o próximo prêmio do Passe e o seu Cofrinho.',
        DestinoNovidade.passe,
      ),
      Novidade(
        'Menu mais esperto',
        'Os cartões mostram o que há de novo, a Loja avisa as ofertas do dia e o Capi dá uma dica por dia.',
        DestinoNovidade.loja,
      ),
      Novidade(
        'Lembretes no iPhone',
        'O Capi agora avisa no iPhone também: seu presente, sua sequência e os prêmios do Passe esperando.',
        DestinoNovidade.passe,
      ),
      Novidade(
        'Todo mundo no ranking',
        'Agora você entra no ranking desde a primeira partida. Escolha o seu nome e suba na lista da semana!',
        DestinoNovidade.ranking,
      ),
    ],
    9: [
      Novidade(
        'Convide amigos e ganhe prêmios',
        'Quem entra pelo seu convite ganha estrelas e um presente. E você '
            'ganha estrelas, a Faixa de Embaixador e a Coroa de Amizade!',
        DestinoNovidade.convites,
      ),
    ],
    10: [
      Novidade(
        'Efeitos mais suaves',
        'O tremor de tela ficou mais macio e só vem nas jogadas grandes. '
            'Prefere sem? Ligue "Reduzir efeitos" nas Configurações.',
        DestinoNovidade.configuracoes,
      ),
      Novidade(
        'Textos maiores',
        'Os textos pequenos cresceram e o jogo agora acompanha o tamanho '
            'de letra do seu celular.',
        DestinoNovidade.configuracoes,
      ),
      Novidade(
        'O Capi mostra o caminho',
        'Quando um modo novo libera, o Capi aponta no menu onde ele fica. E '
            'quem chega ganha um passeio pelo menu e um presente!',
        DestinoNovidade.modos,
      ),
    ],
    11: [
      Novidade(
        'Menu mais limpo',
        'Cada coisa aparece no menu quando passa a ser útil, num cartão com '
            'a sua cor. E o Infinito agora fica ao lado do Jogar, com o seu '
            'recorde!',
        DestinoNovidade.infinito,
      ),
      Novidade(
        'Loja mais clara',
        'O Cofrinho diz quantas estrelas faltam para quebrar, "Restaurar '
            'compras" fica no topo da Loja e as ofertas mostram quando acabam.',
        DestinoNovidade.loja,
      ),
    ],
    12: [
      Novidade(
        'Convide e ganhe estrelas',
        'Compartilhe o seu convite e ganhe 5 estrelas por dia. Quem entra '
            'pelo seu link ganha 50!',
        DestinoNovidade.convites,
      ),
      Novidade(
        'O Capi avisa do presente',
        'Depois de uma vitória, o Capi pergunta se pode te avisar quando o '
            'presente diário estiver pronto. Dá para mudar nas Configurações.',
        DestinoNovidade.configuracoes,
      ),
      Novidade(
        'Começo mais rápido',
        'O jogo abre mais depressa e o tutorial do Capi agora tem só 2 '
            'passos. Bom para chamar um amigo!',
        DestinoNovidade.convites,
      ),
    ],
    13: [
      Novidade(
        'Mais diversão desde o começo',
        'As primeiras fases ficaram mais curtas e o Capi abre espaço se você '
            'travar. O Desafio diário e o Duelo já abrem na fase 3!',
        DestinoNovidade.modos,
      ),
    ],
    14: [
      Novidade(
        'Natal do Capi',
        'De 14 a 25 de dezembro, um presente a mais por dia. Abra 5 e ganhe '
            'a pelagem Neve: faltar um dia não zera nada!',
        DestinoNovidade.missoes,
      ),
      Novidade(
        'Fim de semana em dobro',
        'Aos sábados e domingos, as fases e o Desafio diário dão o dobro de '
            'estrelas.',
        DestinoNovidade.modos,
      ),
    ],
    15: [
      Novidade(
        'Restaurar compras',
        'Trocou de celular? Em Configurações (ou na Loja), toque em '
            'Restaurar compras e recupere o que já comprou.',
        DestinoNovidade.configuracoes,
      ),
    ],
    16: [
      Novidade(
        'Escolha o seu nome no ranking',
        'Ninguém mais precisa digitar um nome para jogar. Para trocar o '
            'seu, toque no lápis do Ranking.',
        DestinoNovidade.ranking,
      ),
      Novidade(
        'Já conhece nossos outros jogos?',
        'Conheça o CapiFind! e o CapiWisp! no botão Mais jogos, em Configurações.',
        DestinoNovidade.maisJogos,
      ),
    ],
    17: [
      Novidade(
        'Menu novo',
        'Letras maiores e menos botões na tela: Loja, Roupas, Vila, Passe e '
            'Ranking ficam embaixo. O Infinito agora está em Modos.',
        DestinoNovidade.modos,
      ),
    ],
    18: [
      Novidade(
        'O jogo no clima de Natal',
        'O Capi abre o jogo de gorro e presente, e tem neve caindo e '
            'luzinhas no tabuleiro, até 6 de janeiro.',
        DestinoNovidade.infinito,
      ),
    ],
    19: [
      Novidade(
        'Entre na Casa do Capi',
        'Enfeite a árvore com as suas estrelas e jogue 7 dias seguidos para '
            'ganhar a Estrela de Natal. Árvore completa dá um chapéu '
            'exclusivo!',
        DestinoNovidade.casa,
      ),
      Novidade(
        'O Capi chama você',
        'Os lembretes agora avisam do presente, das sequências e das '
            'missões ao longo do dia. Você escolhe quantos em '
            'Configurações.',
        DestinoNovidade.lembretes,
      ),
    ],
    20: [
      Novidade(
        'Natal mais fácil de jogar',
        'As peças ficaram sem neve, para você enxergar cada cor. A neve cai '
            'na paisagem e o pisca-pisca agora contorna o tabuleiro todo.',
        DestinoNovidade.infinito,
      ),
      Novidade(
        'O Blitz espera por você',
        'Saiu do jogo no meio do Blitz? O relógio para e a partida fica em '
            'pausa até você voltar.',
        DestinoNovidade.blitz,
      ),
    ],
    21: [
      Novidade(
        'Boia de Patinho nova',
        'Agora o Capi fica dentro da boia, com o patinho na frente. Veja no '
            'guarda-roupa!',
        DestinoNovidade.guardaRoupa,
      ),
    ],
    22: [
      Novidade(
        'Missões e Passe de cara nova',
        'Os prêmios aparecem de verdade, os botões cresceram e as estrelas '
            'voam até o seu saldo quando você resgata.',
        DestinoNovidade.missoes,
      ),
      Novidade(
        'Resgate tudo com um toque',
        'No Passe do Capi, um botão só pega todos os prêmios que já estão '
            'prontos.',
        DestinoNovidade.passe,
      ),
    ],
    23: [
      Novidade(
        'O CapiHard chegou!',
        'São 200 fases de desviar. Baixe grátis no botão Mais jogos, em '
            'Configurações.',
        DestinoNovidade.maisJogos,
      ),
    ],
    24: [
      Novidade(
        'Já jogou o CapiFind!?',
        'Descubra onde as capivaras se escondem usando só a lógica. Baixe '
            'grátis no botão Mais jogos, em Configurações.',
        DestinoNovidade.maisJogos,
      ),
    ],
  };

  /// How many are shown at once.
  static const porVez = 3;

  /// The newest edition.
  static int get atual => edicoes.keys.reduce(max);

  /// What a player who saw up to edition [vistas] has not been told yet:
  /// the newest first, at most [porVez].
  /// With [visivel], only news whose place is on the player's menu (it
  /// grows with the player): nothing that leads somewhere still hidden.
  static List<Novidade> pendentes(
    int vistas, {
    bool Function(DestinoNovidade)? visivel,
  }) {
    final novas = edicoes.keys.where((e) => e > vistas).toList()
      ..sort((a, b) => b.compareTo(a));
    return [
      for (final e in novas)
        for (final n in edicoes[e]!)
          if (visivel?.call(n.destino) ?? true) n,
    ].take(porVez).toList();
  }
}
