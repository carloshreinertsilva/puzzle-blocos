import '../core/casa.dart';
import '../core/eventos.dart';
import '../core/daily_missions.dart';

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/board.dart';
import '../core/game_session.dart';
import '../core/hint.dart';
import '../core/level.dart';
import '../core/missions.dart';
import '../core/passe.dart';
import '../core/ranking.dart';
import '../core/shapes.dart';
import '../l10n/idioma.dart';
import '../services/analytics.dart';
import '../services/avaliacao.dart';
import '../services/feedback.dart';
import '../services/progress_store.dart';
import '../services/ranking_servidor.dart';
import 'tutorial.dart';

enum GameMode { levels, endless, daily, tutorial, blitz, duel }

/// Mechanics explained with a short card the first time they show up.
enum Intro { rocks, toughRocks, gems, pups, doubleGoal }

/// How Capi reacts during a game (a short pop-up beside the tray).
enum CapiReaction { cheer, worried, hint }

/// Connects the rules ([GameSession]) to the scene and the Flutter screens.
class GameController extends ChangeNotifier {
  GameController({
    required this.store,
    required this.feedback,
    required this.mode,
    this.replayLevel,
    this.duelSeed,
    this.duelTargetScore,
    this.duelRivalName,
    DateTime? today,
    DateTime Function()? agora,
  }) : _hojeDado = today,
       _agora = agora ?? DateTime.now,
       today = today ?? (agora ?? DateTime.now)() {
    _start();
  }

  final ProgressStore store;
  final GameFeedback feedback;
  final GameMode mode;

  /// The day this screen opened (or the one a test gave): the Daily
  /// challenge's board and its prize belong to it.
  final DateTime today;
  final DateTime? _hojeDado;
  final DateTime Function() _agora;

  /// The day a match that ends now counts for. Not [today]: going from level
  /// to level, the same screen stays open past midnight, and those matches
  /// are the new day's (the Casa do Capi's streak, the day's Blitz stars).
  DateTime get _diaDaPartida => _hojeDado ?? _agora();

  /// Levels mode: an earlier level played again for its missing stars (the
  /// progress does not move on).
  final int? replayLevel;
  final int? duelSeed;
  final int? duelTargetScore;
  final String? duelRivalName;
  bool duelWon = false;

  /// Blitz mode: remaining time in seconds.
  int blitzSecondsLeft = 60;

  /// The Blitz clock never goes past this, bonuses and video included.
  static const blitzMaxSeconds = 90;

  /// Seconds a Blitz video adds once the clock has run out.
  static const blitzExtraSeconds = 10;

  /// Seconds the last Blitz clear added (0: none yet), and a counter that
  /// changes with each bonus so the clock can show "+3s" every time.
  int blitzLastBonus = 0;
  int blitzBonusTick = 0;

  /// Whether this Blitz already used its video for extra time.
  bool blitzExtraUsed = false;

  /// Blitz stars already paid this run (an extended run pays only the rest).
  int _blitzStarsGiven = 0;

  /// Seconds a Blitz clear adds: more for clearing several lines at once,
  /// and one more when it keeps a combo going.
  static int blitzTimeBonus({required int lines, required int combo}) {
    if (lines <= 0) return 0;
    final base = switch (lines) {
      1 => 1,
      2 => 3,
      _ => 5,
    };
    return base + (combo >= 2 ? 1 : 0);
  }

  Timer? _blitzTimer;

  /// After a win: the missions this attempt completed, what the level had
  /// before, and the stars added to the wallet (levels, daily and endless).
  int starBits = 0;

  /// The level's star challenges as they stand right now: the big move once
  /// done, "no second chance" until it is used, the win once won.
  int get liveStarBits {
    final s = session;
    final bits = Missions.earned(
      level: level.number,
      bestLines: s.bestLines,
      bestCombo: s.bestCombo,
      revived: s.revived,
    );
    return s.status == SessionStatus.won
        ? bits
        : bits & ~Missions.bit(Mission.win);
  }

  int previousStarBits = 0;
  int starsGained = 0;

  /// How many of [starsGained] came from the double weekend (a video doubles
  /// only the others).
  int estrelasDoFimDeSemana = 0;

  int get estrelasParaDobrar => starsGained - estrelasDoFimDeSemana;

