import '../l10n/idioma.dart';
import '../services/progress_store.dart';
import 'casa.dart';
import 'natal.dart';
import 'passe.dart';
import 'presente_diario.dart';
import 'presentes.dart';
import 'village.dart';

/// The days of absence that get a reminder, at [lembretesHora] local time,
/// for whoever asked for one a day at most: two right away (the gift and the
/// streaks are lost after one day), then spaced out, and none after a week.
const lembretesDias = [1, 2, 4, 7];

/// The hour of that one reminder (local time).
const lembretesHora = 19;

/// The hours with several a day ([ProgressStore.lembretesVarios]): never at
/// night.
const lembretesHoras = [9, 13, 17, 20];

/// No reminder this soon after the player left the game.
const lembretesFolga = Duration(hours: 3);

/// When every reminder rings, as (days after [agora], hour). With [varios]:
/// up to two later today, four a day on the first two days away, three on
/// the third, two until a week, and then one at days 10 and 14. Opening the
/// game starts it all over.
List<(int, int)> agendaLembretes(DateTime agora, {required bool varios}) {
  if (!varios) return [for (final d in lembretesDias) (d, lembretesHora)];
  final cedo = agora.add(lembretesFolga);
  final hoje = [
    for (final h in lembretesHoras)
      if (!quandoLembrete(agora, 0, h).isBefore(cedo)) (0, h),
  ];
  return [
    ...hoje.skip(hoje.length > 2 ? hoje.length - 2 : 0),
    for (var d = 1; d <= 14; d++)
      for (final h in switch (d) {
        1 || 2 => lembretesHoras,
        3 => const [9, 17, 20],
        <= 7 => const [13, 20],
        10 || 14 => const [20],
        _ => const <int>[],
      })
        (d, h),
  ];
}

/// The notification ids the reminders use, from [lembretesId] on.
const lembretesId = 100;
const lembretesMaximo = 40;

/// What the player has waiting, read from the [ProgressStore] when the
/// reminders are scheduled (so [escolherLembretes] needs no plugin or
/// storage, and can be tested as is).
class EstadoLembretes {
  const EstadoLembretes({
    required this.agora,
    this.presentePegoHoje = false,
    this.presenteDia = 0,
    this.desafioFeitoHoje = false,
    this.sequenciaDesafio = 0,
    this.passeProntos = 0,
    this.passeFaltam,
    this.passePremio = '',
    this.vilaItem,
    this.volta,
    this.varios = false,
    this.natalHoje = false,
    this.arvoreDias = 0,
    this.arvoreHoje = false,
  });

  factory EstadoLembretes.doStore(ProgressStore store, DateTime agora) {
    final nivel = PasseDoCapi.nivel(store, agora);
    final temNivel = nivel < PasseDoCapi.niveis;
    final pontos = PasseDoCapi.pontos(store, agora);
    final sugestao = Village.suggestion(store.villageItems);
    return EstadoLembretes(
      agora: agora,
      presentePegoHoje: !PresenteDiario.disponivel(store, agora),
      presenteDia: PresenteDiario.dia(store, agora),
      desafioFeitoHoje: store.dailyDone(agora),
      sequenciaDesafio: store.dailyStreak(agora),
      passeProntos: PasseDoCapi.prontas(store, agora),
      passeFaltam: temNivel
          ? PasseDoCapi.pontosPorNivel - pontos % PasseDoCapi.pontosPorNivel
          : null,
      passePremio: temNivel
          ? PasseDoCapi.trilha(agora)[nivel].gratis.texto
          : '',
      vilaItem: sugestao != null && store.stars >= sugestao.cost
          ? sugestao.nameInline
          : null,
      volta: (dias) =>
          dias >= PresenteDeVolta.diasFora &&
          PresenteDeVolta.liberado(store, quandoLembrete(agora, dias)),
      varios: store.lembretesVarios,
      natalHoje: NatalDoCapi.disponivel(store, agora),
      arvoreDias:
          CasaDoCapi.aberta(quandoLembrete(agora, 1)) &&
              !CasaDoCapi.temEstrela(store, agora)
          ? CasaDoCapi.sequencia(store, agora)
          : 0,
      arvoreHoje: CasaDoCapi.hojeConta(store, agora),
    );
  }

