import { expect, test } from '@playwright/test';
import { openApp, snap, state, waitForState } from './helpers';

test('passe do capi: pega prêmios grátis, libera o premium e pega o lendário', async ({ page }, testInfo) => {
  await openApp(page, { level: 10, stars: 0 });
  // 2 levels of pass points (20 a level), as if earned by playing.
  await page.evaluate(() => (window as any).__bb.earnStars(45));
  await waitForState(page, (s) => s.stars === 45 && s.passe?.nivel === 2, 'nível 2 do passe');

  await page.getByRole('button', { name: 'Missões Diárias' }).click();
  await page.getByRole('button', { name: /^Passe do Capi, 2 prêmios para pegar/ }).click();
  await expect(page.getByText('Nível 2 de 30')).toBeVisible();
  // What buying gives at once: levels 1 and 2 of the premium track.
  await expect(page.getByText(/na hora: \+8 estrelas/)).toBeVisible();
  await page.waitForTimeout(400);
  await snap(page, testInfo, `passe-${testInfo.project.name}`);

  // Free track: once.
  await page.getByRole('button', { name: 'Nível 1 grátis: 3 estrelas, pegar' }).click();
  await waitForState(page, (s) => s.stars === 48, '+3 estrelas');
  await expect(page.getByRole('button', { name: 'Nível 1 grátis: 3 estrelas, pegar' })).toHaveCount(0);

  // Premium: locked until bought (the browser shop is simulated).
  await expect(page.getByText('Nível 1 premium: 8 estrelas, bloqueado')).toBeVisible();
  await page.getByRole('button', { name: /^Liberar a trilha premium do Passe/ }).click();
  await waitForState(page, (s) => s.passe?.premium === true, 'premium liberado');
  await page.getByRole('button', { name: 'Nível 1 premium: 8 estrelas, pegar' }).click();
  await waitForState(page, (s) => s.stars === 56, '+8 estrelas');
  expect((await state(page)).passe!.premium).toBe(true);
});

test('passe do capi: um toque resgata tudo o que está pronto', async ({ page }) => {
  await openApp(page, { level: 10, stars: 0 });
  await page.evaluate(() => (window as any).__bb.earnStars(65));
  await waitForState(page, (s) => s.passe?.nivel === 3, 'nível 3 do passe');
  await page.getByRole('button', { name: 'Missões Diárias' }).click();
  await page.getByRole('button', { name: /^Passe do Capi, 3 prêmios para pegar/ }).click();
  const tudo = page.getByRole('button', { name: 'Resgatar 3 prêmios' });
  await tudo.click();
  // Levels 1 to 3 of the free track: 3 stars, a shovel, 3 stars.
  await waitForState(page, (s) => s.stars === 71, '+6 estrelas');
  await expect(page.getByText(/^Você ganhou: 6 estrelas, 1 pá/).first()).toBeVisible();
  await expect(tudo).toHaveCount(0);
});
