import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:puzzle_blocos/ads/ad_service.dart';
import 'package:puzzle_blocos/core/mercado.dart';
import 'package:puzzle_blocos/main.dart';
import 'package:puzzle_blocos/screens/loja_sheet.dart';
import 'package:puzzle_blocos/screens/passe_sheet.dart';
import 'package:puzzle_blocos/services/feedback.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:puzzle_blocos/shop/loja_play.dart';
import 'package:puzzle_blocos/shop/produtos.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the App Store answers in these tests: App Review's sandbox may not
/// answer at all, answer with only some products, or take its time.
enum _Resposta { nada, erro, parte, lenta }

class _AppStore extends InAppPurchasePlatform {
  _AppStore(this.resposta);

  _Resposta resposta;
  final fluxo = StreamController<List<PurchaseDetails>>.broadcast();
  var consultas = 0;
  var compras = 0;
  final finalizadas = <String>[];

  /// The products a partial answer brings.
  static final parte = {
    Produto.estrelas150.id,
    Produto.removerAnuncios.id,
    Produto.passeCapi.id,
  };

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => fluxo.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async {
    consultas++;
    switch (resposta) {
      case _Resposta.nada:
        return ProductDetailsResponse(
          productDetails: const [],
          notFoundIDs: ids.toList(),
        );
      case _Resposta.erro:
        throw Exception('StoreKit: cannot connect to iTunes Store');
      case _Resposta.lenta:
        await Future<void>.delayed(const Duration(seconds: 10));
      case _Resposta.parte:
        break;
    }
    final vem = resposta == _Resposta.parte ? ids.intersection(parte) : ids;
    return ProductDetailsResponse(
      productDetails: [
        for (final id in vem)
          ProductDetails(
            id: id,
            title: id,
            description: '',
            price: r'$0.99',
            rawPrice: 0.99,
            currencyCode: 'USD',
          ),
      ],
      notFoundIDs: ids.difference(vem).toList(),
    );
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    compras++;
    return true;
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    compras++;
    return true;
  }

  /// What this Apple ID bought before (sent back by a restore).
  List<PurchaseDetails> restauraveis = [];

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    if (restauraveis.isNotEmpty) fluxo.add(restauraveis);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    finalizadas.add(purchase.purchaseID ?? '');
  }
}

PurchaseDetails _transacao(
  Produto p,
  String id, {
  PurchaseStatus status = PurchaseStatus.purchased,
}) => PurchaseDetails(
  purchaseID: id,
  productID: p.id,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: 'recibo',
    source: 'app_store',
  ),
  transactionDate: '0',
  status: status,
)..pendingCompletePurchase = true;

final _iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

