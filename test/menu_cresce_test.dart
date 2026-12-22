import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/ads/ad_service.dart';
import 'package:puzzle_blocos/core/dica_do_dia.dart';
import 'package:puzzle_blocos/core/novidades.dart';
import 'package:puzzle_blocos/game/onboarding.dart';
import 'package:puzzle_blocos/main.dart';
import 'package:puzzle_blocos/services/feedback.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:puzzle_blocos/ui/destaque.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A player who knows the menu (tutorial, guide and the daily gift done),
/// at [level], with [extra] on top.
Future<AppServices> _servicos(
  int level, [
  Map<String, Object> extra = const {},
]) async {
  SharedPreferences.setMockInitialValues({
    'seen_tutorial': true,
    'seen_menu': true,
    'seen_guia_menu': true,
    'giftShown': ProgressStore.dayKey(DateTime.now()),
    'level': level,
    ...extra,
  });
  final store = await ProgressStore.load();
  return AppServices(
    store,
    GameFeedback(store),
    AdCoordinator(NoAdService(), store),
  );
}

/// Capi's lines about the modes up to the Tower, heard already.
const _modosOuvidos = <String, Object>{
  'seen_news_endless': true,
  'seen_news_obras': true,
  'seen_news_daily': true,
  'seen_news_blitz': true,
  'seen_news_duel': true,
  'seen_news_tower': true,
};

