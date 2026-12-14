import { expect, test } from '@playwright/test';
import { inside, openApp, overlap, snap, startLevel, state, waitForState } from './helpers';

// The Casa do Capi (core/casa.dart), open with the Christmas look, which
// browser tests only see when the address asks for it.

/** The season and the day, as the game keeps them (casa_<what>_<season>). */
function hoje(menos = 0) {
  const d = new Date();
  d.setDate(d.getDate() - menos);
  return d.getFullYear() * 10000 + (d.getMonth() + 1) * 100 + d.getDate();
}
const agora = new Date();
const ano = agora.getMonth() === 0 ? agora.getFullYear() - 1 : agora.getFullYear();
const casa = (v: Record<string, number>) =>
  Object.fromEntries(Object.entries(v).map(([k, n]) => [`casa_${k}_${ano}`, n]));
const NATAL = '/?cenario=natal';
const salvo = { level: 12, gamesPlayed: 20, novidadesVistas: 999 };

test('casa: entra pelo menu, pendura 2 enfeites e o terceiro fica para amanhã', async ({ page }, testInfo) => {
  await openApp(page, { ...salvo, stars: 60, pupsSaved: 3 }, NATAL);
  await snap(page, testInfo, `casa-menu-${testInfo.project.name}`);
  // The new button takes no room from the others.
  const vp = page.viewportSize()!;
  const caixas = [];
  for (const b of await page.getByRole('button').all()) {
    const caixa = (await b.boundingBox())!;
    expect(inside(caixa, vp.width, vp.height)).toBe(true);
    for (const outra of caixas) expect(overlap(caixa, outra)).toBe(false);
    caixas.push(caixa);
  }

  await page.getByRole('button', { name: 'Casa do Capi' }).click();
  await waitForState(page, (s) => s.screen === 'casa', 'casa aberta');
  // The little house in the village comes as a gift.
  await waitForState(page, (s) => s.villageItems!.includes('casinha'), 'casinha de presente');
  await page.waitForTimeout(1_200);
  await snap(page, testInfo, `casa-vazia-${testInfo.project.name}`);

  await page.getByRole('button', { name: 'Pendurar Bloco azul' }).click();
  await waitForState(page, (s) => s.stars === 50, 'gastou 10 estrelas');
  await page.getByRole('button', { name: 'Pendurar Bloco amarelo' }).click();
  await waitForState(page, (s) => s.stars === 38, 'gastou 12 estrelas');
  await expect(page.getByRole('button', { name: /^Pendurar/ })).toHaveCount(0);
  await expect(page.getByText('Mais enfeites amanhã')).toBeVisible();
  await page.waitForTimeout(800);
  await snap(page, testInfo, `casa-fala-${testInfo.project.name}`);

  await page.getByRole('button', { name: 'Jogar' }).click();
  await waitForState(page, (s) => s.screen === 'game' && s.level === 12, 'foi jogar');
});

test('casa: terminar uma partida acende o dia da estrela, com o prêmio', async ({ page }, testInfo) => {
  await openApp(page, { ...salvo, stars: 0, ...casa({ seq: 2, seqDia: hoje(1), diasPagos: 2 }) }, NATAL);
  await startLevel(page);
  const entendi = page.getByRole('button', { name: 'Entendi!' });
  if (await entendi.isVisible().catch(() => false)) await entendi.click();
  await page.evaluate(() => (window as any).__bb.win());
  // Day 3 pays 5 stars, on top of the level's own.
  await waitForState(page, (s) => s.showOutcome === true && s.stars! > 5, 'prêmio do dia 3');
  await page.getByRole('button', { name: 'Menu' }).click();
  await waitForState(page, (s) => s.screen === 'home', 'voltou ao menu');
  await page.waitForTimeout(600);
  await snap(page, testInfo, `casa-dia-${testInfo.project.name}`);
  await page.waitForTimeout(3_000);
  await page.getByRole('button', { name: 'Casa do Capi' }).click();
  await expect(page.getByText('3 de 7 dias seguidos')).toBeVisible();
});

test('casa: faltou um dia, um vídeo salva a sequência', async ({ page }, testInfo) => {
  await openApp(page, { ...salvo, stars: 0, seen_casa_entrou: true, ...casa({ seq: 4, seqDia: hoje(2), diasPagos: 4, enfeites: 5 }) }, NATAL);
  await page.getByRole('button', { name: 'Casa do Capi' }).click();
  await expect(page.getByText('0 de 7 dias seguidos')).toBeVisible();
  await page.waitForTimeout(1_000);
  await snap(page, testInfo, `casa-salvar-${testInfo.project.name}`);
  await page.getByRole('button', { name: 'Ver vídeo e salvar a sequência' }).click();
  await expect(page.getByText('4 de 7 dias seguidos')).toBeVisible();
  await expect(page.getByText('Termine uma partida hoje para acender o dia 5.')).toBeVisible();
});

test('casa: o último enfeite acende a árvore e dá o chapéu', async ({ page }, testInfo) => {
  await openApp(page, { ...salvo, stars: 70, seen_casa_entrou: true, ...casa({ enfeites: 11, estrela: 1 }) }, NATAL);
  await page.getByRole('button', { name: 'Casa do Capi' }).click();
  await page.getByRole('button', { name: 'Pendurar Bloco roxo' }).click();
  await expect(page.getByRole('button', { name: 'Vestir agora' })).toBeVisible();
  await page.waitForTimeout(500);
  await snap(page, testInfo, `casa-chapeu-${testInfo.project.name}`);
  await page.getByRole('button', { name: 'Vestir agora' }).click();
  await waitForState(page, (s) => s.equippedHat === 'chapeu_arvore', 'vestiu o chapéu');
  expect((await state(page)).stars).toBe(10);
  await page.waitForTimeout(800);
  await snap(page, testInfo, `casa-completa-${testInfo.project.name}`);
});

test('casa: fora do Natal o botão não aparece', async ({ page }) => {
  await openApp(page, salvo);
  await expect(page.getByRole('button', { name: 'Casa do Capi' })).toHaveCount(0);
});
