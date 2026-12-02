import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/services/avaliacao.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProgressStore> _store({int vencidas = 20, int segundos = 0}) async {
  SharedPreferences.setMockInitialValues({
    'levelsWon': vencidas,
    'tempoDeTelaSeg': segundos,
  });
  return ProgressStore.load();
}

void main() {
  final agora = DateTime(2026, 11, 10, 15);

  test('not before the player has won enough levels', () async {
    final novato = await _store(vencidas: 4);
    expect(Avaliacao.devePedir(novato, 6, agora, estrelas: 3), isFalse);
    final s = await _store();
    expect(
      Avaliacao.devePedir(s, Avaliacao.faseMinima - 1, agora, estrelas: 3),
      isFalse,
    );
    expect(
      Avaliacao.devePedir(s, Avaliacao.faseMinima, agora, estrelas: 3),
      isTrue,
    );
    expect(Avaliacao.faseMinima, 5);
  });

  test('after a level, only a win with all 3 stars', () async {
    final s = await _store();
    for (final estrelas in [0, 1, 2]) {
      expect(Avaliacao.devePedir(s, 20, agora, estrelas: estrelas), isFalse);
    }
    expect(Avaliacao.devePedir(s, 20, agora, estrelas: 3), isTrue);
  });

  test('at most every 4 days, and 3 times ever', () async {
    final s = await _store();
    await s.setAvaliacaoPedida(agora);
    expect(
      Avaliacao.devePedir(
        s,
        20,
        agora.add(const Duration(days: 3)),
        estrelas: 3,
      ),
      isFalse,
    );
    var t = agora.add(Avaliacao.intervalo);
    expect(Avaliacao.devePedir(s, 20, t, estrelas: 3), isTrue);
    await s.setAvaliacaoPedida(t);
    t = t.add(Avaliacao.intervalo);
    await s.setAvaliacaoPedida(t);
    expect(s.avaliacaoPedidos, 3);
    expect(
      Avaliacao.devePedir(s, 20, t.add(const Duration(days: 365)), estrelas: 3),
      isFalse,
    );
  });

  test('not right after a full-screen ad', () async {
    final s = await _store();
    await s.setLastFullscreenAt(agora.subtract(const Duration(minutes: 1)));
    expect(Avaliacao.devePedir(s, 20, agora, estrelas: 3), isFalse);
    expect(
      Avaliacao.devePedir(
        s,
        20,
        agora.add(const Duration(minutes: 3)),
        estrelas: 3,
      ),
      isTrue,
    );
  });

  test('on the menu: only back from a good match, with five minutes of '
      'screen and three levels won', () async {
    bool menu(ProgressStore s, {bool bom = true, DateTime? quando}) =>
        Avaliacao.devePedirNoMenu(s, quando ?? agora, momentoBom: bom);
    final pouco = await _store(vencidas: 3, segundos: 299);
    expect(menu(pouco), isFalse);
    final poucas = await _store(vencidas: 2, segundos: 900);
    expect(menu(poucas), isFalse);
    final s = await _store(vencidas: 3, segundos: 300);
    expect(menu(s), isTrue);
    // Never after a loss.
    expect(menu(s, bom: false), isFalse);
    // Asked once: not again for a long while, by either way.
    await s.setAvaliacaoPedida(agora);
    final amanha = agora.add(const Duration(days: 1));
    expect(menu(s, quando: amanha), isFalse);
    expect(Avaliacao.devePedirNaVila(s, amanha), isFalse);
  });

  test('a new village item is a good moment too', () async {
    final novato = await _store(vencidas: 2);
    expect(Avaliacao.devePedirNaVila(novato, agora), isFalse);
    final s = await _store(vencidas: 3);
    expect(Avaliacao.devePedirNaVila(s, agora), isTrue);
    // Not right after a full-screen ad.
    await s.setLastFullscreenAt(agora.subtract(const Duration(minutes: 1)));
    expect(Avaliacao.devePedirNaVila(s, agora), isFalse);
  });

  test('time with the game open adds up', () async {
    final s = await _store();
    await s.addTempoDeTela(Avaliacao.passo);
    await s.addTempoDeTela(Avaliacao.passo);
    expect(s.tempoDeTela, Avaliacao.passo * 2);
  });
}
