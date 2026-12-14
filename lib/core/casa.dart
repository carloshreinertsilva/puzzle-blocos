import 'dart:math';
import 'dart:ui';

import '../l10n/idioma.dart';
import '../services/analytics.dart';
import '../services/progress_store.dart';
import 'cenario.dart';
import 'passe.dart';

/// One ornament of the Christmas tree: its price in stars, its picture
/// (`assets/casa/enfeite_<arte>.webp`) and its middle on the room's 1080x1920
/// painting (tool/casa_arte.py).
class Enfeite {
  const Enfeite(this._nome, this.arte, this.preco, this.lugar);

  /// In Portuguese: also its translation key.
  final String _nome;
  String get nome => tr(_nome);
  final String arte;
  final int preco;
  final Offset lugar;
}

/// A day lit on the star's streak by finishing a match.
class DiaAceso {
  const DiaAceso(this.dia, this.premio);

  /// 1 to 7.
  final int dia;

  /// Null when that day's prize was given before (a streak started over) or
  /// on the last day (the star itself).
  final Recompensa? premio;
}

/// The Casa do Capi, the inside of the village's little house. For now it
/// opens with the Christmas look (core/cenario.dart), with the tree to
/// decorate:
///
/// * [enfeites]: bought with stars, in order, at most [porDia] a day;
/// * the star on top: never sold, only for finishing a match on
///   [diasDaEstrela] days in a row (one missed day can be saved, once);
/// * with both, the tree lights up and gives [roupa], and from then on a
///   small gift a day until the season ends.
///
/// Prices and pace are in docs/economia.md.
abstract final class CasaDoCapi {
  static const enfeites = <Enfeite>[
    Enfeite('Bloco azul', 'azul2', 10, Offset(425, 974)),
    Enfeite('Bloco amarelo', 'amarelo2', 12, Offset(603, 1010)),
    Enfeite('Bloco vermelho', 'vermelho1', 15, Offset(488, 1095)),
    Enfeite('Bloco roxo', 'roxo', 18, Offset(649, 1122)),
    Enfeite('Bloco amarelo', 'amarelo1', 22, Offset(592, 658)),
    Enfeite('Bloco roxo', 'roxo', 26, Offset(425, 856)),
    Enfeite('Bloco vermelho', 'vermelho1', 30, Offset(474, 757)),
    Enfeite('Bloco azul', 'azul1', 34, Offset(594, 769)),
    Enfeite('Bloco amarelo', 'amarelo2', 38, Offset(362, 1098)),
    Enfeite('Bloco vermelho', 'vermelho2', 45, Offset(635, 867)),
    Enfeite('Bloco azul', 'azul2', 50, Offset(722, 966)),
    Enfeite('Bloco roxo', 'roxo', 60, Offset(518, 908)),
  ];

  /// Ornaments hung a day, at most: a reason to come back.
  static const porDia = 2;

  static const diasDaEstrela = 7;

  /// For each day lit but the last one, which is the star. Once each.
  static const premiosDosDias = <Recompensa>[
    Recompensa.estrelas(3),
    Recompensa.ferramenta(CapiTool.rotate, 1),
    Recompensa.estrelas(5),
    Recompensa.ferramenta(CapiTool.reroll, 1),
    Recompensa.estrelas(5),
    Recompensa.ferramenta(CapiTool.hammer, 1),
  ];

  /// The hat for a complete tree (wardrobe.dart).
  static const roupa = 'chapeu_arvore';
  static const presenteDepois = Recompensa.estrelas(5);

  /// The little house in the village: a gift for whoever opens the Casa
  /// without it, and its price back for whoever had built it.
  static const casinha = 'casinha';
  static const devolucao = 42;

  static bool aberta(DateTime agora) => Cenarios.em(agora) == Cenario.natal;

  /// The level that opens it (with the Missions): before that the player is
  /// still learning the game.
  static const faseMinima = 5;
  static bool liberada(ProgressStore s) => s.level >= faseMinima;

  /// The season, by the year its Christmas is in.
  static int temporada(DateTime agora) =>
      agora.month == 1 ? agora.year - 1 : agora.year;

  static int _ontem(DateTime d) =>
      ProgressStore.dayKey(DateTime(d.year, d.month, d.day - 1));
  static int _anteontem(DateTime d) =>
      ProgressStore.dayKey(DateTime(d.year, d.month, d.day - 2));

