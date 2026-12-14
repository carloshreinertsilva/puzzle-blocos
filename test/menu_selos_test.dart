import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/ads/ad_service.dart';
import 'package:puzzle_blocos/core/menu_estado.dart';
import 'package:puzzle_blocos/game/onboarding.dart';
import 'package:puzzle_blocos/main.dart';
import 'package:puzzle_blocos/services/feedback.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:puzzle_blocos/ui/menu_botoes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A player who knows the menu, at [level], with [extra] on top.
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

Future<void> _passa(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Every mark on the buttons ('' for a dot).
List<String> _marcas(WidgetTester tester) => [
  for (final m in tester.widgetList<MarcaBotao>(find.byType(MarcaBotao)))
    m.texto,
];

void main() {
  group('um selo por vez', () {
    test('HOJE, depois NOVO, depois as bolinhas, a da vila primeiro', () {
      expect(MenuEstado.marcaDoMenu(const {}), isNull);
      expect(
        MenuEstado.marcaDoMenu(MarcaMenu.values.toSet()),
        MarcaMenu.diario,
      );
      expect(
        MenuEstado.marcaDoMenu({MarcaMenu.vila, MarcaMenu.modos}),
        MarcaMenu.modos,
      );
      expect(
        MenuEstado.marcaDoMenu({MarcaMenu.guardaRoupa, MarcaMenu.vila}),
        MarcaMenu.vila,
      );
      expect(
        MenuEstado.marcaDoMenu({MarcaMenu.ranking, MarcaMenu.passe}),
        MarcaMenu.passe,
      );
      // The words come before every dot.
      final ordem = MarcaMenu.values;
      final ultimaPalavra = ordem.lastIndexWhere((m) => m.texto);
      final primeiraBolinha = ordem.indexWhere((m) => !m.texto);
      expect(ultimaPalavra, lessThan(primeiraBolinha));
    });

    testWidgets('fase 15: só o HOJE, sem NOVO nem a bolinha da vila', (
      tester,
    ) async {
      final services = await _servicos(15, {
        'stars': 500,
        'seen_menu_cresce': true,
        for (final k in [
          'endless',
          'obras',
          'daily',
          'blitz',
          'duel',
          'tower',
          'missoes',
          'passe_ranking',
          'convite',
        ])
          'seen_news_$k': true,
      });
      await tester.pumpWidget(App(services: services));
      await _passa(tester);
      expect(find.text('HOJE'), findsOneWidget);
      expect(find.text('NOVO'), findsNothing);
      // Besides the count on the missions, which is always there.
      expect(_marcas(tester), ['1', 'HOJE']);
    });

    testWidgets('desafio feito hoje: a vez do NOVO de Modos', (tester) async {
      final services = await _servicos(15, {
        'stars': 500,
        'seen_menu_cresce': true,
        for (final k in [
          'endless',
          'obras',
          'daily',
          'blitz',
          'duel',
          'tower',
          'missoes',
          'passe_ranking',
          'convite',
        ])
          'seen_news_$k': true,
      });
      await services.store.completeDaily(DateTime.now());
      await tester.pumpWidget(App(services: services));
      await _passa(tester);
      expect(find.text('HOJE'), findsNothing);
      expect(_marcas(tester), contains('NOVO'));
      expect(_marcas(tester), isNot(contains('')));
    });
  });

  group('a Loja só chama depois das primeiras fases', () {
    test('sem balão, brilho nem "!" antes da fase 5', () {
      const hoje = 20261129;
      for (var fase = 1; fase < Onboarding.lojaChamaAt; fase++) {
        expect(MenuEstado.lojaDestaca(fase), isFalse, reason: 'fase $fase');
        expect(
          MenuEstado.lojaChama(
            MotivoLoja.oferta,
            lojaVistaDia: 0,
            hoje: hoje,
            fase: fase,
          ),
          isFalse,
        );
      }
      expect(Onboarding.lojaChamaAt, Onboarding.endlessAt);
      expect(MenuEstado.lojaDestaca(Onboarding.lojaChamaAt), isTrue);
      expect(
        MenuEstado.lojaChama(
          MotivoLoja.oferta,
          lojaVistaDia: 0,
          hoje: hoje,
          fase: Onboarding.lojaChamaAt,
        ),
        isTrue,
      );
    });
  });
}
