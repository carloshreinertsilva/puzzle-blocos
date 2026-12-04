import '../services/progress_store.dart';
import 'natal.dart';
import 'passe.dart';
import 'presente_diario.dart';

/// "O Capi sentiu sua falta": a gift for whoever comes back after
/// [diasFora] days or more. At most once every [intervalo] days, so staying
/// away never pays more than playing every day.
abstract final class PresenteDeVolta {
  static const diasFora = 3;
  static const intervalo = 14;

  static const premios = <Recompensa>[
    Recompensa.estrelas(20),
    Recompensa.ferramenta(CapiTool.hammer, 1),
  ];

  /// Calendar days from the [ProgressStore.dayKey] [chave] to [agora].
  static int _dias(int chave, DateTime agora) =>
      DateTime.utc(agora.year, agora.month, agora.day)
          .difference(
            DateTime.utc(chave ~/ 10000, chave ~/ 100 % 100, chave % 100),
          )
          .inDays;

  /// Whether being away until [quando] earns the gift.
  static bool liberado(ProgressStore store, DateTime quando) =>
      store.voltaDia == 0 || _dias(store.voltaDia, quando) >= intervalo;

  /// Notes that the player is here today; after long enough away, the gift
  /// waits until it is taken.
  static Future<void> registrarVisita(
    ProgressStore store,
    DateTime agora,
  ) async {
    final hoje = ProgressStore.dayKey(agora);
    if (store.ultimaVisita == hoje) return;
    // Before this version no visit was noted: the last daily gift tells.
    final ultima = store.ultimaVisita != 0
        ? store.ultimaVisita
        : store.giftLastDay;
    if (ultima != 0 &&
        _dias(ultima, agora) >= diasFora &&
        liberado(store, agora)) {
      await store.setVoltaPendente(true);
    }
    await store.setUltimaVisita(hoje);
  }

  static Future<List<Recompensa>> pegar(
    ProgressStore store,
    DateTime agora,
  ) async {
    if (!store.voltaPendente) return const [];
    await store.setVoltaPendente(false);
    await store.setVoltaDia(ProgressStore.dayKey(agora));
    for (final r in premios) {
      await r.dar(store);
    }
    return premios;
  }
}

/// Everything the gift window gives at once: the daily gift, the Christmas
/// one and the one for coming back.
abstract final class Presentes {
  static bool disponivel(ProgressStore store, DateTime agora) =>
      PresenteDiario.disponivel(store, agora) ||
      NatalDoCapi.disponivel(store, agora) ||
      store.voltaPendente;
}
