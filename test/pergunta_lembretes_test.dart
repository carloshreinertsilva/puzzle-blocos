import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/core/lembretes.dart';
import 'package:puzzle_blocos/l10n/idioma.dart';
import 'package:puzzle_blocos/screens/lembretes_dialog.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => Lingua.atual.value = Idioma.pt);

  Future<ProgressStore> store(Map<String, Object> v) async {
    SharedPreferences.setMockInitialValues(v);
    return ProgressStore.load();
  }

  bool deve(ProgressStore s, {bool venceu = true, bool suportado = true}) =>
      PerguntaLembretes.deve(s, venceu: venceu, suportado: suportado);

  test('Capi asks after the first real win (level 2), once', () async {
    expect(deve(await store({'levelsWon': 1})), isFalse);
    final s = await store({'levelsWon': 2});
    expect(deve(s), isTrue);
    // Never after a loss, nor where there are no notifications (web).
    expect(deve(s, venceu: false), isFalse);
    expect(deve(s, suportado: false), isFalse);
    // Asked already (here or by the daily gift): never again.
    await s.setRemindersAsked();
    expect(deve(s), isFalse);
    // Already on: nothing to ask.
    expect(deve(await store({'levelsWon': 5, 'remindersOn': true})), isFalse);
  });

  testWidgets('the card: "Sim!" says yes, "Agora não" says no', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    for (final (botao, esperado) in [('Sim!', true), ('Agora não', false)]) {
      final r = mostrarPerguntaLembretes(ctx);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.textContaining('presente diário estiver pronto'), findsOne);
      await tester.tap(find.text(botao));
      await tester.pump(const Duration(milliseconds: 600));
      expect(await r, esperado);
    }
  });
}