  /// Saturdays and Sundays: [base] stars more, like bought ones (no pass
  /// points, no piggy bank). [antes] is the saving of the usual stars.
  void _dobrarNoFimDeSemana(int base, Future<void> antes) {
    if (base <= 0 || !Eventos.fimDeSemanaEmDobro(today)) return;
    estrelasDoFimDeSemana = base;
    starsGained += base;
    antes.then((_) => store.addBoughtStars(base));
  }

  int _endlessStarsGiven = 0;

  late GameSession session;

  /// True once the end-of-level card should show (after effects play out).
  bool showOutcome = false;
  bool paused = false;
  int bestScore = 0;
  bool newBest = false;

  /// Cards still to show before play starts.
  final List<Intro> intros = [];

  /// Scene hooks, set by the game.
  void Function(PlaceResult result, Piece piece)? onPlaced;
  void Function(List<ClearedCell> cleared)? onRevived;
  VoidCallback? onRestarted;

  /// Active tool targeting mode (Hammer, Shovel, Rotate).
  CapiTool? activeToolMode;

  /// Scene hooks for tools.
  void Function(CapiTool tool, List<ClearedCell> cleared)? onToolUsed;
  void Function(int slot)? onPieceRotated;
  VoidCallback? onTrayRerolled;

  /// Called when the attempt is ready to play (after any intro cards).
  VoidCallback? onReady;

  Timer? _outcomeTimer;
  Timer? _avaliacaoTimer;
  bool _counted = false;
  DateTime _startedAt = DateTime.now();

  /// Tutorial only: the current step (== steps.length once finished), what
  /// Capi says, and whether a step change is on its way.
  int tutorialStep = 0;
  String capiLine = '';
  bool capiCheer = false;
  bool _tutorialWaiting = false;
  Timer? _tutorialTimer;

  /// Outside the tutorial: Capi's pop-up (reaction and line), bumped by
  /// [capiSeq] so the same reaction twice still shows twice.
  CapiReaction? capiReaction;
  String capiSays = '';
  int capiSeq = 0;
  Timer? _capiTimer;

  /// After this long without a move, Capi suggests one.
  /// Without a move for this long, the hint lamp starts to pulse.
  static const idleHintAfter = Duration(seconds: 10);

  /// A little later the lamp opens and asks "want a hint?". It never
  /// covers the pieces: a player who is just thinking is left alone.
  static const hintOfferAfter = Duration(seconds: 15);
  Timer? _idleTimer;
  (int, int, int)? _idleHint;

  /// Hints Capi gives on his own in each game; after those, when the player
  /// is stuck he offers a paid hint (or the tools) instead.
  static const freeIdleHints = 1;
  int idleHints = 0;

  /// The hint lamp is pulsing (until the player moves).
  bool hintNudge = false;

  /// The hint lamp is open, asking (until the player moves).
  bool hintOffer = false;

  /// Free hints this game: one more with the Passe do Capi premium.
  int get freeHints =>
      freeIdleHints +
      (PasseDoCapi.premium(store, today) ? PasseDoCapi.dicasExtras : 0);

  /// Whether this game's free hint is still there.
  bool get freeHintLeft => idleHints < freeHints;

  /// The first levels teach the game: there Capi shows the move by
  /// himself instead of waiting to be asked.
  bool get _autoHint => mode == GameMode.levels && level.number <= 3;
  bool _warned = false;
  final _rng = Random();

  bool get endless => mode == GameMode.endless;
  bool get isBlitz => mode == GameMode.blitz;
  bool get isDuel => mode == GameMode.duel;

  /// Opened from a friend's challenge link (it has someone to beat).
  bool get isChallenge => duelRivalName != null;

  /// Stars a quick minigame can pay per day (see addStarsCapped).
  static const minigameStarsPerDay = 6;
  static const challengeStars = 3;
  bool get isReplay =>
      mode == GameMode.levels &&
      replayLevel != null &&
      replayLevel! < store.level;
  bool get tutorial => mode == GameMode.tutorial;
  bool get tutorialFinished =>
      tutorial && tutorialStep >= Tutorial.steps.length;
  LevelConfig get level => session.level;
  bool get playing =>
      session.status == SessionStatus.playing &&
      (!isBlitz || blitzSecondsLeft > 0) &&
      !paused &&
      intros.isEmpty &&
      !_tutorialWaiting &&
      !tutorialFinished;

