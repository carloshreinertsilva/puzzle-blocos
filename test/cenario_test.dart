import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/core/cenario.dart';
import 'package:puzzle_blocos/core/eventos.dart';
import 'package:puzzle_blocos/ui/cenario_fundo.dart';
import 'package:puzzle_blocos/ui/menu_botoes.dart';

void main() {
  final ligados = Eventos.ligados;
  setUp(() => Eventos.ligados = true);
  tearDown(() {
    Eventos.ligados = ligados;
    Cenarios.fixo = null;
  });

  test('o visual de Natal vai de 1 de dezembro a 6 de janeiro', () {
    for (final (dia, esperado) in [
      (DateTime(2026, 11, 30, 23, 59), Cenario.normal),
      (DateTime(2026, 12, 1), Cenario.natal),
      (DateTime(2026, 12, 31, 23, 59), Cenario.natal),
      (DateTime(2027, 1, 6, 23, 59), Cenario.natal),
      (DateTime(2027, 1, 7), Cenario.normal),
      (DateTime(2027, 6, 15), Cenario.normal),
    ]) {
      expect(Cenarios.em(dia), esperado, reason: '$dia');
    }
  });

  test('sem eventos, o visual é o de sempre', () {
    Eventos.ligados = false;
    expect(Cenarios.em(DateTime(2026, 12, 25)), Cenario.normal);
  });

  testWidgets('"Reduzir efeitos" para a neve', (tester) async {
    Cenarios.fixo = Cenario.natal;
    for (final parado in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: FundoCenario(
            parado: parado,
            blocos: true,
            child: const SizedBox(),
          ),
        ),
      );
      expect(find.byType(Neve), parado ? findsNothing : findsOneWidget);
    }
  });

  testWidgets('os botões do menu cabem e respondem nos dois visuais', (
    tester,
  ) async {
    for (final cenario in Cenario.values) {
      Cenarios.fixo = cenario;
      final toques = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SizedBox(
                  width: 170,
                  child: BotaoJogar(
                    fase: 1234,
                    onTap: () => toques.add('jogar'),
                  ),
                ),
                BotaoIcone(
                  icon: Icons.star,
                  nome: 'Um nome bem comprido',
                  rotulo: 'icone',
                  marca: 'HOJE',
                  onTap: () => toques.add('icone'),
                ),
                BarraMenu(
                  baixa: true,
                  children: [
                    for (var i = 0; i < 5; i++)
                      Expanded(
                        child: ItemBarra(
                          icon: Icons.star,
                          nome: 'Clasificación',
                          rotulo: 'item $i',
                          marcado: true,
                          onTap: () => toques.add('item $i'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      for (final r in ['Jogar · Fase 1234', 'icone', 'item 4']) {
        await tester.tap(find.bySemanticsLabel(r));
      }
      expect(toques, ['jogar', 'icone', 'item 4']);
      await tester.pump(const Duration(seconds: 1));
    }
  });
}