  /// When the reminders are scheduled (the game was just opened or left).
  final DateTime agora;

  /// Whether today's daily gift was taken, and which day of the 7 (from 0)
  /// today's gift is.
  final bool presentePegoHoje;
  final int presenteDia;

  /// The Daily challenge: done today, and the days in a row.
  final bool desafioFeitoHoje;
  final int sequenciaDesafio;

  /// Passe do Capi rewards ready to claim; the points still missing for the
  /// next level (null when the track is done) and that level's free reward.
  final int passeProntos;
  final int? passeFaltam;
  final String passePremio;

  /// A village item the player's stars already pay for (its name inside a
  /// sentence), or null.
  final String? vilaItem;

  /// Whether coming back only after that many days earns the gift for who
  /// was away ([PresenteDeVolta]).
  final bool Function(int dias)? volta;

  /// Several reminders a day ([agendaLembretes]).
  final bool varios;

  /// Whether today's Christmas gift is still there to open.
  final bool natalHoje;

  /// The days lit for the star of the Casa do Capi's tree (0 without a
  /// streak, or with the star won), and whether today is one of them.
  final int arvoreDias;
  final bool arvoreHoje;
}

/// One reminder: how many days after [EstadoLembretes.agora] it rings, its
/// texts, and what it is about (for statistics and tests).
class Lembrete {
  const Lembrete(
    this.dias,
    this.tipo,
    this.titulo,
    this.texto, {
    this.hora = lembretesHora,
  });
  final int dias;

  /// The hour it rings (local time).
  final int hora;
  final String tipo;
  final String titulo;
  final String texto;

  Lembrete as(int hora) => Lembrete(dias, tipo, titulo, texto, hora: hora);

  @override
  String toString() => 'Lembrete($dias, ${hora}h, $tipo: $titulo / $texto)';
}

/// The moment a reminder [dias] days after [agora] rings.
DateTime quandoLembrete(DateTime agora, int dias, [int hora = lembretesHora]) =>
    DateTime(agora.year, agora.month, agora.day + dias, hora);

/// The reminders of [agendaLembretes], each with the most concrete thing the
/// player has to lose or to win on that day if they haven't come back by
/// then. Each subject (the gift, the challenge, the Passe, the village) is
/// used once at most or, with several reminders a day, once a day and on
/// [_vezes] days at most; with nothing left, a friendly generic text.
List<Lembrete> escolherLembretes(EstadoLembretes e) {
  final usados = <String, List<int>>{};
  final out = <Lembrete>[];
  final agenda = agendaLembretes(e.agora, varios: e.varios);
  // Not the same first text every time the player leaves the game.
  var conversa = e.agora.day;
  String? ultimo;
  for (final (i, (dias, hora)) in agenda.indexed) {
    final quando = quandoLembrete(e.agora, dias, hora);
    Lembrete? escolhido;
    String? deste;
    for (final (assunto, fazer) in _candidatos(e, dias, quando)) {
      final dele = usados[assunto] ?? const <int>[];
      if (dele.contains(dias) ||
          dele.length >= (e.varios ? _vezes : 1) ||
          (e.varios && assunto == ultimo)) {
        continue;
      }
      final l = fazer();
      if (l == null) continue;
      (usados[assunto] ??= []).add(dias);
      deste = assunto;
      escolhido = l;
      break;
    }
    ultimo = deste;
    out.add(
      (escolhido ??
              (e.varios ? _conversa(dias, conversa++) : _generico(dias, i)))
          .as(hora),
    );
  }
  return out;
}

/// On how many days the same subject comes up, with several a day.
const _vezes = 2;

