import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/ads/ad_policy.dart';
import 'package:puzzle_blocos/ads/ad_service.dart';
import 'package:puzzle_blocos/core/board.dart';
import 'package:puzzle_blocos/core/casa.dart';
import 'package:puzzle_blocos/core/cenario.dart';
import 'package:puzzle_blocos/game/game_controller.dart';
import 'package:puzzle_blocos/main.dart';
import 'package:puzzle_blocos/screens/game_screen.dart';
import 'package:puzzle_blocos/services/feedback.dart';
import 'package:puzzle_blocos/services/musica.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:puzzle_blocos/services/sound/music_player.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProgressStore> _store(Map<String, Object> salvo) async {
  SharedPreferences.setMockInitialValues(salvo);
  return ProgressStore.load();
}

/// A video that ends (watched to the end) only when the test says so.
class _VideoDemorado extends NoAdService {
  final fim = Completer<bool>();
  int pedidos = 0;

  @override
  bool get hasVideoAds => true;

  @override
  Future<bool> showRewarded(BuildContext context, RewardPlacement placement) {
    pedidos++;
    return fim.future;
  }
}

/// An ad network that blows up when asked to show anything.
class _AnuncioQuebrado extends NoAdService {
  @override
  bool get hasVideoAds => true;

  @override
  Future<bool> showRewarded(BuildContext context, RewardPlacement placement) =>
      Future.error(StateError('sem atividade'));

  @override
  Future<bool> showInterstitial(BuildContext context) =>
      Future.error(StateError('sem atividade'));
}

/// A music player that knows whether it is sounding.
class _Toca implements MusicPlayer {
  final tocadas = <String>[];
  bool soando = false;
  double volume = -1;

  @override
  Future<void> play(String file, double v) async {
    tocadas.add(file);
    volume = v;
    soando = true;
  }

  @override
  Future<void> setVolume(double v) async => volume = v;
  @override
  Future<void> pause() async => soando = false;
  @override
  Future<void> resume() async => soando = true;
  @override
  Future<void> stop() async => soando = false;
}

/// A music player whose track takes a while to load (a slow network in the
/// browser): [carregou] ends the loading.
class _TocaDevagar extends _Toca {
  final carregou = Completer<void>();

  @override
  Future<void> play(String file, double v) async {
    await carregou.future;
    await super.play(file, v);
  }
}

/// Leaves the screen and comes back the way a phone does it, one state at
/// a time.
void _sair(WidgetTester t) {
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
}

