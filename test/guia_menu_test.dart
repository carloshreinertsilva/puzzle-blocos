import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/ads/ad_service.dart';
import 'package:puzzle_blocos/core/game_session.dart';
import 'package:puzzle_blocos/core/presente_inicial.dart';
import 'package:puzzle_blocos/core/wardrobe.dart';
import 'package:puzzle_blocos/game/game_controller.dart';
import 'package:puzzle_blocos/game/onboarding.dart';
import 'package:puzzle_blocos/main.dart';
import 'package:puzzle_blocos/screens/game_screen.dart';
import 'package:puzzle_blocos/screens/home_screen.dart';
import 'package:puzzle_blocos/services/analytics.dart';
import 'package:puzzle_blocos/services/feedback.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:puzzle_blocos/ui/destaque.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Recorder implements AnalyticsBackend {
  final events = <(String, Map<String, Object>)>[];

  @override
  void log(String name, Map<String, Object> params) =>
      events.add((name, params));

  @override
  Future<void> setEnabled(bool on) async {}
}

Future<AppServices> _servicos(Map<String, Object> salvo) async {
  SharedPreferences.setMockInitialValues(salvo);
  final store = await ProgressStore.load();
  return AppServices(
    store,
    GameFeedback(store),
    AdCoordinator(NoAdService(), store),
  );
}

/// A few frames: the menu has endless animations (no pumpAndSettle).
Future<void> _passa(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _presente =
    'Um presente pra você: Óculos de Sol! No Guarda-Roupa você me veste do '
    'seu jeito.';

void _vencer(GameController c) {
  c.session.score = 5000;
  for (var slot = 0; slot < 3 && c.playing; slot++) {
    for (var i = 0; i < 64 && c.playing; i++) {
      if (c.session.canPlace(slot, i ~/ 8, i % 8)) {
        c.place(slot, i ~/ 8, i % 8);
        break;
      }
    }
  }
}

void main() {
  late _Recorder analytics;
  setUp(() => Analytics.use(analytics = _Recorder()));
  tearDown(() => Analytics.use(null));

  List<String> eventos(String nome) => [
    for (final (n, p) in analytics.events)
      if (n == nome) '$p',
  ];

  testWidgets('tutorial, fase 1, vitória e só então o menu com o presente', (
    tester,
  ) async {
    final services = await _servicos({});
    final store = services.store;
    await tester.pumpWidget(App(services: services));
    await _passa(tester);

    await tester.tap(find.bySemanticsLabel('Pular tutorial'));
    await _passa(tester);
    await tester.tap(find.text('Bora!'));
    await _passa(tester);

    // Straight into level 1, with no menu under it.
    final dynamic tela = tester.state(find.byType(GameScreen));
    final c = tela.controller as GameController;
    expect(c.mode, GameMode.levels);
    expect(c.level.number, 1);
    expect(find.byType(HomeScreen), findsNothing);
    expect(eventos('tutorial_complete'), isEmpty);

    _vencer(c);
    expect(c.session.status, SessionStatus.won);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Próxima fase'), findsNothing);
    await tester.tap(find.text('Pegar presente'));
    await _passa(tester);

    // No daily gift on top of Capi's: it comes with the next win.
    expect(find.text('Pegar presente'), findsNothing);
    expect(find.byType(GameScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(_presente), findsOneWidget);
    expect(eventos('tutorial_complete'), hasLength(1));
    expect(store.level, 2);
    expect(Onboarding.primeiraFase(store), isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('da pausa da fase 1 dá para ir ao menu', (tester) async {
    final services = await _servicos({'seen_tutorial': true});
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    final dynamic tela = tester.state(find.byType(GameScreen));
    (tela.controller as GameController).setPaused(true);
    await _passa(tester);
    await tester.tap(find.text('Menu'));
    await _passa(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(_presente), findsOneWidget);
    // The next time the game opens on the menu.
    expect(Onboarding.primeiraFase(services.store), isFalse);
  });

  testWidgets('guia: um passo, presente uma vez, e nunca mais', (tester) async {
    final services = await _servicos({'seen_tutorial': true, 'level': 2});
    final store = services.store;
    await tester.pumpWidget(App(services: services));
    await _passa(tester);

    expect(find.text(_presente), findsOneWidget);
    expect(store.hasSeen(Onboarding.guiaVisto), isTrue);
    expect(store.unlockedHats, contains(PresenteInicial.itemId));
    expect(store.equippedIn(Slot.rosto), PresenteInicial.itemId);
    expect(eventos('presente_inicial'), ['{item: oculos_sol}']);

    // A tap anywhere ends it.
    await tester.tapAt(const Offset(20, 300));
    await _passa(tester);
    expect(find.byType(Destaque), findsNothing);
    expect(eventos('guia_menu_passo'), ['{passo: 1}']);
    expect(eventos('guia_menu_fim'), hasLength(1));

    // The next time the menu opens there is no guide and no second gift.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    expect(find.byType(Destaque), findsNothing);
    expect(await PresenteInicial.dar(store), isNull);
    expect(eventos('presente_inicial'), hasLength(1));
  });

  testWidgets('quem já conhecia o menu não vê o guia', (tester) async {
    final services = await _servicos({
      'seen_tutorial': true,
      'seen_menu': true,
      'seen_news_welcome': true,
      'level': 2,
    });
    await tester.pumpWidget(App(services: services));
    await _passa(tester);
    expect(find.byType(Destaque), findsNothing);
    expect(eventos('guia_menu_passo'), isEmpty);
    expect(services.store.unlockedHats, isNot(contains('oculos_sol')));
  });

  test('o presente é um item comum de estrelas, nunca pago nem do Passe', () {
    final c = PresenteInicial.item;
    expect(c.fonte, isA<Estrelas>());
    expect(c.raridade, Raridade.comum);
  });

  test('o presente não troca o que o Capi já usa no rosto', () async {
    SharedPreferences.setMockInitialValues({
      'unlockedHats': ['bigode'],
    });
    final store = await ProgressStore.load();
    await Wardrobe.equip(store, Wardrobe.byId('bigode')!);
    expect(await PresenteInicial.dar(store), isNotNull);
    await PresenteInicial.vestir(store);
    expect(store.equippedIn(Slot.rosto), 'bigode');
    expect(await PresenteInicial.dar(store), isNull);
  });
}
