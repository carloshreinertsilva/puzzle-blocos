import '../services/progress_store.dart';
import 'eventos.dart';
import 'passe.dart';

/// Natal do Capi: a Christmas gift a day from December 14 to 25, besides the
/// daily one and in the same window. Missing a day loses only that day's
/// gift: nothing starts over, and the [abrirParaRoupa]th one opened brings a
/// fur for Capi. Everything is shown in advance (no draw).
abstract final class NatalDoCapi {
  static const mes = 12;
  static const primeiroDia = 14;
  static const ultimoDia = 25;

  /// In the order they are opened, whatever the day.
  static const premios = <Recompensa>[
    Recompensa.estrelas(10),
    Recompensa.ferramenta(CapiTool.hammer, 1),
    Recompensa.estrelas(10),
    Recompensa.ferramenta(CapiTool.shovel, 1),
    Recompensa.item(roupa),
    Recompensa.estrelas(10),
    Recompensa.ferramenta(CapiTool.reroll, 1),
    Recompensa.estrelas(15),
    Recompensa.ferramenta(CapiTool.rotate, 1),
    Recompensa.estrelas(15),
    Recompensa.ferramenta(CapiTool.hammer, 2),
    Recompensa.estrelas(30),
  ];

  static const abrirParaRoupa = 5;
  static const roupa = 'neve';

  /// Instead of the fur, for whoever already has it.
  static const noLugarDaRoupa = Recompensa.estrelas(40);

  static bool ativo(DateTime agora) =>
      Eventos.ligados &&
      agora.month == mes &&
      agora.day >= primeiroDia &&
      agora.day <= ultimoDia;

  static int abertos(ProgressStore store, DateTime agora) =>
      store.natalAbertos(agora.year);

  static bool disponivel(ProgressStore store, DateTime agora) =>
      ativo(agora) &&
      store.natalDia != ProgressStore.dayKey(agora) &&
      abertos(store, agora) < premios.length;

  /// What opening number [n] (from 0) gives this player.
  static Recompensa premio(ProgressStore store, int n) {
    final r = premios[n];
    return r.item != null && store.unlockedHats.contains(r.item)
        ? noLugarDaRoupa
        : r;
  }

  /// Opens today's, once a day. Returns it, or null if there is none.
  static Future<Recompensa?> abrir(ProgressStore store, DateTime agora) async {
    if (!disponivel(store, agora)) return null;
    final n = abertos(store, agora);
    final r = premio(store, n);
    await store.setNatal(agora, n + 1);
    await r.dar(store);
    return r;
  }
}
