import '../l10n/idioma.dart';
import '../services/plataforma.dart';
import '../services/progress_store.dart';
import 'cartao_convite.dart';

/// The other games of the family, shown in "Mais jogos" (Settings) and, now
/// and then, in a card after a win (screens/mais_jogos.dart).
enum OutroJogo {
  capifind('CapiFind!', 'com.capifind.app'),
  capiwisp('CapiWisp!', 'br.dev.chstech.wisp'),

  /// Not on Google Play yet: turn it on when its page opens.
  capihard('CapiHard', 'com.capihard.app', naLoja: false);

  const OutroJogo(this.nome, this.pacote, {this.naLoja = true});
  final String nome;
  final String pacote;
  final bool naLoja;

  String get icone => 'assets/jogos/$name.webp';

  String get frase => switch (this) {
    capifind => tr('Ache as capivaras usando só a lógica'),
    capiwisp => tr('Uma lagoa nova por dia, igual para todo mundo'),
    capihard => tr('200 fases de desviar. Até qual você chega?'),
  };

  /// The Google Play page, saying the player came from this game.
  String get link =>
      'https://play.google.com/store/apps/details?id=$pacote'
      '&referrer=utm_source%3Dcapiblocks%26utm_medium%3Dapp'
      '%26utm_campaign%3Dmais_jogos';
}

abstract final class MaisJogos {
  static const instagram = 'https://www.instagram.com/playcapigames/';
  static const tiktok = 'https://www.tiktok.com/@playcapigames';

  /// The card waits for this many matches.
  static const minimoPartidas = 5;

  /// How long the card stays away after "Agora não".
  static const pausaDepoisDeNao = Duration(days: 7);

  /// The games to show. None on the iPhone: Apple refuses apps that point
  /// to Google Play, and no other game is on the App Store yet.
  static List<OutroJogo> get disponiveis => noIPhone
      ? const []
      : [
          for (final j in OutroJogo.values)
            if (j.naLoja) j,
        ];

  /// The game for the card now, back on the menu, or null for no card: only
  /// after a win ([venceu]), from the second day on, at most once a day, and
  /// never for who paid to have no ads nor right after an ad.
  static OutroJogo? paraConvidar(
    ProgressStore store,
    DateTime agora, {
    required bool venceu,
  }) {
    if (!venceu || store.adsRemoved) return null;
    if (store.gamesPlayed < minimoPartidas) return null;
    final primeira = store.firstOpenAt;
    if (primeira == null || !_dia(agora).isAfter(_dia(primeira))) return null;
    final ultimo = store.maisJogosEm;
    if (ultimo != null && !_dia(agora).isAfter(_dia(ultimo))) return null;
    final nao = store.maisJogosNaoEm;
    if (nao != null && agora.difference(nao) < pausaDepoisDeNao) return null;
    final anuncio = store.lastFullscreenAt;
    if (anuncio != null &&
        agora.difference(anuncio) < CartaoConvite.depoisDeAnuncio) {
      return null;
    }
    final tocados = store.maisJogosTocados;
    final restam = [
      for (final j in disponiveis)
        if (!tocados.contains(j.name)) j,
    ];
    if (restam.isEmpty) return null;
    // In turn: the next one after the last shown.
    final anterior = OutroJogo.values.indexWhere(
      (j) => j.name == store.maisJogosUltimo,
    );
    return restam.firstWhere(
      (j) => j.index > anterior,
      orElse: () => restam.first,
    );
  }

  static DateTime _dia(DateTime t) => DateTime(t.year, t.month, t.day);
}