  /// Where the hint hand points: (tray slot, row, col), or null. In the
  /// tutorial it is the step's move; otherwise Capi's suggestion when the
  /// player has been still for a while.
  (int, int, int)? get hint {
    if (!playing) return null;
    if (!tutorial) return _idleHint;
    final step = Tutorial.steps[tutorialStep];
    return (1, step.target.$1, step.target.$2);
  }

  void _react(CapiReaction reaction, String line) {
    capiReaction = reaction;
    capiSays = line;
    capiSeq++;
    _capiTimer?.cancel();
    _capiTimer = Timer(const Duration(milliseconds: 2600), () {
      capiReaction = null;
      notifyListeners();
    });
    notifyListeners();
  }

  /// The player touched a piece (or just moved): drop any hint and start
  /// the idle clock again.
  void noteActivity() {
    _idleTimer?.cancel();
    if (_idleHint != null || hintOffer || hintNudge) {
      _idleHint = null;
      hintOffer = false;
      hintNudge = false;
      if (capiReaction == CapiReaction.hint) capiReaction = null;
      notifyListeners();
    }
    if (tutorial || session.status != SessionStatus.playing) return;
    _idleTimer = Timer(idleHintAfter, () {
      if (!playing) return noteActivity();
      final move = suggestMove(session.board, session.tray);
      if (move == null) return;
      if (_autoHint && freeHintLeft) return _showHint(move);
      hintNudge = true;
      notifyListeners();
      _idleTimer = Timer(hintOfferAfter - idleHintAfter, () {
        if (!playing) return noteActivity();
        hintOffer = true;
        notifyListeners();
      });
    });
  }

  /// The hint lamp was tapped: shows this game's free hint, if it is
  /// still there. False when a hint now has to be paid for.
  bool showFreeHint() {
    if (!freeHintLeft) return false;
    final extra = idleHints >= freeIdleHints;
    if (!showPaidHint()) return false;
    if (extra) Analytics.event('passe_vantagem', {'tipo': 'dica'});
    return true;
  }

  void _showHint((int, int, int) move) {
    idleHints++;
    hintOffer = false;
    hintNudge = false;
    _idleHint = move;
    _react(
      CapiReaction.hint,
      _pick([
        tr('Que tal aqui?'),
        tr('Psiu! Tenta aqui.'),
        tr('Olha esse cantinho!'),
      ]),
    );
  }

  /// The paid hint was paid: Capi shows a move. False when there is none.
  bool showPaidHint() {
    if (!playing) return false;
    final move = suggestMove(session.board, session.tray);
    if (move == null) return false;
    _idleTimer?.cancel();
    _showHint(move);
    return true;
  }

  String _pick(List<String> lines) => lines[_rng.nextInt(lines.length)];

  /// Below this level the Daily challenge deals gentler pieces.
  static const _diarioSuaveAte = 10;

  void _start() {
    final config = switch (mode) {
      GameMode.endless || GameMode.tutorial => LevelConfig.endless(),
      // Every Blitz has a seed, so its "challenge a friend" link replays
      // the same start.
      GameMode.blitz => LevelConfig.blitz(
        seed: duelSeed ?? _rng.nextInt(1000000),
      ),
      GameMode.duel => LevelConfig.duel(
        seed: duelSeed ?? 12345,
        targetScore: duelTargetScore ?? 1000,
        rivalName: duelRivalName ?? tr('Rival'),
      ),
      GameMode.daily => LevelGenerator.daily(today),
      GameMode.levels => LevelGenerator.build(replayLevel ?? store.level),
    };
    session = GameSession(
      config,
      rng: config.seed != null ? Random(config.seed!) : null,
      failStreak: mode == GameMode.levels
          ? store.failStreakFor(config.number)
          // The Daily challenge opens early: gentler pieces for who is new.
          : mode == GameMode.daily && store.level < _diarioSuaveAte
          ? 3
          : 0,
    );
    bestScore = mode == GameMode.blitz ? store.blitzBestScore : store.bestScore;
    Analytics.event('level_start', {'mode': mode.name, 'level': config.number});
    _startedAt = DateTime.now();
    blitzSecondsLeft = 60;
    blitzLastBonus = 0;
    blitzExtraUsed = false;
    _blitzStarsGiven = 0;
    _blitzTimer?.cancel();
    _socorroTimer?.cancel();
    if (mode == GameMode.blitz) {
      _startBlitzTimer();
    }
    duelWon = false;
    newBest = false;
    showOutcome = false;
    paused = false;
    _counted = false;
    starBits = 0;
    starsGained = 0;
    estrelasDoFimDeSemana = 0;
    _endlessStarsGiven = 0;
    previousStarBits = mode == GameMode.levels
        ? store.levelStars(config.number)
        : 0;
    intros
      ..clear()
      ..addAll(_introsFor(config));
    _warned = false;
    capiReaction = null;
    idleHints = 0;
    hintOffer = false;
    hintNudge = false;
    _idleHint = null;
    if (tutorial) {
      Analytics.event('tutorial_begin');
      _loadTutorialStep(0);
    }
    noteActivity();
  }

