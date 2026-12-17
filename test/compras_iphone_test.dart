import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:puzzle_blocos/core/passe.dart';
import 'package:puzzle_blocos/services/analytics.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:puzzle_blocos/shop/loja_play.dart';
import 'package:puzzle_blocos/shop/loja_service.dart';
import 'package:puzzle_blocos/shop/produtos.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The App Store as the StoreKit 2 plugin (0.4.17) shows it to the game:
/// buying throws while a purchase of the same product is not finished, and
/// the answer reaches the stream before the buy call returns.
class _StoreKit extends InAppPurchasePlatform {
  final fluxo = StreamController<List<PurchaseDetails>>.broadcast();

  /// Paid and not finished yet: transaction id → product id.
  final abertas = <String, String>{};
  final pagas = <String>[];

  /// What finishing takes (Transaction.finish goes through the history).
  Duration demoraFinalizar = Duration.zero;

  /// Thrown instead of opening the payment sheet.
  Object? erro;
  bool produtosTravados = false;
  var _n = 0;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => fluxo.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async {
    if (produtosTravados) await Completer<void>().future;
    return ProductDetailsResponse(
      productDetails: [
        for (final id in ids)
          ProductDetails(
            id: id,
            title: id,
            description: '',
            price: r'$0.99',
            rawPrice: 0.99,
            currencyCode: 'USD',
          ),
      ],
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    final id = purchaseParam.productDetails.id;
    if (erro case final e?) throw e;
    if (abertas.containsValue(id)) {
      throw PlatformException(code: 'storekit_duplicate_product_object');
    }
    final t = '${++_n}';
    abertas[t] = id;
    pagas.add(id);
    fluxo.add([transacao(id, t)]);
    return true;
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) => buyNonConsumable(purchaseParam: purchaseParam);

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    await Future<void>.delayed(demoraFinalizar);
    abertas.remove(purchase.purchaseID);
  }

  static PurchaseDetails transacao(String produto, String id) =>
      PurchaseDetails(
        purchaseID: id,
        productID: produto,
        verificationData: PurchaseVerificationData(
          localVerificationData: '',
          serverVerificationData: 'jws-$id',
          source: 'app_store',
        ),
        transactionDate: '0',
        status: PurchaseStatus.purchased,
      )..pendingCompletePurchase = true;
}

class _Eventos implements AnalyticsBackend {
  final erros = <Map<String, Object>>[];

  @override
  void log(String name, Map<String, Object> params) {
    if (name == 'compra_erro') erros.add(params);
  }

  @override
  Future<void> setEnabled(bool on) async {}
}

void main() {
  late ProgressStore store;
  late _StoreKit apple;
  late _Eventos eventos;

  setUpAll(() {
    // Keeps the first InAppPurchase.instance from registering the real
    // plugin, which would need a phone.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    InAppPurchase.instance;
    debugDefaultTargetPlatformOverride = null;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({'cofrinho': 150});
    store = await ProgressStore.load();
    apple = _StoreKit();
    InAppPurchasePlatform.instance = apple;
    eventos = _Eventos();
    Analytics.use(eventos);
  });

  tearDown(() => Analytics.use(null));

  Future<LojaPlay> abrir() async {
    final loja = LojaPlay(
      store,
      android: false,
      comprasAbertas: () async => [
        for (final MapEntry(key: t, value: id) in apple.abertas.entries)
          _StoreKit.transacao(id, t),
      ],
    );
    addTearDown(loja.dispose);
    await loja.iniciar();
    return loja;
  }

  for (final p in Produto.values) {
    test('${p.id}: paid, delivered and finished', () async {
      final loja = await abrir();
      expect(loja.preco(p), r'$0.99');
      final antes = (store.stars, store.toolCount(CapiTool.hammer));

      expect(await loja.comprar(p), ResultadoCompra.ok);

      expect(apple.pagas, [p.id]);
      expect(apple.abertas, isEmpty, reason: 'finished with the App Store');
      if (p.item case final item?) {
        expect(store.unlockedHats, contains(item));
      } else if (p == Produto.passeCapi) {
        expect(
          store.passPremium(PasseDoCapi.temporada(DateTime.now())),
          isTrue,
        );
      } else if (p == Produto.removerAnuncios) {
        expect(store.adsRemoved, isTrue);
      } else {
        expect((store.stars, store.toolCount(CapiTool.hammer)), isNot(antes));
      }
      expect(store.owns(p.id), !p.consumivel);
    });
  }

  for (final p in Produto.values.where((p) => p.consumivel)) {
    test('${p.id}: bought again right after, with the App Store slow to '
        'finish the first one', () async {
      apple.demoraFinalizar = const Duration(milliseconds: 50);
      final loja = await abrir();
      expect(await loja.comprar(p), ResultadoCompra.ok);
      expect(await loja.comprar(p), ResultadoCompra.ok);
      expect(apple.pagas, [p.id, p.id]);
      expect(apple.abertas, isEmpty);
    });
  }

  test('a purchase paid before and never delivered is delivered on the next '
      'try, without charging again', () async {
    final loja = await abrir();
    apple.abertas['velha'] = Produto.estrelas400.id;

    expect(await loja.comprar(Produto.estrelas400), ResultadoCompra.ok);

    expect(store.stars, 400);
    expect(apple.pagas, isEmpty);
    expect(apple.abertas, isEmpty);
  });

  test('a purchase delivered before and only not finished does not block '
      'buying again', () async {
    await Entrega.aplicar(store, Produto.estrelas150, compraId: 'velha');
    final loja = await abrir();
    apple.abertas['velha'] = Produto.estrelas150.id;

    expect(await loja.comprar(Produto.estrelas150), ResultadoCompra.ok);

    expect(store.stars, 300);
    expect(apple.pagas, [Produto.estrelas150.id]);
    expect(apple.abertas, isEmpty);
  });

  test(
    'cancelling, even when it comes as an exception, is not an error',
    () async {
      final loja = await abrir();
      apple.erro = PlatformException(code: 'userCancelled');
      expect(
        await loja.comprar(Produto.pacoteInicial),
        ResultadoCompra.cancelada,
      );
      expect(eventos.erros, isEmpty);
    },
  );

  test(
    'a failure says why in the statistics, and the next try works',
    () async {
      final loja = await abrir();
      apple.erro = PlatformException(code: 'storekit2_failed_to_fetch_product');
      expect(await loja.comprar(Produto.pacoteInicial), ResultadoCompra.erro);
      expect(eventos.erros, [
        {
          'produto': 'pacote_inicial',
          'motivo': 'storekit2_failed_to_fetch_product',
        },
      ]);

      apple.erro = null;
      expect(await loja.comprar(Produto.pacoteInicial), ResultadoCompra.ok);
      expect(store.stars, PacoteInicial.estrelas);
    },
  );

  testWidgets('a store that never answers does not leave the button stuck', (
    tester,
  ) async {
    apple.produtosTravados = true;
    final loja = LojaPlay(store, android: false);
    ResultadoCompra? r;
    unawaited(loja.comprar(Produto.estrelas150).then((v) => r = v));
    await tester.pump(LojaPlay.esperaProdutos + const Duration(seconds: 1));
    await tester.pump();
    expect(r, ResultadoCompra.indisponivel);
    expect(loja.carregando, isFalse);
  });
}
