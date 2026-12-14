import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/core/casa.dart';
import 'package:puzzle_blocos/core/eventos.dart';
import 'package:puzzle_blocos/core/hats.dart';
import 'package:puzzle_blocos/core/wardrobe.dart';
import 'package:puzzle_blocos/l10n/en.dart';
import 'package:puzzle_blocos/l10n/es.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Casa do Capi's tree (core/casa.dart).
void main() {
  setUp(() => Eventos.ligados = true);
  tearDown(() => Eventos.ligados = false);

  Future<ProgressStore> store([Map<String, Object> v = const {}]) async {
    SharedPreferences.setMockInitialValues({'level': 12, ...v});
    return ProgressStore.load();
  }

  DateTime dia(int d, [int mes = 12]) =>
      DateTime(mes == 1 ? 2027 : 2026, mes, d, 15);

  Future<void> jogar(ProgressStore s, Iterable<int> dias) async {
    for (final d in dias) {
      await CasaDoCapi.registrarPartida(s, dia(d));
    }
  }

  test('os enfeites: 12, 360 estrelas, do mais barato ao mais caro', () {
    final precos = [for (final e in CasaDoCapi.enfeites) e.preco];
    expect(precos, hasLength(12));
    expect(precos.reduce((a, b) => a + b), 360);
    expect(precos, [...precos]..sort());
    for (final e in CasaDoCapi.enfeites) {
      expect(en, contains(e.nome));
      expect(es, contains(e.nome));
    }
  });

  test('pendurar gasta as estrelas, no máximo 2 por dia', () async {
    final s = await store();
    await s.addBoughtStars(40);
    expect(await CasaDoCapi.pendurar(s, dia(15)), isTrue);
    expect(s.stars, 30);
    expect(await CasaDoCapi.pendurar(s, dia(15)), isTrue);
    expect(s.stars, 18);
    expect(await CasaDoCapi.pendurar(s, dia(15)), isFalse);
    expect(CasaDoCapi.restamHoje(s, dia(15)), 0);
    expect(await CasaDoCapi.pendurar(s, dia(16)), isTrue);
    expect(s.stars, 3);
    // The next one costs more than the player has.
    expect(CasaDoCapi.podePendurar(s, dia(16)), isFalse);
    expect(await CasaDoCapi.pendurar(s, dia(16)), isFalse);
    expect(CasaDoCapi.pendurados(s, dia(16)), 3);
  });

  test('a estrela: 7 dias seguidos, um por dia, com um prêmio cada', () async {
    final s = await store();
    expect((await CasaDoCapi.registrarPartida(s, dia(15)))!.dia, 1);
    expect(s.stars, 3);
    expect(await CasaDoCapi.registrarPartida(s, dia(15)), isNull);
    await jogar(s, [16, 17, 18, 19, 20]);
    expect(s.stars, 3 + 5 + 5);
    expect(CasaDoCapi.temEstrela(s, dia(20)), isFalse);
    expect((await CasaDoCapi.registrarPartida(s, dia(21)))!.dia, 7);
    expect(CasaDoCapi.temEstrela(s, dia(21)), isTrue);
    // Hers for the season, January included.
    expect(CasaDoCapi.sequencia(s, dia(3, 1)), 7);
  });

  test('dois dias faltando: recomeça, sem pagar os prêmios de novo', () async {
    final s = await store();
    await jogar(s, [15, 16]);
    final tinha = s.stars;
    expect(CasaDoCapi.paraSalvar(s, dia(19)), 0);
    expect(CasaDoCapi.sequencia(s, dia(19)), 0);
    final d = await CasaDoCapi.registrarPartida(s, dia(19));
    expect((d!.dia, d.premio), (1, null));
    expect(s.stars, tinha);
  });

  test('faltou um dia: dá para salvar, uma vez só', () async {
    final s = await store();
    await jogar(s, [14, 15, 16]);
    expect(CasaDoCapi.paraSalvar(s, dia(17)), 0);
    expect(CasaDoCapi.paraSalvar(s, dia(18)), 3);
    expect(await CasaDoCapi.salvar(s, dia(18)), isTrue);
    expect(CasaDoCapi.sequencia(s, dia(18)), 3);
    expect((await CasaDoCapi.registrarPartida(s, dia(18)))!.dia, 4);
    expect(CasaDoCapi.paraSalvar(s, dia(20)), 0);
    expect(await CasaDoCapi.salvar(s, dia(20)), isFalse);
  });

  test('salvar depois de já ter jogado no dia', () async {
    final s = await store();
    await jogar(s, [14, 15, 16, 18]);
    expect(CasaDoCapi.sequencia(s, dia(18)), 1);
    expect(CasaDoCapi.paraSalvar(s, dia(18)), 3);
    expect(await CasaDoCapi.salvar(s, dia(18)), isTrue);
    expect(CasaDoCapi.sequencia(s, dia(18)), 4);
    expect((await CasaDoCapi.registrarPartida(s, dia(19)))!.dia, 5);
  });

  test('árvore completa: o chapéu, e 5 estrelas por dia até 6/1', () async {
    final s = await store();
    await s.addBoughtStars(400);
    for (var d = 14; d <= 20; d++) {
      await CasaDoCapi.registrarPartida(s, dia(d));
      await CasaDoCapi.pendurar(s, dia(d));
      await CasaDoCapi.pendurar(s, dia(d));
    }
    final hoje = dia(20);
    expect(CasaDoCapi.completa(s, hoje), isTrue);
    expect(s.unlockedHats, contains(CasaDoCapi.roupa));
    expect(CapiHat.fromIdOrNull(CasaDoCapi.roupa), isNotNull);
    // Today's gift is the hat.
    expect(CasaDoCapi.presenteDisponivel(s, hoje), isFalse);
    final tinha = s.stars;
    expect(await CasaDoCapi.pegarPresente(s, dia(21)), isNotNull);
    expect(await CasaDoCapi.pegarPresente(s, dia(21)), isNull);
    expect(s.stars, tinha + 5);
    expect(CasaDoCapi.presenteDisponivel(s, dia(6, 1)), isTrue);
    expect(CasaDoCapi.presenteDisponivel(s, dia(7, 1)), isFalse);
  });

  test('fechada fora do Natal e antes da fase 5', () async {
    final s = await store();
    expect(await CasaDoCapi.registrarPartida(s, dia(30, 11)), isNull);
    final novo = await store({'level': 3});
    expect(await CasaDoCapi.registrarPartida(novo, dia(15)), isNull);
    expect(novo.stars, 0);
  });

  test('até quando dá tempo de começar a estrela', () async {
    final s = await store();
    expect(CasaDoCapi.daTempo(s, dia(31)), isTrue);
    expect(CasaDoCapi.daTempo(s, dia(1, 1)), isFalse);
    await jogar(s, [31]);
    expect(CasaDoCapi.daTempo(s, dia(1, 1)), isTrue);
  });

  test('a casinha: presente, ou as 42 estrelas de volta, uma vez', () async {
    final s = await store();
    expect(await CasaDoCapi.entrar(s), BoasVindas.ganhou);
    expect(s.villageItems, contains(CasaDoCapi.casinha));
    expect(await CasaDoCapi.entrar(s), isNull);
    expect(s.stars, 0);

    final tinha = await store();
    await tinha.addVillageItem(CasaDoCapi.casinha);
    expect(await CasaDoCapi.entrar(tinha), BoasVindas.devolvida);
    expect(await CasaDoCapi.entrar(tinha), isNull);
    expect(tinha.stars, 42);
  });

  test('o chapéu só aparece no Natal, ou para quem tem', () async {
    final s = await store();
    final c = Wardrobe.byId(CasaDoCapi.roupa)!;
    expect(Wardrobe.visivel(s, c, dia(20)), isTrue);
    expect(Wardrobe.visivel(s, c, DateTime(2027, 3, 1)), isFalse);
    await s.unlockHat(c.id);
    expect(Wardrobe.visivel(s, c, DateTime(2027, 3, 1)), isTrue);
  });
}
