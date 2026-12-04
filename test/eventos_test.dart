import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/ads/ad_service.dart';
import 'package:puzzle_blocos/core/eventos.dart';
import 'package:puzzle_blocos/core/lembretes.dart';
import 'package:puzzle_blocos/core/natal.dart';
import 'package:puzzle_blocos/core/presentes.dart';
import 'package:puzzle_blocos/game/game_controller.dart';
import 'package:puzzle_blocos/main.dart';
import 'package:puzzle_blocos/screens/presente_dialog.dart';
import 'package:puzzle_blocos/services/feedback.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProgressStore> _store([Map<String, Object> salvo = const {}]) async {
  SharedPreferences.setMockInitialValues(salvo);
  return ProgressStore.load();
}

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
  setUpAll(_fontes);
  setUp(() => Eventos.ligados = true);
  tearDown(() => Eventos.ligados = false);

  group('Natal do Capi', () {
    test('vai de 14 a 25 de dezembro', () {
      expect(NatalDoCapi.ativo(DateTime(2026, 12, 13, 23, 59)), isFalse);
      expect(NatalDoCapi.ativo(DateTime(2026, 12, 14)), isTrue);
      expect(NatalDoCapi.ativo(DateTime(2026, 12, 25, 23)), isTrue);
      expect(NatalDoCapi.ativo(DateTime(2026, 12, 26)), isFalse);
      expect(NatalDoCapi.premios, hasLength(12));
      expect(
        NatalDoCapi.premios[NatalDoCapi.abrirParaRoupa - 1].item,
        NatalDoCapi.roupa,
      );
    });

    test('um por dia; faltar um dia não zera; o 5º dá a pelagem', () async {
      final s = await _store();
      for (final dia in [14, 15, 18, 22]) {
        final d = DateTime(2026, 12, dia, 10);
        expect(await NatalDoCapi.abrir(s, d), isNotNull);
        expect(await NatalDoCapi.abrir(s, d), isNull);
      }
      expect(s.unlockedHats, isNot(contains('neve')));
      final r = await NatalDoCapi.abrir(s, DateTime(2026, 12, 25));
      expect(r!.item, 'neve');
      expect(s.unlockedHats, contains('neve'));
      // Next year it starts again.
      expect(NatalDoCapi.abertos(s, DateTime(2027, 12, 14)), 0);
    });

    test('quem já tem a pelagem ganha estrelas no lugar', () async {
      final s = await _store({'natal_2026': 4});
      await s.unlockHat('neve');
      final antes = s.stars;
      await NatalDoCapi.abrir(s, DateTime(2026, 12, 20));
      expect(s.stars - antes, NatalDoCapi.noLugarDaRoupa.quantidade);
    });
  });

  group('presente de volta', () {
    Future<bool> volta(Map<String, Object> salvo, DateTime hoje) async {
      final s = await _store(salvo);
      await PresenteDeVolta.registrarVisita(s, hoje);
      return s.voltaPendente;
    }

    test('só depois de 3 dias fora, e nunca para quem chega', () async {
      final hoje = DateTime(2027, 1, 2);
      expect(await volta({}, hoje), isFalse);
      expect(await volta({'ultimaVisita': 20261231}, hoje), isFalse);
      expect(await volta({'ultimaVisita': 20261230}, hoje), isTrue);
      // Before this version: the last daily gift tells.
      expect(await volta({'giftLastDay': 20261220}, hoje), isTrue);
    });

    test('no máximo um a cada 14 dias, e só uma vez', () async {
      final s = await _store({'ultimaVisita': 20261201});
      final d = DateTime(2026, 12, 4);
      await PresenteDeVolta.registrarVisita(s, d);
      expect(await PresenteDeVolta.pegar(s, d), hasLength(2));
      expect(await PresenteDeVolta.pegar(s, d), isEmpty);
      await PresenteDeVolta.registrarVisita(s, DateTime(2026, 12, 10));
      expect(s.voltaPendente, isFalse);
      await PresenteDeVolta.registrarVisita(s, DateTime(2026, 12, 20));
      expect(s.voltaPendente, isTrue);
    });
  });

  test('fim de semana em dobro: sábado e domingo', () {
    expect(Eventos.fimDeSemanaEmDobro(DateTime(2026, 12, 4)), isFalse);
    expect(Eventos.fimDeSemanaEmDobro(DateTime(2026, 12, 5)), isTrue);
    expect(Eventos.fimDeSemanaEmDobro(DateTime(2026, 12, 6)), isTrue);
    expect(Eventos.fimDeSemanaEmDobro(DateTime(2026, 12, 7)), isFalse);
  });

  testWidgets('no sábado a fase vencida dá o dobro; o vídeo só dobra as '
      'normais', (tester) async {
    for (final (dia, vezes) in [(4, 1), (5, 2)]) {
      final store = await _store({'level': 4});
      final antes = store.stars;
      final c = GameController(
        store: store,
        feedback: GameFeedback(store),
        mode: GameMode.levels,
        today: DateTime(2026, 12, dia),
      );
      c.session.score = 9000;
      for (var slot = 0; slot < 3 && c.playing; slot++) {
        for (var i = 0; i < 64 && c.playing; i++) {
          if (c.session.canPlace(slot, i ~/ 8, i % 8)) {
            c.place(slot, i ~/ 8, i % 8);
            break;
          }
        }
      }
      await tester.pump(const Duration(seconds: 5));
      final normais = c.estrelasParaDobrar;
      expect(normais, greaterThan(0));
      expect(c.starsGained, normais * vezes);
      expect(store.stars - antes, normais * vezes);
      c.dispose();
    }
  });

  test('os lembretes contam do Natal e do presente de volta', () {
    final l = escolherLembretes(
      EstadoLembretes(
        agora: DateTime(2026, 12, 20),
        volta: (dias) => dias >= 3,
      ),
    );
    expect(l[0].tipo, 'natal');
    expect(l.map((x) => x.tipo), contains('volta'));
  });

  testWidgets('a janela mostra o Natal num celular pequeno, com o botão à '
      'vista', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = await _store({'voltaPendente': true, 'natal_2026': 2});
    final services = AppServices(
      store,
      GameFeedback(store),
      AdCoordinator(NoAdService(), store),
    );
    final chave = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: chave,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (c) => TextButton(
              onPressed: () =>
                  showPresente(c, services, agora: DateTime(2026, 12, 19)),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('Natal do Capi'), findsOneWidget);
    expect(find.textContaining('sentiu sua falta'), findsOneWidget);
    expect(find.textContaining('Fim de semana em dobro'), findsOneWidget);
    final pasta = Platform.environment['CAPTURA'];
    if (pasta != null) {
      await tester.runAsync(() async {
        final r =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 2);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        File(pasta).writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
    await tester.tap(find.text('Pegar presente'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Você ganhou'), findsOneWidget);
    expect(store.natalAbertos(2026), 3);
    expect(store.voltaPendente, isFalse);
  });
}