  /// The first piece the player ever puts on the board: how long it took
  /// from the first open.
  void _talvezPrimeiraPeca() {
    if (store.hasSeen('primeira_peca')) return;
    store.markSeen('primeira_peca');
    final primeira = store.firstOpenAt;
    Analytics.event('primeira_peca', {
      'modo': mode.name,
      'segundos': primeira == null
          ? 0
          : DateTime.now().difference(primeira).inSeconds,
    });
  }

  void _loadTutorialStep(int index, {String? say}) {
    tutorialStep = index;
    _tutorialWaiting = false;
    capiCheer = tutorialFinished;
    if (tutorialFinished) {
      capiLine = Tutorial.done;
      store.markSeen('tutorial');
      for (var r = 0; r < Board.size; r++) {
        for (var c = 0; c < Board.size; c++) {
          session.board.set(r, c, const Cell.empty());
        }
      }
      session.tray = [null, null, null];
      onRestarted?.call();
      return;
    }
    final step = Tutorial.steps[index];
    capiLine = say ?? step.say;
    for (var r = 0; r < Board.size; r++) {
      for (var c = 0; c < Board.size; c++) {
        final ch = step.board[r][c];
        session.board.set(
          r,
          c,
          ch == '.' ? const Cell.empty() : Cell.block(int.parse(ch)),
        );
      }
    }
    final shape = allShapes.firstWhere((s) => s.id == step.piece);
    session.tray = [null, Piece(shape), null];
    session.refreshStatus();
    onRestarted?.call();
  }

  /// Capi cheers big moves and gets worried once when the board fills up.
  void _reactTo(PlaceResult result) {
    final lines = result.outcome.lines;
    if (lines >= 2 || (lines > 0 && result.combo >= 3)) {
      _react(
        CapiReaction.cheer,
        _pick([
          tr('Uhul!'),
          tr('Mandou bem!'),
          tr('Que construção!'),
          tr('Isso aí!'),
        ]),
      );
    } else if (!_warned &&
        session.board.filledCount >= Board.size * Board.size * 0.6) {
      _warned = true;
      _react(CapiReaction.worried, tr('Eita, tá enchendo! Limpa uma linha.'));
    }
  }

  void _afterTutorialMove(PlaceResult result) {
    final step = Tutorial.steps[tutorialStep];
    final ok = result.outcome.lines >= step.needLines;
    _tutorialWaiting = true;
    capiCheer = ok;
    _tutorialTimer?.cancel();
    if (ok) {
      final proximo = tutorialStep + 1;
      Analytics.event('tutorial_passo', {'passo': proximo});
      if (proximo >= Tutorial.steps.length) {
        Analytics.event('tutorial_fim', {
          'segundos': DateTime.now().difference(_startedAt).inSeconds,
        });
      }
    }
    _tutorialTimer = Timer(Duration(milliseconds: ok ? 1100 : 700), () {
      ok
          ? _loadTutorialStep(tutorialStep + 1)
          : _loadTutorialStep(tutorialStep, say: Tutorial.retry);
      notifyListeners();
    });
  }

  /// Ends the tutorial right away (the "Pular" button).
  void skipTutorial() {
    if (!tutorial) return;
    _tutorialTimer?.cancel();
    Analytics.event('tutorial_pulado', {'passo': tutorialStep});
    _loadTutorialStep(Tutorial.steps.length);
    notifyListeners();
  }

  List<Intro> _introsFor(LevelConfig c) => [
    if (c.hasRockGoal && !store.hasSeen(Intro.rocks.name)) Intro.rocks,
    if (c.hasToughRocks && !store.hasSeen(Intro.toughRocks.name))
      Intro.toughRocks,
    if (c.gemsTarget > 0 && !store.hasSeen(Intro.gems.name)) Intro.gems,
    if (c.hasPupGoal && !store.hasSeen(Intro.pups.name)) Intro.pups,
    if (c.goalCount > 1 && !store.hasSeen(Intro.doubleGoal.name))
      Intro.doubleGoal,
  ];