  // --- The ornaments ---

  static int pendurados(ProgressStore s, DateTime agora) =>
      min(enfeites.length, s.casa('enfeites', temporada(agora)));

  static Enfeite? proximo(ProgressStore s, DateTime agora) {
    final n = pendurados(s, agora);
    return n < enfeites.length ? enfeites[n] : null;
  }

  /// How many can still be hung today.
  static int restamHoje(ProgressStore s, DateTime agora) {
    return min(
      porDia - _penduradosHoje(s, agora),
      enfeites.length - pendurados(s, agora),
    );
  }

  static int _penduradosHoje(ProgressStore s, DateTime agora) {
    final t = temporada(agora);
    return s.casa('enfeiteDia', t) == ProgressStore.dayKey(agora)
        ? s.casa('enfeiteHoje', t)
        : 0;
  }

  static bool podePendurar(ProgressStore s, DateTime agora) {
    final e = proximo(s, agora);
    return aberta(agora) &&
        e != null &&
        restamHoje(s, agora) > 0 &&
        s.stars >= e.preco;
  }

  /// Buys the next ornament and hangs it. False if it can't be now.
  static Future<bool> pendurar(ProgressStore s, DateTime agora) async {
    if (!podePendurar(s, agora)) return false;
    final e = proximo(s, agora)!;
    final t = temporada(agora);
    final hoje = _penduradosHoje(s, agora);
    if (!await s.spendStars(e.preco)) return false;
    await s.setCasa('enfeites', t, pendurados(s, agora) + 1);
    await s.setCasa('enfeiteDia', t, ProgressStore.dayKey(agora));
    await s.setCasa('enfeiteHoje', t, hoje + 1);
    Analytics.event('casa_enfeite', {'n': pendurados(s, agora)});
    await _talvezCompletar(s, agora);
    return true;
  }

  // --- The star ---

  static bool temEstrela(ProgressStore s, DateTime agora) =>
      s.casa('estrela', temporada(agora)) == 1;

  /// Whether today already counts for the streak.
  static bool hojeConta(ProgressStore s, DateTime agora) =>
      s.casa('seqDia', temporada(agora)) == ProgressStore.dayKey(agora);

  /// The days lit: the streak while it is alive (today counts until
  /// midnight), or all of them with the star.
  static int sequencia(ProgressStore s, DateTime agora) {
    if (temEstrela(s, agora)) return diasDaEstrela;
    final t = temporada(agora);
    final dia = s.casa('seqDia', t);
    return dia == ProgressStore.dayKey(agora) || dia == _ontem(agora)
        ? s.casa('seq', t)
        : 0;
  }

  /// The streak that can still be saved: exactly one day was missed, it was
  /// worth keeping and no other was saved before. 0 when there is none.
  static int paraSalvar(ProgressStore s, DateTime agora) {
    final t = temporada(agora);
    if (!aberta(agora) || temEstrela(s, agora) || s.casa('salvou', t) == 1) {
      return 0;
    }
    final hoje = ProgressStore.dayKey(agora);
    final n = s.casa('seqDia', t) == _anteontem(agora)
        ? s.casa('seq', t)
        // A match was finished before saving: the old streak waits today.
        : s.casa('perdidaDia', t) == hoje
        ? s.casa('perdida', t)
        : 0;
    return n >= 2 ? n : 0;
  }

  /// Saves it (after the video): the missed day is forgiven, not counted.
  static Future<bool> salvar(ProgressStore s, DateTime agora) async {
    final n = paraSalvar(s, agora);
    if (n == 0) return false;
    final t = temporada(agora);
    await s.setCasa('salvou', t, 1);
    Analytics.event('casa_salvar', {'dias': n});
    if (hojeConta(s, agora)) {
      await _acender(s, agora, n + 1);
      aviso = null;
    } else {
      await s.setCasa('seq', t, n);
      await s.setCasa('seqDia', t, _ontem(agora));
    }
    return true;
  }

  /// The day lit by the match just finished, for the menu to tell. Whoever
  /// tells it clears it.
  static DiaAceso? aviso;

