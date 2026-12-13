import 'dart:async';

import '../l10n/idioma.dart';
import '../services/progress_store.dart';

/// How a new player is brought in: a guided tutorial with Capi, level 1
/// right after it, and then the menu, where Capi gives a gift once (the
/// guide, ui/destaque.dart), with the other modes unlocking as the player
/// goes.
abstract final class Onboarding {
  static const endlessAt = 5;
  static const obrasAt = 6;
  static const dailyAt = 3;
  static const blitzAt = 8;
  static const duelAt = 3;
  static const towerAt = 9;

  // The menu grows with the player (home screen): each thing shows once it
  // is useful, never as a locked card. From level 1: Jogar, Vila,
  // Guarda-Roupa, the stars, Loja and Configurações.

  /// Modos: as soon as its first mode opens (the Duelo).
  static const modosAt = duelAt;

  /// Missões Diárias: a reason to come back tomorrow, so early (few new
  /// players got to level 10, where it used to open).
  static const missoesAt = 5;

  /// Passe do Capi and Ranking: once the levels have a rhythm and the
  /// player keeps coming back.
  static const passeAt = 10;
  static const rankingAt = 10;

  /// The invite: whoever plays this far likes the game enough to bring a
  /// friend.
  static const conviteAt = 5;

  static bool modosNoMenu(ProgressStore s) => s.level >= modosAt;

  // What the player already opened stays on the menu (a player from before
  // this menu, or a Passe opened from the end-of-level card).
  static bool missoesNoMenu(ProgressStore s) =>
      s.level >= missoesAt || s.hasSeen('opened_missions');
  static bool passeNoMenu(ProgressStore s) =>
      s.level >= passeAt || s.hasSeen('opened_passe');
  static bool rankingNoMenu(ProgressStore s) =>
      s.level >= rankingAt || s.hasSeen('opened_ranking');
  static bool conviteNoMenu(ProgressStore s) =>
      s.level >= conviteAt || s.hasSeen(conviteAberto);

  /// The shop calls by itself (glow, balloon, "!") only from here: until
  /// then the first levels come first. Its button is there from level 1
  /// and always opens (the offers too, right after the tutorial).
  static const lojaChamaAt = endlessAt;

  /// Set when the invites' window is opened.
  static const conviteAberto = 'opened_convites';

  /// The first menu with this growing menu (seen once).
  static const menuQueCresce = 'menu_cresce';

  /// Once, on the first menu since the menu grows: what is already open
  /// for a player from before (who had everything on the menu) shows
  /// quietly, without a line from Capi for each thing. A new player has
  /// nothing open yet, so later on hears each one as it comes.
  static void conhecerMenu(ProgressStore s) {
    if (s.hasSeen(menuQueCresce)) return;
    unawaited(s.markSeen(menuQueCresce));
    for (final n in [
      MenuNews.missoes,
      MenuNews.passeRanking,
      MenuNews.convite,
    ]) {
      if (s.level >= n.fase) unawaited(s.markSeen(n.key));
    }
  }

  static bool tutorialDone(ProgressStore s) =>
      s.hasSeen('tutorial') || s.level > 1 || s.gamesPlayed > 0;

  /// Level 1 comes straight after the tutorial, for whoever never saw the
  /// menu: winning first, choosing later.
  static bool primeiraFase(ProgressStore s) =>
      tutorialDone(s) && s.level == 1 && !s.hasSeen('menu');

  /// The menu's guide (seen once): for whoever reaches the menu for the
  /// first time. Players from before it, who heard Capi's old welcome on
  /// the menu, already know the way.
  static const guiaVisto = 'guia_menu';
  static bool guiaPendente(ProgressStore s) =>
      !s.hasSeen(guiaVisto) && !s.hasSeen('news_welcome');

  static bool endlessUnlocked(ProgressStore s) => s.level >= endlessAt;
  static bool obrasUnlocked(ProgressStore s) => s.level >= obrasAt;
  static bool dailyUnlocked(ProgressStore s) => s.level >= dailyAt;
  static bool blitzUnlocked(ProgressStore s) => s.level >= blitzAt;
  static bool duelUnlocked(ProgressStore s) => s.level >= duelAt;
  static bool towerUnlocked(ProgressStore s) => s.level >= towerAt;

  /// Capi's lines on the menu that the player has not seen yet, in order.
  static List<MenuNews> pendingNews(ProgressStore s) => [
    if (endlessUnlocked(s) && !s.hasSeen(MenuNews.endless.key))
      MenuNews.endless,
    if (obrasUnlocked(s) && !s.hasSeen(MenuNews.obras.key)) MenuNews.obras,
    if (dailyUnlocked(s) && !s.hasSeen(MenuNews.daily.key)) MenuNews.daily,
    if (blitzUnlocked(s) && !s.hasSeen(MenuNews.blitz.key)) MenuNews.blitz,
    if (duelUnlocked(s) && !s.hasSeen(MenuNews.duel.key)) MenuNews.duel,
    if (towerUnlocked(s) && !s.hasSeen(MenuNews.tower.key)) MenuNews.tower,
    for (final n in [MenuNews.missoes, MenuNews.passeRanking, MenuNews.convite])
      if (s.level >= n.fase && !s.hasSeen(n.key) && !_jaAbriu(s, n)) n,
  ];

  /// What the line is about was opened already: nothing to tell.
  static bool _jaAbriu(ProgressStore s, MenuNews n) => switch (n) {
    MenuNews.missoes => s.hasSeen('opened_missions'),
    MenuNews.passeRanking =>
      s.hasSeen('opened_passe') && s.hasSeen('opened_ranking'),
    MenuNews.convite => s.hasSeen(conviteAberto),
    _ => false,
  };
}

enum MenuNews {
  blitz(
    'news_blitz',
    'Novo modo Blitz! Você tem 60 segundos para fazer o máximo de pontos e combos.',
  ),
  duel(
    'news_duel',
    'Novo modo Duelo! Desafie seus amigos com links e comparem quem pontua mais.',
  ),
  endless(
    'news_endless',
    'Novidade! Liberei o modo Infinito: sem metas, só você e o seu recorde.',
  ),
  obras(
    'news_obras',
    'Abri o modo Obras! É um quebra-cabeça: encaixe todas as peças no '
        'desenho, sem sobrar buraco. Cada obra vale até 3 estrelas.',
  ),
  daily(
    'news_daily',
    'Mais uma: o Desafio diário! Um novo todo dia. '
        'Volte sempre para manter a sequência.',
  ),
  tower(
    'news_tower',
    'Novo jogo: Torre do Capi! Toque para empilhar blocos em 2.5D e subir o mais alto que puder.',
  ),
  // What the growing menu adds after the modes.
  missoes(
    'news_missoes',
    'Chegaram as Missões Diárias! Todo dia tem missões novas, com um baú '
        'de prêmio no fim.',
    Onboarding.missoesAt,
  ),
  passeRanking(
    'news_passe_ranking',
    'E aqui: no Passe do Capi as suas estrelas viram prêmios, e no Ranking '
        'você vê a sua posição na semana!',
    Onboarding.passeAt,
  ),
  convite(
    'news_convite',
    'Chame os amigos! Quem entra pelo seu convite ganha estrelas, e você '
        'também.',
    Onboarding.conviteAt,
  );

  const MenuNews(this.key, this._texto, [this.fase = 0]);
  final String key;

  /// For what the growing menu adds: the level it shows at.
  final int fase;

  /// Capi's line, in Portuguese as written (translated by [text]).
  final String _texto;
  String get text => tr(_texto);
}
