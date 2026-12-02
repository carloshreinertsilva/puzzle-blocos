import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

import 'analytics.dart';
import 'progress_store.dart';

/// Asking for a rating in the store, with the store's own window (the
/// player stays in the game). Only right after a good moment: a level won
/// with all 3 stars, a new village item, or back on the menu after a match
/// won or a new record. Never after a loss, never right after a full-screen
/// ad. The stores also limit how often the window really shows.
abstract final class Avaliacao {
  /// Not before this level (and as many levels won). Until 1.18 it was 6,
  /// and any win counted.
  static const faseMinima = 5;

  /// At least this long between two asks, and at most [maxPedidos] ever.
  static const intervalo = Duration(days: 4);
  static const maxPedidos = 3;

  /// Back on the menu after a good match (or after a village item): this
  /// much time with the game open (menu included) and this many levels won
  /// are enough.
  static const tempoNoMenu = Duration(minutes: 5);
  static const fasesNoMenu = 3;

  /// How often the menu adds up the time with the game open.
  static const passo = Duration(seconds: 30);

  /// Not right after a full-screen ad.
  static const depoisDeAnuncio = Duration(minutes: 3);

  /// Whether to ask now, after level [fase] was won with [estrelas] of the
  /// level's 3 star challenges done in that very match.
  static bool devePedir(
    ProgressStore store,
    int fase,
    DateTime agora, {
    required int estrelas,
  }) {
    if (estrelas < 3) return false;
    if (fase < faseMinima || store.levelsWon < faseMinima) return false;
    return _livre(store, agora);
  }

  /// Whether to ask now, back on the menu; [momentoBom] says whether the
  /// match that just ended was won or set a record.
  static bool devePedirNoMenu(
    ProgressStore store,
    DateTime agora, {
    required bool momentoBom,
  }) {
    if (!momentoBom) return false;
    if (store.levelsWon < fasesNoMenu) return false;
    if (store.tempoDeTela < tempoNoMenu) return false;
    return _livre(store, agora);
  }

  /// Whether to ask now, with a new item just built in the village.
  static bool devePedirNaVila(ProgressStore store, DateTime agora) {
    if (store.levelsWon < fasesNoMenu) return false;
    return _livre(store, agora);
  }

  /// Neither asked too often nor right after a full-screen ad.
  static bool _livre(ProgressStore store, DateTime agora) {
    if (store.avaliacaoPedidos >= maxPedidos) return false;
    final ultimo = store.avaliacaoPedidaEm;
    if (ultimo != null && agora.difference(ultimo) < intervalo) return false;
    final anuncio = store.lastFullscreenAt;
    if (anuncio != null && agora.difference(anuncio) < depoisDeAnuncio) {
      return false;
    }
    return true;
  }

  /// Only the phones have the stores' window.
  static bool get noCelular => _celular;

  static bool get _celular =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// After level [fase] was won: asks, when [devePedir] says so.
  static Future<void> talvezPedir(
    ProgressStore store,
    int fase, {
    required int estrelas,
  }) async {
    final agora = DateTime.now();
    if (!_celular || !devePedir(store, fase, agora, estrelas: estrelas)) {
      return;
    }
    await _pedir(store, agora, {'level': fase, 'origem': 'fase'});
  }

  /// Back on the menu after a match: asks, when [devePedirNoMenu] says so.
  /// True when the window was asked for.
  static Future<bool> talvezPedirNoMenu(
    ProgressStore store, {
    required bool momentoBom,
  }) async {
    final agora = DateTime.now();
    if (!_celular || !devePedirNoMenu(store, agora, momentoBom: momentoBom)) {
      return false;
    }
    return _pedir(store, agora, {'level': store.level, 'origem': 'menu'});
  }

  /// A new item just built in the village: asks, when [devePedirNaVila]
  /// says so.
  static Future<bool> talvezPedirNaVila(ProgressStore store) async {
    final agora = DateTime.now();
    if (!_celular || !devePedirNaVila(store, agora)) return false;
    return _pedir(store, agora, {'level': store.level, 'origem': 'vila'});
  }

  static Future<bool> _pedir(
    ProgressStore store,
    DateTime agora,
    Map<String, Object> dados,
  ) async {
    try {
      final review = InAppReview.instance;
      if (!await review.isAvailable()) return false;
      await store.setAvaliacaoPedida(agora);
      // No interstitial right after the window.
      await store.setLastFullscreenAt(agora);
      Analytics.event('avaliacao_pedida', dados);
      await review.requestReview();
      return true;
    } catch (e) {
      debugPrint('Avaliação: $e');
      return false;
    }
  }

  /// The game's page in the Play Store, from the settings (Android only:
  /// on the iPhone, Apple wants only the window above).
  static bool get temPaginaDaLoja =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> abrirPaginaDaLoja() async {
    try {
      Analytics.event('avaliacao_configuracoes');
      await InAppReview.instance.openStoreListing();
    } catch (e) {
      debugPrint('Avaliação: $e');
    }
  }
}