  /// A match ended, whatever the mode or the result. The first one of the
  /// day lights that day.
  static Future<DiaAceso?> registrarPartida(
    ProgressStore s,
    DateTime agora,
  ) async {
    if (!aberta(agora) ||
        !liberada(s) ||
        temEstrela(s, agora) ||
        hojeConta(s, agora)) {
      return null;
    }
    final t = temporada(agora);
    final perdida = paraSalvar(s, agora);
    final dia = sequencia(s, agora) + 1;
    if (perdida > 0) {
      await s.setCasa('perdida', t, perdida);
      await s.setCasa('perdidaDia', t, ProgressStore.dayKey(agora));
    }
    return aviso = await _acender(s, agora, dia);
  }

  static Future<DiaAceso> _acender(
    ProgressStore s,
    DateTime agora,
    int dia,
  ) async {
    final t = temporada(agora);
    await s.setCasa('seq', t, dia);
    Analytics.event('casa_dia', {'dia': dia});
    await s.setCasa('seqDia', t, ProgressStore.dayKey(agora));
    Recompensa? premio;
    if (dia >= diasDaEstrela) {
      await s.setCasa('estrela', t, 1);
      await _talvezCompletar(s, agora);
    } else {
      // Each prize once: starting over never pays twice. A saved streak may
      // have jumped over a day already paid.
      final pagos = s.casa('diasPagos', t);
      if (dia > pagos) {
        premio = premiosDosDias[dia - 1];
        await s.setCasa('diasPagos', t, dia);
        await premio.dar(s);
      }
    }
    return DiaAceso(dia, premio);
  }

  /// The last day of the season.
  static DateTime ultimoDia(DateTime agora) => DateTime(
    temporada(agora) + 1,
    Cenarios.natalAcaba.mes,
    Cenarios.natalAcaba.dia,
  );

  /// Whether the star can still be won this season.
  static bool daTempo(ProgressStore s, DateTime agora) {
    if (temEstrela(s, agora)) return true;
    final fim = ultimoDia(agora);
    final restam =
        DateTime.utc(
          fim.year,
          fim.month,
          fim.day,
        ).difference(DateTime.utc(agora.year, agora.month, agora.day)).inDays +
        (hojeConta(s, agora) ? 0 : 1);
    final n = max(sequencia(s, agora), paraSalvar(s, agora));
    return n + restam >= diasDaEstrela;
  }

  // --- The complete tree ---

  static bool completa(ProgressStore s, DateTime agora) =>
      temEstrela(s, agora) && pendurados(s, agora) == enfeites.length;

  static Future<void> _talvezCompletar(ProgressStore s, DateTime agora) async {
    if (!completa(s, agora)) return;
    await s.unlockHat(roupa);
    Analytics.event('casa_completa');
    // The daily gifts start tomorrow: today's is the hat.
    await s.setCasa(
      'presenteDia',
      temporada(agora),
      ProgressStore.dayKey(agora),
    );
  }

  static bool presenteDisponivel(ProgressStore s, DateTime agora) =>
      aberta(agora) &&
      completa(s, agora) &&
      s.casa('presenteDia', temporada(agora)) != ProgressStore.dayKey(agora);

  static Future<Recompensa?> pegarPresente(
    ProgressStore s,
    DateTime agora,
  ) async {
    if (!presenteDisponivel(s, agora)) return null;
    await s.setCasa(
      'presenteDia',
      temporada(agora),
      ProgressStore.dayKey(agora),
    );
    await presenteDepois.dar(s);
    Analytics.event('casa_presente');
    return presenteDepois;
  }

  /// Something to do in the Casa right now: the dot on the menu.
  static bool chama(ProgressStore s, DateTime agora) =>
      aberta(agora) &&
      (podePendurar(s, agora) ||
          presenteDisponivel(s, agora) ||
          paraSalvar(s, agora) > 0);

  // --- The little house ---

  /// The first time the Casa opens: the little house in the village is a
  /// gift, or its stars come back. Null when that was done before.
  static Future<BoasVindas?> entrar(ProgressStore s) async {
    if (s.hasSeen('casa_entrou')) return null;
    await s.markSeen('casa_entrou');
    if (s.villageItems.contains(casinha)) {
      // Not earned by playing: no Passe points, no piggy bank.
      await s.addBoughtStars(devolucao);
      return BoasVindas.devolvida;
    }
    await s.addVillageItem(casinha);
    return BoasVindas.ganhou;
  }
}

enum BoasVindas { ganhou, devolvida }