/// The subjects in order of importance for that day, each making its
/// reminder (or null when it has nothing to say).
List<(String, Lembrete? Function())> _candidatos(
  EstadoLembretes e,
  int dias,
  DateTime quando,
) {
  final mesmaTemporada =
      PasseDoCapi.temporada(quando) == PasseDoCapi.temporada(e.agora);
  // Tomorrow the gift streak goes on only if today's gift was taken;
  // after that (or without today's) it starts again at day 1.
  // (Later today it is today's gift, if it was not taken yet.)
  final proximoDia = dias == 0
      ? e.presenteDia
      : dias == 1 && e.presentePegoHoje
      ? (e.presenteDia + 1) % PresenteDiario.premios.length
      : 0;
  final premio = PresenteDiario.premios[proximoDia].texto;
  final temPresente = dias > 0 || !e.presentePegoHoje;
  return [
    (
      'arvore',
      () {
        // The streak is only at risk today, or tomorrow once today is lit.
        final n = e.arvoreDias;
        if (n == 0 || (dias == 0) == e.arvoreHoje || dias > 1) return null;
        return Lembrete(
          dias,
          'arvore',
          tr('Dia {n} da Estrela de Natal 🌟', {'n': n + 1}),
          tr('Termine uma partida hoje e não perca a sequência da árvore.'),
        );
      },
    ),
    (
      'natal',
      () => !NatalDoCapi.ativo(quando) || (dias == 0 && !e.natalHoje)
          ? null
          : Lembrete(
              dias,
              'natal',
              tr('Natal do Capi 🎄'),
              tr('Hoje tem um presente de Natal a mais. Vem abrir!'),
            ),
    ),
    (
      'volta',
      () => e.volta?.call(dias) != true
          ? null
          : Lembrete(
              dias,
              'volta',
              tr('O Capi sentiu sua falta 🐹'),
              tr('Volte hoje e ganhe {premios}.', {
                'premios': PresenteDeVolta.premios
                    .map((r) => r.texto)
                    .join(' + '),
              }),
            ),
    ),
    (
      'presente',
      () {
        if (proximoDia == 0 || !temPresente) return null;
        final dia = proximoDia + 1;
        return Lembrete(
          dias,
          'presente_sequencia',
          dia == PresenteDiario.premios.length
              ? tr('Dia 7: o maior presente 🎁')
              : tr('Dia {dia} do presente 🎁', {'dia': dia}),
          tr('Hoje tem {premio} esperando. Se faltar, volta ao dia 1.', {
            'premio': premio,
          }),
        );
      },
    ),
    (
      'desafio',
      () {
        final n = e.sequenciaDesafio;
        // At risk today until it is done, or tomorrow once it was.
        final risco =
            dias == 1 && e.desafioFeitoHoje || dias == 0 && !e.desafioFeitoHoje;
        if (!risco || n < 2) return null;
        return Lembrete(
          dias,
          'desafio_sequencia',
          trN(
            n,
            'Sequência de {n} dia em risco 🔥',
            'Sequência de {n} dias em risco 🔥',
          ),
          tr('Jogue o Desafio diário hoje para não perder a sequência.'),
        );
      },
    ),
    (
      'passe',
      () {
        if (!mesmaTemporada) return null;
        final n = e.passeProntos;
        if (n > 0) {
          final restam = PasseDoCapi.diasRestantes(quando);
          return Lembrete(
            dias,
            'passe_pronto',
            trN(
              n,
              '{n} prêmio do Passe esperando ⭐',
              '{n} prêmios do Passe esperando ⭐',
            ),
            restam <= 3
                ? trN(
                    restam,
                    'A temporada acaba em {n} dia. Pegue antes!',
                    'A temporada acaba em {n} dias. Pegue antes!',
                  )
                : tr('Abra o Passe do Capi e pegue tudo.'),
          );
        }
        final f = e.passeFaltam;
        if (f == null || f > 10 || e.passePremio.isEmpty) return null;
        return Lembrete(
          dias,
          'passe_perto',
          tr('Quase lá no Passe ⭐'),
          trN(
            f,
            'Falta {n} ponto para {premio}. Uma partida resolve!',
            'Faltam {n} pontos para {premio}. Uma partida resolve!',
            {'premio': e.passePremio},
          ),
        );
      },
    ),
    (
      'vila',
      () {
        final item = e.vilaItem;
        if (item == null) return null;
        return Lembrete(
          dias,
          'vila',
          tr('A vila pode crescer 🏡'),
          tr('Você já tem estrelas para construir {item}.', {'item': item}),
        );
      },
    ),
    (
      'presente',
      () => !temPresente
          ? null
          : Lembrete(
              dias,
              'presente',
              tr('Presente do Capi 🎁'),
              tr('Seu presente de hoje: {premio}. Vem pegar!', {
                'premio': premio,
              }),
            ),
    ),
  ];
}

