import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/core/mais_jogos.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProgressStore> _store([Map<String, Object> extra = const {}]) async {
  SharedPreferences.setMockInitialValues({
    'gamesPlayed': 5,
    'firstOpenAt': DateTime(2026, 12, 12, 23).millisecondsSinceEpoch,
    ...extra,
  });
  return ProgressStore.load();
}

void main() {
  // The day after the first opening.
  final agora = DateTime(2026, 12, 13, 9);

  OutroJogo? jogo(ProgressStore s, DateTime t, {bool venceu = true}) =>
      MaisJogos.paraConvidar(s, t, venceu: venceu);

  test('só depois de uma vitória', () async {
    final s = await _store();
    expect(jogo(s, agora), OutroJogo.capifind);
    expect(jogo(s, agora, venceu: false), isNull);
  });

  test('só do segundo dia em diante e com 5 partidas', () async {
    expect(jogo(await _store(), DateTime(2026, 12, 12, 23, 50)), isNull);
    expect(jogo(await _store({'gamesPlayed': 4}), agora), isNull);
  });

  test('no máximo um por dia, em rodízio', () async {
    final s = await _store();
    await s.setMaisJogosMostrado('capifind', agora);
    expect(jogo(s, agora.add(const Duration(hours: 10))), isNull);
    final amanha = agora.add(const Duration(days: 1));
    expect(jogo(s, amanha), OutroJogo.capiwisp);
    await s.setMaisJogosMostrado('capiwisp', amanha);
    final depois = amanha.add(const Duration(days: 1));
    expect(jogo(s, depois), OutroJogo.capihard);
    await s.setMaisJogosMostrado('capihard', depois);
    expect(jogo(s, depois.add(const Duration(days: 1))), OutroJogo.capifind);
  });

  test('depois de "Agora não", só em 7 dias', () async {
    final s = await _store();
    await s.setMaisJogosMostrado('capifind', agora);
    await s.setMaisJogosNaoEm(agora);
    expect(jogo(s, agora.add(const Duration(days: 6))), isNull);
    expect(jogo(s, agora.add(const Duration(days: 7))), isNotNull);
  });

  test('quem abriu a loja de um jogo não vê mais o convite dele', () async {
    final s = await _store();
    await s.addMaisJogosTocado('capifind');
    expect(jogo(s, agora), OutroJogo.capiwisp);
    await s.addMaisJogosTocado('capiwisp');
    expect(jogo(s, agora), OutroJogo.capihard);
    await s.addMaisJogosTocado('capihard');
    expect(jogo(s, agora), isNull);
  });

  test('nunca logo depois de um anúncio, nem para quem os tirou', () async {
    expect(jogo(await _store({'adsRemoved': true}), agora), isNull);
    final s = await _store();
    await s.setLastFullscreenAt(agora);
    expect(jogo(s, agora.add(const Duration(minutes: 1))), isNull);
    expect(jogo(s, agora.add(const Duration(minutes: 4))), isNotNull);
  });

  test('no iPhone, só jogos da App Store (nada de Google Play)', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(MaisJogos.disponiveis.map((j) => j.link), [
      'https://apps.apple.com/app/id6845125037',
      'https://apps.apple.com/app/id6844103334',
      'https://apps.apple.com/app/id6845837345',
    ]);
    expect(jogo(await _store(), agora), OutroJogo.capifind);
  });

  test('os três jogos que estão na Google Play aparecem', () {
    expect(MaisJogos.disponiveis, OutroJogo.values);
    for (final j in OutroJogo.values) {
      expect(j.link, startsWith('https://play.google.com/'));
    }
  });
}