  void dismissIntro() {
    if (intros.isEmpty) return;
    store.markSeen(intros.removeAt(0).name);
    if (intros.isEmpty) onReady?.call();
    notifyListeners();
  }

  void place(int slot, int r, int c) {
    if (!playing || !session.canPlace(slot, r, c)) return;
    final piece = session.tray[slot]!;
    final result = session.place(slot, r, c);
    _talvezPrimeiraPeca();
    // The tutorial deals its own pieces, step by step.
    if (tutorial) session.tray = [null, null, null];

    final out = result.outcome;
    if (out.lines > 0) {
      feedback.clear(result.combo, out.lines);
    } else {
      feedback.place();
    }
    store.recordMove(
      lines: out.lines,
      combo: result.combo,
      gems: out.gems,
      rocks: out.rocksBroken,
      pups: out.pups,
    );
    if (out.lines > 0) {
      DailyMissionsManager.reportEvent(
        store,
        DailyMissionType.clearLines,
        out.lines,
      );
    }
    if (result.combo >= 2) {
      DailyMissionsManager.reportEvent(store, DailyMissionType.makeCombos, 1);
    }
    onPlaced?.call(result, piece);

    if (isBlitz && out.lines > 0) {
      final antes = blitzSecondsLeft;
      blitzSecondsLeft = min(
        blitzMaxSeconds,
        blitzSecondsLeft +
            blitzTimeBonus(lines: out.lines, combo: result.combo),
      );
      if (blitzSecondsLeft > antes) {
        blitzLastBonus = blitzSecondsLeft - antes;
        blitzBonusTick++;
      }
    }
    if (isChallenge && !duelWon && session.score >= (duelTargetScore ?? 1000)) {
      duelWon = true;
      _react(CapiReaction.cheer, tr('Passou o rival!'));
    }

    if (tutorial) {
      _afterTutorialMove(result);
    } else if (session.status != SessionStatus.playing) {
      _finish();
    } else {
      _reactTo(result);
    }
    noteActivity();
    notifyListeners();
  }

  Timer? _socorroTimer;

  /// On the first levels Capi makes room instead of letting the player lose
  /// ([GameSession.podeSocorrer]), after a moment to see what happened.
  bool _talvezSocorrer() {
    if (!session.podeSocorrer) return false;
    final presa = session;
    _react(CapiReaction.worried, tr('Ficou sem espaço? Eu abro pra você!'));
    Analytics.event('socorro', {'level': level.number});
    _socorroTimer?.cancel();
    _socorroTimer = Timer(const Duration(milliseconds: 900), () {
      if (_disposed || !identical(presa, session) || !session.podeSocorrer) {
        return;
      }
      final cleared = session.socorrer();
      feedback.revive();
      noteActivity();
      onRevived?.call(cleared);
      if (session.status != SessionStatus.playing) _finish();
      notifyListeners();
    });
    return true;
  }

