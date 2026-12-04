import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/ads/ad_service.dart';
import 'package:puzzle_blocos/core/board.dart';
import 'package:puzzle_blocos/core/game_session.dart';
import 'package:puzzle_blocos/core/level.dart';
import 'package:puzzle_blocos/core/shapes.dart';
import 'package:puzzle_blocos/game/game_controller.dart';
import 'package:puzzle_blocos/main.dart';
import 'package:puzzle_blocos/screens/game_screen.dart';
import 'package:puzzle_blocos/services/feedback.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A crowded board with no line about to clear: a single free cell for the
/// next piece (a dot), and then no room for the one left (a long bar).
void _travar(GameSession s) {
  for (var r = 0; r < Board.size; r++) {
    for (var c = 0; c < Board.size; c++) {
      // A diagonal of holes, so no row or column is full.
      s.board.set(r, c, r == c ? const Cell.empty() : const Cell.block(1));
    }
  }
  // A rock far from everything, so the rocks goal isn't met by accident.
  s.board.set(7, 0, const Cell.rock(1));
  // Another hole on the dot's row and column, so it clears nothing.
  s.board.set(0, 2, const Cell.empty());
  s.board.set(2, 0, const Cell.empty());
  Piece peca(bool Function(Shape) f) => Piece(allShapes.firstWhere(f));
  s.tray = [peca((f) => f.size == 1), peca((f) => f.size == 9), null];
  s.refreshStatus();
}

Future<ProgressStore> _store(Map<String, Object> salvo) async {
  SharedPreferences.setMockInitialValues(salvo);
  return ProgressStore.load();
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
  setUpAll(_fontes);

  test('as primeiras fases são curtas', () {
    final p = [
      for (final n in [1, 2, 4]) LevelGenerator.build(n).targetScore,
    ];
    expect(p[0], lessThan(800));
    expect(p[1], lessThan(1100));
    expect(p[0] < p[1] && p[1] < p[2], isTrue);
  });

  for (final fase in [1, 3]) {
    testWidgets('fase $fase: sem espaço, o Capi abre e a partida continua', (
      tester,
    ) async {
      final store = await _store({'level': fase, 'seen_rocks': true});
      final c = GameController(
        store: store,
        feedback: GameFeedback(store),
        mode: GameMode.levels,
      );
      for (var vez = 0; vez < 2; vez++) {
        _travar(c.session);
        c.place(0, 0, 0);
        expect(c.session.status, SessionStatus.lost);
        await tester.pump(const Duration(seconds: 2));
        expect(c.showOutcome, isFalse);
        expect(c.session.status, isNot(SessionStatus.lost));
        if (c.session.status == SessionStatus.won) break;
      }
      // Not the paid second chance: the "no Continuar" star is still there.
      expect(c.session.revived, isFalse);
      expect(store.failStreakFor(fase), 0);
      c.dispose();
    });
  }

  testWidgets('da fase 4 em diante dá para perder', (tester) async {
    final store = await _store({'level': 4});
    final c = GameController(
      store: store,
      feedback: GameFeedback(store),
      mode: GameMode.levels,
    );
    _travar(c.session);
    c.place(0, 0, 0);
    await tester.pump(const Duration(seconds: 2));
    expect(c.session.status, SessionStatus.lost);
    expect(c.showOutcome, isTrue);
    c.dispose();
  });

  test('o Infinito e o Desafio diário não têm socorro', () {
    for (final l in [
      LevelConfig.endless(),
      LevelGenerator.daily(DateTime(2026, 12, 4)),
    ]) {
      final s = GameSession(l);
      _travar(s);
      s.place(0, 0, 0);
      expect(s.podeSocorrer, isFalse);
    }
  });

  for (final (nome, salvo, abre) in [
    ('nunca pegou presente', <String, Object>{}, true),
    ('já conhece o presente', <String, Object>{'giftLastDay': 20261101}, false),
  ]) {
    testWidgets('depois de vencer, o primeiro presente: $nome', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = await _store({'level': 1, 'seen_tutorial': true, ...salvo});
      final services = AppServices(
        store,
        GameFeedback(store),
        AdCoordinator(NoAdService(), store),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(services: services, mode: GameMode.levels),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final dynamic tela = tester.state(find.byType(GameScreen));
      final c = tela.controller as GameController;
      c.session.score = 5000;
      for (var slot = 0; slot < 3 && c.playing; slot++) {
        for (var i = 0; i < 64 && c.playing; i++) {
          if (c.session.canPlace(slot, i ~/ 8, i % 8)) {
            c.place(slot, i ~/ 8, i % 8);
            break;
          }
        }
      }
      expect(c.session.status, SessionStatus.won);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.tap(find.text('Próxima fase'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Pegar presente'), abre ? findsOneWidget : findsNothing);
      expect(c.level.number, abre ? 1 : 2);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
