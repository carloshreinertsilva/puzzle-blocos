import '../services/plataforma.dart';
import '../services/progress_store.dart';
import '../testing/test_bridge.dart';
import 'village.dart';

/// The game as it opens on the iPhone: the village first. A new player
/// meets Capi on his empty island and builds the first things with
/// blueprint puzzles ("obras"), for free; the levels (clearing lines) come
/// after, as the way to earn stars for the rest of the village. On every
/// launch the app opens on the village, with the menu one tap away.
///
/// Android keeps the levels first. On the web it is off, except in the
/// browser tests and previews (`?vila=1` with the test bridge).
abstract final class ModoVila {
  /// Tests can turn it on and off.
  static bool? forcar;

  static bool get ativo => forcar ?? (noIPhone || _naUrl);

  static bool get _naUrl =>
      kTestBridge && Uri.base.queryParameters['vila'] == '1';

  /// How many village items come for free at the start.
  static const gratis = 3;

  /// Seen once the start (the free items) is over and the player went to
  /// the levels.
  static const comecoVisto = 'comeco_vila';

  /// The start in the village is still going: a new player, in this mode,
  /// who has not gone to the levels yet.
  static bool comecoPendente(ProgressStore s) =>
      ativo &&
      !s.hasSeen(comecoVisto) &&
      !s.hasSeen('tutorial') &&
      s.level <= 1 &&
      s.gamesPlayed == 0;

  /// What [item] costs now: nothing for the first items of a new player's
  /// start in the village.
  static int custo(VillageItem item, ProgressStore s) =>
      comecoPendente(s) && s.villageBuilt < gratis ? 0 : item.cost;

  /// The first obra of all is guided: Capi shows every piece's place.
  static bool obraGuiada(ProgressStore s) =>
      comecoPendente(s) && s.villageBuilt == 0;
}
