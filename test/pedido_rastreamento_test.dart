import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/l10n/idioma.dart';
import 'package:puzzle_blocos/services/rastreamento.dart';
import 'package:puzzle_blocos/ui/pedido_rastreamento.dart';
import 'package:puzzle_blocos/ui/widgets.dart';

void main() {
  late List<String> chamadas;
  late bool falta;

  setUp(() {
    chamadas = [];
    falta = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(Rastreamento.canal, (call) async {
          chamadas.add(call.method);
          return call.method == 'precisaPedir' ? falta : null;
        });
  });

  tearDown(() => Lingua.atual.value = Idioma.pt);

  Future<void> abrir(WidgetTester tester) async {
    late BuildContext contexto;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            contexto = c;
            return const SizedBox();
          },
        ),
      ),
    );
    unawaited(pedirRastreamento(() => contexto));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('no iPhone: a tela do Capi, um botão só, e a pergunta da Apple', (
    tester,
  ) async {
    await abrir(tester);
    expect(find.byType(PedidoRastreamento), findsOneWidget);
    expect(find.byType(ChunkyButton), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    expect(find.textContaining('Permitir'), findsNothing);
    expect(chamadas, ['precisaPedir']);
    // Outside taps don't close it.
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PedidoRastreamento), findsOneWidget);

    await tester.ensureVisible(find.text('Continuar'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Continuar'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PedidoRastreamento), findsNothing);
    expect(chamadas, ['precisaPedir', 'pedir']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('já respondida: nada aparece', (tester) async {
    falta = false;
    await abrir(tester);
    expect(find.byType(PedidoRastreamento), findsNothing);
    expect(chamadas, ['precisaPedir']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('no Android: nada aparece', (tester) async {
    await abrir(tester);
    expect(find.byType(PedidoRastreamento), findsNothing);
    expect(chamadas, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('cabe numa tela pequena nos três idiomas', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final idioma in Idioma.values) {
      Lingua.atual.value = idioma;
      await tester.pumpWidget(
        MaterialApp(key: ValueKey(idioma), home: const PedidoRastreamento()),
      );
      expect(tester.takeException(), isNull);
    }
  });

  test('a frase da pergunta da Apple existe nos três idiomas', () {
    final projeto = File('ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();
    for (final idioma in ['pt', 'en', 'es']) {
      final texto = File('ios/Runner/$idioma.lproj/InfoPlist.strings')
          .readAsStringSync();
      expect(texto, contains('"NSUserTrackingUsageDescription" = "'));
      expect(projeto, contains('path = $idioma.lproj/InfoPlist.strings'));
    }
  });
}