/// Nothing special left to say on that day.
Lembrete _generico(int dias, int i) {
  // (The first day always has the gift to talk about.)
  final (titulo, texto) = switch (i) {
    0 || 2 => (
      tr('O Capi sentiu sua falta 🐹'),
      tr('As missões de hoje já chegaram.'),
    ),
    1 => (
      tr('A vila espera por você'),
      tr('Volte e continue construindo a vila do Capi!'),
    ),
    _ => (
      tr('Faz uma semana! 🐹'),
      tr('O Capi guardou um presente para você. Vem jogar uma partida!'),
    ),
  };
  return Lembrete(dias, 'generico', titulo, texto);
}

/// Capi's small talk, for several reminders a day: no two alike in a row.
Lembrete _conversa(int dias, int i) {
  const falas = [
    ('Uma partidinha? 🧩', 'Dois minutinhos e uma fase. Já arrumei as peças.'),
    ('O Capi sentiu sua falta 🐹', 'As missões de hoje já chegaram.'),
    ('Bora passar de fase? 🚀', 'A sua próxima fase está pronta. Vamos nessa!'),
    ('Pausa rápida ☕', 'Combina com uns blocos, né? Vem jogar.'),
    ('Que bagunça de peças! 🙈', 'Só você consegue encaixar tudo isso.'),
    ('Combo à vista 💥', 'Limpe duas linhas de uma vez e faça a festa.'),
    ('Psiu… sou eu, o Capi 🐹', 'Guardei o seu lugar. Vem jogar uma partida?'),
    ('A vila espera por você', 'Volte e continue construindo a vila do Capi!'),
    ('Estrelas esperando ⭐', 'Cada fase rende até 3. Quantas você pega hoje?'),
    ('Tem bloco caindo aqui 🧱', 'Preciso de ajuda na obra. Você vem?'),
  ];
  final (titulo, texto) = falas[i % falas.length];
  return Lembrete(dias, 'conversa', tr(titulo), tr(texto));
}

/// When Capi asks about the reminders outside the daily gift: back on the
/// menu after a level won, from level [faseMinima] on (the first real win
/// past the tutorial's level). The daily gift only asks from the second
/// day, and few players got there, so almost nobody heard the question.
/// Once in a player's life, whichever asks first; a "no" is final here.
abstract final class PerguntaLembretes {
  /// Levels won before Capi asks.
  static const faseMinima = 2;

  static bool deve(
    ProgressStore store, {
    required bool venceu,
    required bool suportado,
  }) =>
      suportado &&
      venceu &&
      store.levelsWon >= faseMinima &&
      !store.remindersAsked &&
      !store.remindersOn;

  /// Whoever said yes to one reminder a day at most is asked, once, whether
  /// Capi may call more often: a "no" keeps the one a day.
  static bool deveMais(ProgressStore store, {required bool suportado}) =>
      suportado &&
      store.remindersOn &&
      !store.lembretesVarios &&
      !store.hasSeen('lembretes_mais');
}