  void _finish() {
    if (_talvezSocorrer()) return;
    final won = session.status == SessionStatus.won;
    Analytics.event('level_end', {
      'mode': mode.name,
      'level': level.number,
      'success': won ? 1 : 0,
      'score': session.score,
      'revived': session.revived ? 1 : 0,
      'progress': progressPercent,
      'moves': session.moves,
      'seconds': DateTime.now().difference(_startedAt).inSeconds,
      'attempt': mode == GameMode.levels ? session.failStreak + 1 : 1,
    });
    if (!_counted) {
      _counted = true;
      store.recordGame(levelWon: won);
      // Any match lights the day on the Christmas star's streak.
      if (mode != GameMode.tutorial) {
        unawaited(CasaDoCapi.registrarPartida(store, _diaDaPartida));
      }
    }
    switch (mode) {
      case GameMode.levels when won:
        if (!isReplay) {
          store.setLevel(level.number + 1);
          _marcarNoRanking(Quadro.fases, 1);
        }
        store.setFailStreak(level.number, 0);
        _awardLevelStars();
        DailyMissionsManager.reportEvent(store, DailyMissionType.playLevels, 1);
      case GameMode.levels:
        store.setFailStreak(
          level.number,
          store.failStreakFor(level.number) + 1,
        );
      case GameMode.daily when won:
        if (!store.dailyDone(today)) {
          starsGained = Missions.daily;
          final base = store.addStars(starsGained);
          // Passe premium: double stars, the extra ones like bought stars
          // (no pass points, no piggy bank).
          var salvo = base;
          if (PasseDoCapi.premium(store, today)) {
            final extra =
                Missions.daily * (PasseDoCapi.multiplicadorDesafio - 1);
            starsGained += extra;
            salvo = base.then((_) => store.addBoughtStars(extra));
            Analytics.event('passe_vantagem', {
              'tipo': 'desafio',
              'estrelas': extra,
            });
          }
          _dobrarNoFimDeSemana(Missions.daily, salvo);
        }
        store.completeDaily(today);
      case GameMode.blitz:
        _blitzTimer?.cancel();
        // A run extended with a video counts as the same game.
        if (!blitzExtraUsed) {
          DailyMissionsManager.reportEvent(
            store,
            DailyMissionType.playBlitz,
            1,
          );
        }
        _payChallenge();
        // One star per 1,500 points, up to 3 a run and a few a day.
        final dueBlitz = min(3, session.score ~/ 1500);
        final novas = dueBlitz - _blitzStarsGiven;
        _blitzStarsGiven = max(_blitzStarsGiven, dueBlitz);
        store
            .addStarsCapped(
              'blitz',
              max(0, novas),
              minigameStarsPerDay,
              _diaDaPartida,
            )
            .then((n) {
              starsGained += n;
              if (!_disposed) notifyListeners();
            });
        _marcarNoRanking(Quadro.blitz, session.score);
        if (session.score > store.blitzBestScore) {
          newBest = true;
          bestScore = session.score;
          store.recordBlitzScore(session.score);
        }
      case GameMode.duel:
        _payChallenge();
      case GameMode.daily || GameMode.tutorial:
        break;
      case GameMode.endless:
        DailyMissionsManager.reportEvent(
          store,
          DailyMissionType.playEndless,
          session.score,
        );
        // A revived run pays only the stars its extra points add.
        final due = Missions.forEndless(session.score);
        starsGained = due - _endlessStarsGiven;
        _endlessStarsGiven = due;
        store.addStars(starsGained);
        _marcarNoRanking(Quadro.infinito, session.score);
        if (session.score > store.bestScore) {
          newBest = true;
          bestScore = session.score;
          store.setBestScore(session.score);
        }
    }
    _outcomeTimer?.cancel();
    _avaliacaoTimer?.cancel();
    _outcomeTimer = Timer(Duration(milliseconds: won ? 1300 : 700), () {
      won ? feedback.win() : feedback.lose();
      showOutcome = true;
      notifyListeners();
      if (won && mode == GameMode.levels && !isReplay) {
        // A level won: maybe the store's rating window, once the card is up.
        // Only after a great one: all 3 star challenges in this match.
        final fase = level.number;
        final estrelas = Missions.count(starBits);
        _avaliacaoTimer = Timer(
          const Duration(milliseconds: 1600),
          () => Avaliacao.talvezPedir(store, fase, estrelas: estrelas),
        );
      }
    });
  }

  void _awardLevelStars() {
    starBits = Missions.earned(
      level: level.number,
      bestLines: session.bestLines,
      bestCombo: session.bestCombo,
      revived: session.revived,
    );
    final all = previousStarBits | starBits;
    starsGained = Missions.count(all) - Missions.count(previousStarBits);
    store.setLevelStars(level.number, all);
    _dobrarNoFimDeSemana(starsGained, store.addStars(starsGained));
  }

  /// How close this attempt is, 0 to 100: the share of the level's goals
  /// done or, without a goal (Endless, Blitz), of the record.
  int get progressPercent {
    if (!level.isEndless && !level.isBlitz) return session.goalPercent;
    if (bestScore <= 0) return 100;
    return (100 * session.score / bestScore).floor().clamp(0, 100);
  }

  bool get canRevive =>
      session.status == SessionStatus.lost && !session.revived;

  void revive() {
    if (!canRevive) return;
    final cleared = session.revive();
    if (mode == GameMode.levels) {
      // The loss did not stick, so undo its effect on the next attempt.
      store.setFailStreak(
        level.number,
        (store.failStreakFor(level.number) - 1).clamp(0, 99),
      );
    }
    feedback.revive();
    Analytics.event('revive', {'mode': mode.name, 'level': level.number});
    showOutcome = false;
    noteActivity();
    onRevived?.call(cleared);
    if (session.status != SessionStatus.playing) _finish();
    notifyListeners();
  }

