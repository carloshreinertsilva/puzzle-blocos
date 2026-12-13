import { expect, test } from '@playwright/test';
import { openApp, snap, startLevel, waitForState } from './helpers';

// The other games of the family (core/mais_jogos.dart): the sheet in the
// settings and the card after a win, which browser tests only see when
// they ask for it.

test('mais jogos: folha nas Configurações', async ({ page }, testInfo) => {
  await openApp(page, { level: 12 });
  await page.getByRole('button', { name: 'Configurações' }).click();
  const mais = page.getByRole('button', { name: 'Mais jogos' });
  await mais.scrollIntoViewIfNeeded();
  await mais.click();
  for (const nome of ['Baixar CapiFind!', 'Baixar CapiWisp!', 'Instagram', 'TikTok']) {
    await expect(page.getByRole('button', { name: nome, exact: true })).toBeInViewport();
  }
  await expect(page.getByRole('button', { name: 'Baixar CapiHard' })).toHaveCount(0);
  // Without a GPU the icons take a while to appear.
  await page.waitForTimeout(2_500);
  await snap(page, testInfo, `mais-jogos-${testInfo.project.name}`);
});

test('mais jogos: cartão depois de vencer, e "Agora não" fecha', async ({ page }, testInfo) => {
  await openApp(page, {
    level: 12,
    gamesPlayed: 20,
    novidadesVistas: 999,
    firstOpenAt: Date.now() - 3 * 86_400_000,
    seen_testar_mais_jogos: true,
  });
  await startLevel(page);
  const entendi = page.getByRole('button', { name: 'Entendi!' });
  if (await entendi.isVisible().catch(() => false)) await entendi.click();
  await page.evaluate(() => (window as any).__bb.win());
  await waitForState(page, (x) => x.showOutcome === true, 'vitória');
  await page.getByRole('button', { name: 'Menu' }).click();
  await waitForState(page, (x) => x.screen === 'home', 'menu');

  const conhecer = page.getByRole('button', { name: 'Conhecer', exact: true });
  await expect(conhecer).toBeVisible({ timeout: 20_000 });
  await page.waitForTimeout(500);
  await snap(page, testInfo, `cartao-jogo-${testInfo.project.name}`);
  await page.getByRole('button', { name: 'Agora não', exact: true }).click();
  await expect(conhecer).toHaveCount(0);
  expect(await page.evaluate(() => localStorage.getItem('flutter.maisJogosNaoEm'))).not.toBeNull();
});
