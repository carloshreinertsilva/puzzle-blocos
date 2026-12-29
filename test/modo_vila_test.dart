import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/core/blueprint.dart';
import 'package:puzzle_blocos/core/modo_vila.dart';
import 'package:puzzle_blocos/core/village.dart';
import 'package:puzzle_blocos/game/obra_controller.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() {
    ModoVila.forcar = null;
    debugDefaultTargetPlatformOverride = null;
  });

  final flores = Village.byId('flores');

  test('liga sozinho só no iPhone', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(ModoVila.ativo, isTrue);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(ModoVila.ativo, isFalse);
  });

  test('jogador novo: as 3 primeiras obras da vila são grátis e a primeira '
      'é guiada', () async {
    ModoVila.forcar = true;
    SharedPreferences.setMockInitialValues({});
    final s = await ProgressStore.load();
    expect(ModoVila.comecoPendente(s), isTrue);
    expect(ModoVila.obraGuiada(s), isTrue);
    expect(ModoVila.custo(flores, s), 0);

    await s.addVillageItem('flores');
    expect(ModoVila.obraGuiada(s), isFalse);
    await s.addVillageItem('cerca');
    expect(ModoVila.custo(Village.byId('banco'), s), 0);
    await s.addVillageItem('banco');
    final arvore = Village.byId('arvore');
    expect(ModoVila.custo(arvore, s), arvore.cost);

    // "Jogar": o começo acabou, e vem o tutorial.
    await s.markSeen(ModoVila.comecoVisto);
    expect(ModoVila.comecoPendente(s), isFalse);
  });

  test('quem já joga não recebe obra grátis nem guiada', () async {
    ModoVila.forcar = true;
    SharedPreferences.setMockInitialValues({'seen_tutorial': true, 'level': 4});
    final s = await ProgressStore.load();
    expect(ModoVila.comecoPendente(s), isFalse);
    expect(ModoVila.obraGuiada(s), isFalse);
    expect(ModoVila.custo(flores, s), flores.cost);
  });

  test('desligado (Android): nada muda', () async {
    ModoVila.forcar = false;
    SharedPreferences.setMockInitialValues({});
    final s = await ProgressStore.load();
    expect(ModoVila.comecoPendente(s), isFalse);
    expect(ModoVila.custo(flores, s), flores.cost);
  });

  test('a obra guiada mostra cada peça sem contar dica', () {
    final bp = Blueprints.forItem('flores', 'Canteiro de flores', 0);
    final obra = ObraController(bp)..guide();
    for (var i = 0; i < bp.pieces.length; i++) {
      final (piece, r, c) = obra.hint!;
      expect(obra.place(piece, r, c), isTrue);
      obra.guide();
    }
    expect(obra.solved, isTrue);
    expect(obra.hints, 0);
    expect(obra.stars, 3);
  });
}
