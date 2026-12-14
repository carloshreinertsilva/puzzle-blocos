import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/ads/ad_service.dart';
import 'package:puzzle_blocos/core/casa.dart';
import 'package:puzzle_blocos/core/eventos.dart';
import 'package:puzzle_blocos/main.dart';
import 'package:puzzle_blocos/screens/casa_screen.dart';
import 'package:puzzle_blocos/services/feedback.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What Capi says never covers an ornament, nor leaves the screen.
void main() {
  setUp(() => Eventos.ligados = true);
  tearDown(() => Eventos.ligados = false);

  for (final tela in const [
    Size(360, 640),
    Size(375, 667),
    Size(440, 956),
    Size(820, 1180),
  ]) {
    testWidgets('o balão fica fora dos enfeites em $tela', (tester) async {
      tester.view.physicalSize = tela;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final ano = CasaDoCapi.temporada(DateTime.now());
      SharedPreferences.setMockInitialValues({
        'level': 12,
        'stars': 60,
        'reduzirEfeitos': true,
        'seen_casa_entrou': true,
        'casa_enfeites_$ano': 11,
      });
      final store = await ProgressStore.load();
      await tester.pumpWidget(
        MaterialApp(
          home: CasaScreen(
            services: AppServices(
              store,
              GameFeedback(store),
              AdCoordinator(NoAdService(), store),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      final fala = tester.getRect(find.byKey(const ValueKey('casa_fala')));
      expect(fala.left, greaterThanOrEqualTo(0));
      expect(fala.right, lessThanOrEqualTo(tela.width));
      for (var i = 0; i < 11; i++) {
        final e = tester.getRect(find.byKey(ValueKey('casa_enfeite_$i')));
        expect(fala.overlaps(e), isFalse, reason: 'enfeite $i: $e, $fala');
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