void main() {
  late ProgressStore store;
  late _AppStore appStore;
  late AppServices services;
  late int sincronizacoes;

  setUpAll(() {
    // Keeps the first InAppPurchase.instance from registering the real
    // plugin, which would need a phone.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    InAppPurchase.instance;
    debugDefaultTargetPlatformOverride = null;
  });

  Future<void> preparar(_Resposta resposta) async {
    SharedPreferences.setMockInitialValues({
      // Installed an hour ago: the starter pack is on.
      'firstOpenAt': DateTime.now()
          .subtract(const Duration(hours: 1))
          .millisecondsSinceEpoch,
      'cofrinho': 40,
    });
    store = await ProgressStore.load();
    appStore = _AppStore(resposta);
    sincronizacoes = 0;
    InAppPurchasePlatform.instance = appStore;
    services = AppServices(
      store,
      GameFeedback(store),
      AdCoordinator(NoAdService(), store),
      loja: LojaPlay(
        store,
        android: false,
        sincronizarAppStore: () async => sincronizacoes++,
      ),
    );
  }

  Future<void> abrir(
    WidgetTester tester,
    Future<void> Function(BuildContext, AppServices) tela,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => unawaited(tela(context, services)),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  /// Every purchase of the shop, each with its own button (the pass opens
  /// its own screen).
  void todasNaLoja(WidgetTester tester) {
    final lendario = Mercado.produtoDe(Mercado.lendarioDoDia(DateTime.now()));
    for (final p in [
      Produto.pacoteInicial,
      Produto.removerAnuncios,
      Produto.estrelas150,
      Produto.estrelas400,
      Produto.estrelas1000,
      Produto.kitFerramentas,
      lendario,
    ]) {
      expect(
        find.bySemanticsLabel(RegExp('^Comprar ${RegExp.escape(p.nome)} por')),
        findsOneWidget,
        reason: p.nome,
      );
    }
    expect(find.bySemanticsLabel('Abrir o Passe do Capi'), findsOneWidget);
    // The piggy bank is always there, with its price and what is missing.
    expect(
      find.bySemanticsLabel(
        RegExp(r'^Cofrinho do Capi, .+: faltam 110 estrelas para quebrar$'),
      ),
      findsOneWidget,
    );
    expect(
      find.text('Faltam 110 estrelas para poder quebrar (mínimo 150).'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Restaurar compras'), findsOneWidget);
  }

  /// Nothing tells the reviewer the purchases are not sold here.
  void nadaDeForaDeVenda(WidgetTester tester) {
    for (final t in tester.widgetList<Text>(find.byType(Text))) {
      final texto = (t.data ?? t.textSpan?.toPlainText() ?? '').toLowerCase();
      for (final proibido in [
        'android',
        'google',
        'iphone',
        'à venda',
        'sem resposta',
      ]) {
        expect(texto, isNot(contains(proibido)), reason: texto);
      }
    }
  }

  for (final resposta in [_Resposta.nada, _Resposta.erro]) {
    testWidgets(
      'App Store with no answer (${resposta.name}): every purchase listed, '
      'a clear message, and trying again asks the store again',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await preparar(resposta);
        await abrir(tester, showLoja);

        expect(tester.takeException(), isNull);
        expect(find.text('Loja do Capi'), findsWidgets);
        expect(
          find.bySemanticsLabel(
            'A App Store não respondeu agora. Confira a internet e tente '
            'de novo.',
          ),
          findsOneWidget,
        );
        todasNaLoja(tester);
        nadaDeForaDeVenda(tester);
        final antes = appStore.consultas;

        await tester.tap(find.text('Tentar de novo'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(appStore.consultas, antes + 1);

        // Buying asks again too, and says so when it still can't.
        final comprar = find.bySemanticsLabel(
          RegExp(r'^Comprar 150 estrelas por'),
        );
        await tester.ensureVisible(comprar);
        await tester.tap(comprar);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(appStore.consultas, antes + 2);
        expect(
          find.text('A loja não está disponível agora. Tente mais tarde.'),
          findsOneWidget,
        );

        // The store comes back: the same button buys.
        appStore.resposta = _Resposta.parte;
        await tester.tap(comprar);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(appStore.compras, 1);
        appStore.fluxo.add([_transacao(Produto.estrelas150, 't1')]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(store.stars, 150);
        expect(appStore.finalizadas, ['t1']);
        await tester.pump(const Duration(seconds: 1));
        semantics.dispose();
      },
      variant: _iPhone,
    );
  }

  testWidgets(
    'App Store answering with only some products: those show its price, '
    'the others are listed and asked for again when bought',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await preparar(_Resposta.parte);
      await abrir(tester, showLoja);

      expect(tester.takeException(), isNull);
      todasNaLoja(tester);
      nadaDeForaDeVenda(tester);
      expect(
        find.bySemanticsLabel(r'Comprar 150 estrelas por $0.99'),
        findsOneWidget,
      );
      final antes = appStore.consultas;
      final kit = find.bySemanticsLabel(
        RegExp(r'^Comprar Kit de ferramentas por'),
      );
      await tester.ensureVisible(kit);
      await tester.tap(kit);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(appStore.consultas, antes + 1);
      expect(
        find.text('A loja não está disponível agora. Tente mais tarde.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 1));
      semantics.dispose();
    },
    variant: _iPhone,
  );

  testWidgets(
    'App Store taking 10 s: "connecting" meanwhile, then its prices, and the '
    'purchase goes through',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await preparar(_Resposta.lenta);
      await abrir(tester, showLoja);

      expect(find.bySemanticsLabel('Conectando à loja...'), findsOneWidget);
      todasNaLoja(tester);
      nadaDeForaDeVenda(tester);

      await tester.pump(const Duration(seconds: 10));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('Conectando à loja...'), findsNothing);
      expect(find.text('Tentar de novo'), findsNothing);
      final remover = find.bySemanticsLabel(
        r'Comprar Remover anúncios por $0.99',
      );
      expect(remover, findsOneWidget);
      await tester.ensureVisible(remover);
      await tester.tap(remover);
      await tester.pump();
      appStore.fluxo.add([_transacao(Produto.removerAnuncios, 't2')]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(store.adsRemoved, isTrue);
      expect(appStore.finalizadas, ['t2']);
      await tester.pump(const Duration(seconds: 1));
      semantics.dispose();
    },
    variant: _iPhone,
  );

  testWidgets(
    'the pass sells its premium track even while the App Store is silent',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await preparar(_Resposta.nada);
      await abrir(tester, showPasse);

      expect(tester.takeException(), isNull);
      final comprar = find.bySemanticsLabel(
        RegExp(r'^Liberar a trilha premium do Passe por'),
      );
      expect(comprar, findsOneWidget);
      expect(
        find.text(
          'A loja não respondeu agora. Toque no botão para tentar de novo.',
        ),
        findsOneWidget,
      );
      nadaDeForaDeVenda(tester);
      final antes = appStore.consultas;
      await tester.ensureVisible(comprar);
      await tester.tap(comprar);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(appStore.consultas, antes + 1);

      appStore.resposta = _Resposta.parte;
      await tester.tap(comprar);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(appStore.compras, 1);
      // The App Store never answers this purchase: it ends as an error, and
      // the button stops spinning.
      await tester.pump(LojaPlay.esperaAppStore);
      await tester.pump();
      expect(
        find.text('Não deu para comprar agora. Tente de novo mais tarde.'),
        findsOneWidget,
      );
      semantics.dispose();
    },
    variant: _iPhone,
  );

  group('on iPhone every transaction is finished', () {
    for (final (nome, status) in [
      ('cancelled', PurchaseStatus.canceled),
      ('failed', PurchaseStatus.error),
      ('restored', PurchaseStatus.restored),
      ('bought', PurchaseStatus.purchased),
    ]) {
      test(nome, () async {
        await preparar(_Resposta.parte);
        final loja = services.loja;
        await loja.iniciar();
        appStore.fluxo.add([
          _transacao(Produto.removerAnuncios, 'r1', status: status),
          // One this version doesn't sell: finished all the same.
          PurchaseDetails(
            purchaseID: 'velho',
            productID: 'produto_antigo',
            verificationData: PurchaseVerificationData(
              localVerificationData: '',
              serverVerificationData: '',
              source: 'app_store',
            ),
            transactionDate: '0',
            status: status,
          )..pendingCompletePurchase = true,
        ]);
        await pumpEventQueue();
        expect(appStore.finalizadas, ['r1', 'velho']);
        final entregue =
            status == PurchaseStatus.purchased ||
            status == PurchaseStatus.restored;
        expect(store.adsRemoved, entregue);
      });
    }

    test(
      'a pending one waits (StoreKit sends it again when approved)',
      () async {
        await preparar(_Resposta.parte);
        await services.loja.iniciar();
        appStore.fluxo.add([
          _transacao(
            Produto.removerAnuncios,
            'p1',
            status: PurchaseStatus.pending,
          ),
        ]);
        await pumpEventQueue();
        expect(appStore.finalizadas, isEmpty);
        expect(store.adsRemoved, isFalse);
      },
    );
  });

  test('restoring asks the store, and says when it could not', () async {
    await preparar(_Resposta.parte);
    expect(await services.loja.restaurar(), 0);
    expect(appStore.consultas, 1);
    // On iPhone the App Store itself is asked (it may ask to sign in).
    expect(sincronizacoes, 1);
  });

  test(
    'restoring brings back what this Apple ID bought, and says how many',
    () async {
      await preparar(_Resposta.parte);
      appStore.restauraveis = [
        _transacao(
          Produto.removerAnuncios,
          'r1',
          status: PurchaseStatus.restored,
        ),
        // A consumable is not a one-time purchase: it does not count.
        _transacao(Produto.estrelas150, 'r2', status: PurchaseStatus.restored),
      ];
      expect(await services.loja.restaurar(), 1);
      expect(store.adsRemoved, isTrue);
      expect(appStore.finalizadas, contains('r1'));
    },
  );

  test(
    'restoring says it could not when the App Store sign-in fails',
    () async {
      await preparar(_Resposta.parte);
      services = AppServices(
        store,
        GameFeedback(store),
        AdCoordinator(NoAdService(), store),
        loja: LojaPlay(
          store,
          android: false,
          sincronizarAppStore: () async => throw Exception('cancelled'),
        ),
      );
      expect(await services.loja.restaurar(), isNull);
    },
  );
}