  // --- Capi Tools (Step 2) ---

  void cancelToolMode() {
    activeToolMode = null;
    notifyListeners();
  }

  /// No tools in a Duel: both players get the same pieces and nothing
  /// else, so stocked tools give no one an edge.
  bool get toolsAllowed => !isDuel;

  /// Using a tool changes the game first and saves the count after, all in
  /// one go: nothing waits on the phone's storage in between. (It used to
  /// wait before acting; a second tap in that moment spent a second tool on
  /// a cell already broken, and a Blitz that ended meanwhile was left with
  /// no result card.)
  Future<bool> selectTool(CapiTool tool) async {
    if (!playing || !toolsAllowed || store.toolCount(tool) <= 0) return false;
    Analytics.event('tool_use', {'tool': tool.name});
    if (tool == CapiTool.reroll) {
      final salvo = store.useTool(CapiTool.reroll);
      session.useReroll();
      feedback.pick();
      _react(CapiReaction.cheer, tr('Peças novinhas na mão!'));
      onTrayRerolled?.call();
      // A new tray that fits nowhere ends the game like any other move.
      if (session.status != SessionStatus.playing) _finish();
      noteActivity();
      notifyListeners();
      await salvo;
      return true;
    }
    activeToolMode = tool;
    _react(CapiReaction.hint, tool.actionPrompt);
    notifyListeners();
    return true;
  }

  Future<bool> executeHammer(int r, int c) async {
    if (!playing ||
        activeToolMode != CapiTool.hammer ||
        !session.canBreakCell(r, c) ||
        store.toolCount(CapiTool.hammer) <= 0) {
      return false;
    }
    activeToolMode = null;
    final cleared = session.useHammer(r, c);
    if (cleared == null) {
      notifyListeners();
      return false;
    }
    final salvo = store.useTool(CapiTool.hammer);
    feedback.clear(0, 1);
    _react(CapiReaction.cheer, tr('Quebrou!'));
    onToolUsed?.call(CapiTool.hammer, [cleared]);
    if (session.status != SessionStatus.playing) {
      _finish();
    }
    noteActivity();
    notifyListeners();
    await salvo;
    return true;
  }

  Future<bool> executeShovel(int r, int c) async {
    if (!playing ||
        activeToolMode != CapiTool.shovel ||
        store.toolCount(CapiTool.shovel) <= 0) {
      return false;
    }
    activeToolMode = null;
    final salvo = store.useTool(CapiTool.shovel);
    final cleared = session.useShovel(r, c);
    feedback.clear(1, 2);
    _react(CapiReaction.cheer, tr('Limpou geral!'));
    onToolUsed?.call(CapiTool.shovel, cleared);
    if (session.status != SessionStatus.playing) {
      _finish();
    }
    noteActivity();
    notifyListeners();
    await salvo;
    return true;
  }

  Future<bool> executeRotate(int slot) async {
    if (!playing ||
        activeToolMode != CapiTool.rotate ||
        !session.canRotatePiece(slot) ||
        store.toolCount(CapiTool.rotate) <= 0) {
      return false;
    }
    activeToolMode = null;
    final piece = session.useRotate(slot);
    if (piece == null) {
      notifyListeners();
      return false;
    }
    final salvo = store.useTool(CapiTool.rotate);
    feedback.pick();
    _react(CapiReaction.cheer, tr('Girou!'));
    onPieceRotated?.call(slot);
    if (session.status != SessionStatus.playing) {
      _finish();
    }
    noteActivity();
    notifyListeners();
    await salvo;
    return true;
  }

  /// Retry this level, or move on to the next one after a win.
  void restart() {
    _outcomeTimer?.cancel();
    _avaliacaoTimer?.cancel();
    _start();
    onRestarted?.call();
    if (intros.isEmpty) onReady?.call();
    notifyListeners();
  }

  /// Test scenarios only: wins the attempt as if the goals were met.
  void debugWin() {
    if (tutorial || session.status != SessionStatus.playing) return;
    if (isChallenge) {
      final target = duelTargetScore ?? 1000;
      if (session.score < target) {
        session.score = target + 50;
      }
      duelWon = true;
    }
    session.status = SessionStatus.won;
    _finish();
    notifyListeners();
  }