/// A few frames: the menu has endless animations (no pumpAndSettle).
Future<void> _passa(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _botao(String rotulo) => find.bySemanticsLabel(rotulo);

const _sempre = ['Guarda-Roupa', 'Vila do Capi', 'Configurações'];
const _depois = [
  'Modos',
  'Desafio diário',
  'Missões Diárias',
  'Passe do Capi',
  'Ranking',
  'Convidar amigos',
];

void _soAparecem(List<String> visiveis) {
  for (final r in [..._sempre, ...visiveis]) {
    expect(_botao(r), findsOneWidget, reason: '$r na tela');
  }
  for (final r in _depois.where((r) => !visiveis.contains(r))) {
    expect(_botao(r), findsNothing, reason: '$r ainda escondido');
  }
}

void main() {
  testWidgets('fase 1: só o essencial, nada trancado ocupando espaço', (
    tester,
  ) async {
    final services = await _servicos(1);
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    expect(find.byType(Destaque), findsNothing);
    expect(_botao('Jogar · Fase 1'), findsOneWidget);
    _soAparecem(const []);
    expect(find.textContaining('Libera na fase'), findsNothing);
  });

  testWidgets('fase 5: o Infinito abre e o Capi aponta para Modos, ao lado '
      'do Jogar', (tester) async {
    final services = await _servicos(5, {
      'bestScore': 12480,
      'seen_news_daily': true,
      'seen_news_duel': true,
      'seen_${MenuNews.missoes.key}': true,
      'seen_${MenuNews.convite.key}': true,
    });
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    _soAparecem(const [
      'Modos',
      'Desafio diário',
      'Missões Diárias',
      'Convidar amigos',
    ]);
    expect(find.textContaining('Liberei o modo Infinito'), findsOneWidget);
    // The spotlight is on Modos, by "Jogar".
    final jogar = tester.getRect(_botao('Jogar · Fase 5'));
    final modos = tester.getRect(_botao('Modos'));
    expect(modos.left, greaterThan(jogar.right));
    expect(modos.width, lessThan(jogar.width));

    await tester.tap(find.text('Bora!'));
    await _passa(tester);
    expect(find.byType(Destaque), findsNothing);
    expect(services.store.hasSeen(MenuNews.endless.key), isTrue);

    // Inside it, the Infinito with the player's record.
    await tester.tap(_botao('Modos'));
    await _passa(tester);
    expect(_botao('Infinito'), findsOneWidget);
    expect(find.text('Recorde 12.480'), findsOneWidget);
  });

  testWidgets('fase 3: o Desafio diário e o Duelo (em Modos), uma fala por '
      'vez', (tester) async {
    final services = await _servicos(3);
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    _soAparecem(const ['Modos', 'Desafio diário']);
    expect(find.textContaining('o Desafio diário!'), findsOneWidget);
    await tester.tap(find.text('Bora!'));
    await _passa(tester);
    expect(find.textContaining('Novo modo Duelo'), findsOneWidget);
  });

  testWidgets('fase 10: Passe e Ranking, depois das Missões e do convite', (
    tester,
  ) async {
    final services = await _servicos(10, {
      ..._modosOuvidos,
      'seen_${Onboarding.menuQueCresce}': true,
    });
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    _soAparecem(const [
      'Modos',
      'Desafio diário',
      'Missões Diárias',
      'Passe do Capi',
      'Ranking',
      'Convidar amigos',
    ]);
    expect(find.byType(Destaque), findsOneWidget);
    expect(find.textContaining('Chegaram as Missões Diárias'), findsOneWidget);
    await tester.tap(find.text('Bora!'));
    await _passa(tester);
    expect(find.textContaining('no Passe do Capi'), findsOneWidget);
    expect(find.textContaining('Chegaram as Missões'), findsNothing);
    await tester.tap(find.text('Bora!'));
    await _passa(tester);
    expect(find.textContaining('Chame os amigos'), findsOneWidget);
    await tester.tap(find.text('Bora!'));
    await _passa(tester);
    expect(find.byType(Destaque), findsNothing);
  });

  testWidgets('fase 12: o convite aparece ao lado da estrada e o Capi conta', (
    tester,
  ) async {
    final services = await _servicos(12, {
      ..._modosOuvidos,
      'seen_${Onboarding.menuQueCresce}': true,
      'seen_${MenuNews.missoes.key}': true,
      'seen_${MenuNews.passeRanking.key}': true,
    });
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    _soAparecem(_depois);
    expect(find.textContaining('Chame os amigos'), findsOneWidget);
    // On the left, under the missions and over the line of "Jogar".
    final convite = tester.getRect(_botao('Convidar amigos'));
    final missoes = tester.getRect(_botao('Missões Diárias'));
    final jogar = tester.getRect(_botao('Jogar · Fase 12'));
    expect(convite.left, missoes.left);
    expect(convite.top, greaterThanOrEqualTo(missoes.bottom));
    expect(convite.bottom, lessThan(jogar.top));
  });

  testWidgets('jogador antigo na fase 15: tudo na tela, sem enxurrada de '
      'falas', (tester) async {
    final services = await _servicos(15, _modosOuvidos);
    final store = services.store;
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    _soAparecem(_depois);
    expect(find.byType(Destaque), findsNothing);
    expect(store.hasSeen(Onboarding.menuQueCresce), isTrue);
    expect(Onboarding.pendingNews(store), isEmpty);

    // Nor later on.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    expect(find.byType(Destaque), findsNothing);
  });

  testWidgets('o que o jogador já abriu continua no menu', (tester) async {
    final services = await _servicos(2, {
      'seen_opened_passe': true,
      'seen_opened_missions': true,
    });
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    _soAparecem(const ['Passe do Capi', 'Missões Diárias']);
  });

  group('regras', () {
    test('limiares em ordem, depois dos primeiros modos', () {
      expect(Onboarding.modosAt, Onboarding.duelAt);
      expect(Onboarding.missoesAt, greaterThan(Onboarding.dailyAt));
      expect(Onboarding.conviteAt, lessThan(Onboarding.passeAt));
    });

    test('um jogador novo ouve cada coisa ao chegar nela', () async {
      SharedPreferences.setMockInitialValues({'level': 1});
      final s = await ProgressStore.load();
      Onboarding.conhecerMenu(s);
      await s.setLevel(Onboarding.missoesAt);
      for (final n in Onboarding.pendingNews(s)) {
        if (n.fase == 0) await s.markSeen(n.key);
      }
      expect(Onboarding.pendingNews(s), [MenuNews.missoes, MenuNews.convite]);
      await s.setLevel(Onboarding.passeAt);
      expect(Onboarding.pendingNews(s), contains(MenuNews.passeRanking));
    });

    test('a dica do dia não aponta o que ainda não está no menu', () async {
      SharedPreferences.setMockInitialValues({'level': 3});
      final s = await ProgressStore.load();
      final agora = DateTime.now();
      for (final t in [TemaDica.passe, TemaDica.ranking, TemaDica.missoes]) {
        expect(
          DicaDoDia.liberado(s, t, agora, lojaExiste: true),
          isFalse,
          reason: t.name,
        );
      }
      await s.setLevel(Onboarding.rankingAt);
      expect(
        DicaDoDia.liberado(s, TemaDica.ranking, agora, lojaExiste: true),
        isTrue,
      );
    });

    test('novidades que levam a algo escondido ficam de fora', () {
      final todas = Novidades.pendentes(-1);
      expect(todas.map((n) => n.destino), contains(DestinoNovidade.maisJogos));
      final semMaisJogos = Novidades.pendentes(
        -1,
        visivel: (d) => d != DestinoNovidade.maisJogos,
      );
      expect(
        semMaisJogos.map((n) => n.destino),
        isNot(contains(DestinoNovidade.maisJogos)),
      );
      expect(semMaisJogos, hasLength(Novidades.porVez));
    });
  });
}
