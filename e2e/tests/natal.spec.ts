import { expect, test } from '@playwright/test';
import { inside, openApp, overlap, playMove, snap, startLevel, state, waitForState } from './helpers';

// The Christmas look (core/cenario.dart), which browser tests only see when
// the address asks for it: the game must work the same with it on.

test('natal: menu e partida enfeitados, e tudo funciona igual', async ({ page }, testInfo) => {
  await openApp(page, { level: 12, gamesPlayed: 20, novidadesVistas: 999 }, '/?cenario=natal');
  const vp = page.viewportSize()!;
  // The candy cane and the snow take no room from the buttons.
  const caixas = [];
  for (const b of await page.getByRole('button').all()) {
    const caixa = (await b.boundingBox())!;
    expect(inside(caixa, vp.width, vp.height)).toBe(true);
    for (const outra of caixas) expect(overlap(caixa, outra)).toBe(false);
    caixas.push(caixa);
  }
  await snap(page, testInfo, `natal-menu-${testInfo.project.name}`);

  await startLevel(page);
  const entendi = page.getByRole('button', { name: 'Entendi!' });
  if (await entendi.isVisible().catch(() => false)) await entendi.click();
  await page.waitForTimeout(1_000);
  const antes = (await state(page)).score;
  await playMove(page);
  await waitForState(page, (s) => s.score > antes, 'peça encaixada');
  await snap(page, testInfo, `natal-partida-${testInfo.project.name}`);
});