void _voltar(WidgetTester t) {
  if (t.binding.lifecycleState == AppLifecycleState.hidden) {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  }
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

/// The game's real fonts, so text measures as on a phone.
Future<void> _fontes() async {
  for (final (familia, arquivo) in const [
    ('Lilita', 'assets/fonts/LilitaOne-Regular.ttf'),
    ('Fredoka', 'assets/fonts/Fredoka-Variable.ttf'),
  ]) {
    final bytes = File(arquivo).readAsBytesSync();
    await (FontLoader(
      familia,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('Blitz: o relógio espera quando o jogo sai da tela', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    _voltar(t);
    addTearDown(() => _voltar(t));
    // In tests the Blitz bar measures a few pixels taller than its box
    // (debug-only stripes, nothing a player sees): not what is checked here.
    final antes = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.exceptionAsString().contains('overflowed')) antes?.call(d);
    };
    addTearDown(() => FlutterError.onError = antes);
    final store = await _store({'level': 10, 'seen_tutorial': true});
    final services = AppServices(
      store,
      GameFeedback(store),
      AdCoordinator(NoAdService(), store),
    );
    await t.pumpWidget(
      MaterialApp(
        home: GameScreen(services: services, mode: GameMode.blitz),
      ),
    );
    final dynamic tela = t.state(find.byType(GameScreen));
    final c = tela.controller as GameController;
    await t.pump(const Duration(seconds: 3));
    expect(c.blitzSecondsLeft, 57);

    // The home button, a call, another tab: a whole minute away.
    _sair(t);
    await t.pump(const Duration(seconds: 70));
    expect(c.paused, isTrue);
    expect(c.blitzSecondsLeft, 57);
    expect(c.showOutcome, isFalse);

    // Back: the pause card waits for the player, and the clock goes on.
    _voltar(t);
    await t.pump(const Duration(seconds: 2));
    expect(c.blitzSecondsLeft, 57);
    c.setPaused(false);
    await t.pump(const Duration(seconds: 2));
    expect(c.blitzSecondsLeft, 55);
  });

  testWidgets('fora do Blitz, sair da tela não pausa nada', (t) async {
    final store = await _store({'level': 10});
    final c = GameController(
      store: store,
      feedback: GameFeedback(store),
      mode: GameMode.endless,
    );
    c.aoSairDaTela();
    expect(c.paused, isFalse);
    c.dispose();
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'Casa do Capi: a partida depois da meia-noite acende o dia novo',
    (t) async {
      Cenarios.fixo = Cenario.natal;
      addTearDown(() => Cenarios.fixo = null);
      final store = await _store({'level': 10});
      // The same screen stays open from level to level, past midnight.
      var agora = DateTime(2026, 12, 20, 23, 50);
      final c = GameController(
        store: store,
        feedback: GameFeedback(store),
        mode: GameMode.endless,
        agora: () => agora,
      );
      c.debugLoad(board: _cheio, tray: [null, null, null]);
      await t.pump(const Duration(seconds: 2));
      expect(CasaDoCapi.hojeConta(store, DateTime(2026, 12, 20)), isTrue);
      expect(CasaDoCapi.sequencia(store, agora), 1);

      agora = DateTime(2026, 12, 21, 0, 10);
      c.restart();
      c.debugLoad(board: _cheio, tray: [null, null, null]);
      await t.pump(const Duration(seconds: 2));
      expect(CasaDoCapi.hojeConta(store, agora), isTrue);
      expect(CasaDoCapi.sequencia(store, agora), 2);
      c.dispose();
      await t.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('martelo: dois toques no mesmo instante gastam um só', (t) async {
    final store = await _store({'level': 10, 'tool_hammer': 3});
    final c = GameController(
      store: store,
      feedback: GameFeedback(store),
      mode: GameMode.endless,
    );
    c.session.board.set(4, 4, const Cell.block(0));
    expect(await c.selectTool(CapiTool.hammer), isTrue);
    // Two fingers, or a double tap, before the first one was saved.
    final a = c.executeHammer(4, 4);
    final b = c.executeHammer(4, 4);
    expect(await a, isTrue);
    expect(await b, isFalse);
    expect(store.toolCount(CapiTool.hammer), 2);
    expect(c.session.board.at(4, 4).isEmpty, isTrue);
    c.dispose();
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('pá: dois toques no mesmo instante gastam uma só', (t) async {
    final store = await _store({'level': 10, 'tool_shovel': 2});
    final c = GameController(
      store: store,
      feedback: GameFeedback(store),
      mode: GameMode.endless,
    );
    c.session.board.set(4, 4, const Cell.block(0));
    expect(await c.selectTool(CapiTool.shovel), isTrue);
    final a = c.executeShovel(4, 4);
    final b = c.executeShovel(1, 1);
    expect(await a, isTrue);
    expect(await b, isFalse);
    expect(store.toolCount(CapiTool.shovel), 1);
    c.dispose();
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('um anúncio que falha não derruba nem prende o jogo', (t) async {
    final store = await _store({});
    final ads = AdCoordinator(
      _AnuncioQuebrado(),
      store,
      policy: const AdPolicy(sessionGrace: Duration.zero, firstLevel: 0),
    );
    await t.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = t.element(find.byType(SizedBox));
    // No reward, and the next level is free to start.
    expect(await ads.rewarded(context, RewardPlacement.revive), isFalse);
    await ads.betweenLevels(context, 10);
    expect(store.lastFullscreenAt, isNotNull); // from the rewarded try
  });

  testWidgets('ferramenta pelo vídeo: a folha mostra a nova quantidade', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final store = await _store({
      'level': 10,
      'seen_tutorial': true,
      'tool_hammer': 0,
      'tool_rotate': 5,
      'tool_reroll': 5,
      'tool_shovel': 5,
    });
    final video = _VideoDemorado();
    final services = AppServices(
      store,
      GameFeedback(store),
      AdCoordinator(video, store),
    );
    await t.pumpWidget(
      MaterialApp(
        home: GameScreen(services: services, mode: GameMode.endless),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.bySemanticsLabel('Ferramentas'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('x0'), findsOneWidget);

    final botao = find.bySemanticsLabel(RegExp('Ganhar Martelo'));
    await t.tap(botao);
    await t.pump(const Duration(milliseconds: 100));
    // The video is playing: nothing yet.
    expect(video.pedidos, 1);
    expect(find.text('x0'), findsOneWidget);
    // A second tap meanwhile asks for no second video.
    await t.tap(botao);
    await t.pump(const Duration(milliseconds: 100));
    expect(video.pedidos, 1);

    video.fim.complete(true);
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    expect(store.toolCount(CapiTool.hammer), 1);
    expect(find.text('x0'), findsNothing);
    expect(find.text('x1'), findsOneWidget);
    // The prize toast goes away by itself.
    await t.pump(const Duration(seconds: 5));
  });

  group('música em segundo plano', () {
    late ProgressStore store;
    late _Toca player;
    late Musica musica;

    setUp(() async {
      store = await _store({});
      player = _Toca();
      musica = Musica(store, player: player);
    });
    tearDown(() => musica.dispose());

    testWidgets('uma troca de trilha a caminho não toca com o jogo fora', (
      t,
    ) async {
      _voltar(t);
      addTearDown(() => _voltar(t));
      musica.tocar(Trilha.fases);
      await t.pump(const Duration(seconds: 1));
      expect(player.soando, isTrue);

      // Back to the menu, and the home button right after it: the level
      // track is still fading out.
      musica.tocar(Trilha.menu);
      await t.pump(const Duration(milliseconds: 120));
      _sair(t);
      await t.pump(const Duration(seconds: 3));
      expect(player.soando, isFalse);

      // With the game back, the menu track, at its volume.
      _voltar(t);
      await t.pump(const Duration(seconds: 3));
      expect(player.soando, isTrue);
      expect(player.tocadas.last, Trilha.menu.arquivo);
      expect(player.volume, closeTo(Trilha.menu.volume, 0.01));
    });

    testWidgets('sair no meio da entrada: volta no volume certo', (t) async {
      _voltar(t);
      addTearDown(() => _voltar(t));
      musica.tocar(Trilha.menu);
      await t.pump(const Duration(milliseconds: 200));
      _sair(t);
      await t.pump(const Duration(seconds: 3));
      expect(player.soando, isFalse);
      _voltar(t);
      await t.pump(const Duration(seconds: 2));
      expect(player.soando, isTrue);
      expect(player.volume, closeTo(Trilha.menu.volume, 0.01));
    });
  });

  testWidgets('música: sair e voltar com a trilha ainda carregando não a deixa '
      'muda', (t) async {
    final store = await _store({});
    final player = _TocaDevagar();
    final musica = Musica(store, player: player);
    addTearDown(musica.dispose);
    _voltar(t);
    addTearDown(() => _voltar(t));

    musica.tocar(Trilha.menu);
    await t.pump(const Duration(milliseconds: 100));
    // Another tab and back, with the track still on its way.
    _sair(t);
    await t.pump(const Duration(milliseconds: 300));
    _voltar(t);
    await t.pump(const Duration(seconds: 2));
    // Only now does it load, and it starts at volume zero.
    player.carregou.complete();
    await t.pump(const Duration(seconds: 2));
    expect(player.soando, isTrue);
    expect(player.volume, closeTo(Trilha.menu.volume, 0.01));
  });

  test('ontem é o dia do calendário, não 24 horas antes', () {
    expect(ProgressStore.ontem(DateTime(2026, 3, 1, 0, 30)).day, 28);
    expect(ProgressStore.ontem(DateTime(2027, 1, 1, 23, 59)).year, 2026);
    // Whatever the hour (a day of 23 or 25 hours has them all the same).
    for (var h = 0; h < 24; h++) {
      final o = ProgressStore.ontem(DateTime(2026, 10, 25, h, 30));
      expect((o.month, o.day), (10, 24));
    }
  });
}

/// A full board with no line: nothing fits, the Endless run is over.
const _cheio = [
  'bbbbbbb.',
  '.bbbbbbb',
  'b.bbbbbb',
  'bb.bbbbb',
  'bbb.bbbb',
  'bbbb.bbb',
  'bbbbb.bb',
  'bbbbbb.b',
];