  /// Test scenarios only: replaces the board (`.` empty, `b` and `0` to `6`
  /// blocks, `g` gem, `p` pup, `r`/`R` rocks) and/or the tray, then checks
  /// for a win or loss as if a move had just been made.
  void debugLoad({List<String>? board, List<Shape?>? tray}) {
    if (board != null) {
      for (var r = 0; r < Board.size; r++) {
        for (var c = 0; c < Board.size; c++) {
          session.board.set(r, c, switch (board[r][c]) {
            'b' => const Cell.block(0),
            // A block of color 0 to 6 (Palette.blocks).
            final n when '0123456'.contains(n) => Cell.block(int.parse(n)),
            'g' => const Cell.block(0, gem: true),
            'p' => const Cell.block(0, pup: true),
            'r' => const Cell.rock(1),
            'R' => const Cell.rock(2),
            _ => const Cell.empty(),
          });
        }
      }
    }
    if (tray != null) {
      session.tray = [for (final s in tray) s == null ? null : Piece(s)];
    }
    session.refreshStatus();
    if (session.status != SessionStatus.playing) _finish();
    notifyListeners();
  }

  /// This match's score on board [q] (see Ranking.marcar), sent to the
  /// boards right away: the player is on them even when going from level
  /// to level without passing by the menu. The records set right after
  /// this call are kept before the send reads them.
  void _marcarNoRanking(Quadro q, int pontos) {
    unawaited(
      Ranking.marcar(
        store,
        q,
        pontos,
        DateTime.now(),
      ).then((_) => RankingSync.enviar(store)),
    );
  }

  /// A friend's challenge beaten for the first time pays its stars. Duels
  /// started from the menu have no one to beat: they set the score to send.
  void _payChallenge() {
    if (!isChallenge) return;
    final target = duelTargetScore ?? 1000;
    if (session.score < target) return;
    duelWon = true;
    final seed = level.seed;
    if (!isChallenge || seed == null || store.duelSeedWon(seed)) return;
    store
      ..recordDuelWin()
      ..markDuelSeedWon(seed);
    starsGained += challengeStars;
    store.addStars(challengeStars);
  }

  void _startBlitzTimer() {
    _blitzTimer?.cancel();
    _blitzTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (paused || !playing) return;
      if (blitzSecondsLeft > 0) {
        blitzSecondsLeft--;
        if (blitzSecondsLeft == 10) {
          feedback.click();
          _react(CapiReaction.worried, tr('10 segundos!'));
        } else if (blitzSecondsLeft <= 3 && blitzSecondsLeft > 0) {
          feedback.click();
        } else if (blitzSecondsLeft == 0) {
          timer.cancel();
          _finishBlitz();
        }
        notifyListeners();
      }
    });
  }

  /// The Blitz clock ran out and this run may still buy more time with a
  /// video: once per run, and never in a duel against a friend.
  bool get canBlitzExtraTime =>
      isBlitz &&
      !isChallenge &&
      !blitzExtraUsed &&
      blitzSecondsLeft == 0 &&
      session.status == SessionStatus.won;

  /// The video was watched: the same run goes on for a few more seconds.
  void addBlitzExtraTime() {
    if (!canBlitzExtraTime) return;
    blitzExtraUsed = true;
    _outcomeTimer?.cancel();
    showOutcome = false;
    blitzSecondsLeft = min(blitzMaxSeconds, blitzExtraSeconds);
    blitzLastBonus = blitzSecondsLeft;
    blitzBonusTick++;
    session.status = SessionStatus.playing;
    feedback.revive();
    Analytics.event('blitz_extra_time', {'score': session.score});
    noteActivity();
    _startBlitzTimer();
    notifyListeners();
  }

  void _finishBlitz() {
    _blitzTimer?.cancel();
    session.status = SessionStatus.won;
    _finish();
    notifyListeners();
  }

  void setPaused(bool v) {
    paused = v;
    notifyListeners();
  }

  /// The game left the screen (the home button, a call, another app on top,
  /// another browser tab). Where the clock counts (Blitz) the match waits on
  /// the pause card; it used to run out, and end, with nobody looking.
  void aoSairDaTela() {
    if (isBlitz && playing) setPaused(true);
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _socorroTimer?.cancel();
    _outcomeTimer?.cancel();
    _avaliacaoTimer?.cancel();
    _tutorialTimer?.cancel();
    _capiTimer?.cancel();
    _idleTimer?.cancel();
    _blitzTimer?.cancel();
    super.dispose();
  }
}
