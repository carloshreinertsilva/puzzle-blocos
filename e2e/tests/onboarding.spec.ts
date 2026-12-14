import { expect, test, type Page, type TestInfo } from '@playwright/test';
import { dragPiece, inside, openFresh, snap, state, waitForState } from './helpers';

/** A capture in the report and as a file (test-results/…/<name>.png). */
async function foto(page: Page, testInfo: TestInfo, name: string) {
  await page.screenshot({ path: testInfo.outputPath(`${name}.png`) });
  await snap(page, testInfo, name);
}

const PRESENTE = /Um presente pra você: Óculos de Sol/;

test('primeira vez: tutorial, fase 1 e, com a vitória, o menu com o presente', async ({ page }, testInfo) => {
  test.setTimeout(240_000);
  await openFresh(page);
  await expect(page.getByText(/Eu sou o Capi/)).toBeVisible();
  await snap(page, testInfo, `tutorial-${testInfo.project.name}`);

  for (let step = 0; step < 2; step++) {
    const s = await waitForState(page, (x) => x.tutorialStep === step && x.hint !== undefined, `passo ${step + 1}`);
    const [slot, row, col] = s.hint!;
    await dragPiece(page, slot, row, col);
  }
  await waitForState(page, (x) => x.tutorialStep === 2, 'tutorial concluído');
  const vw = page.viewportSize()!.width;
  const vh = page.viewportSize()!.height;
  const bora = page.getByRole('button', { name: 'Bora!' });
  await expect(bora).toBeVisible();
  expect(inside((await bora.boundingBox())!, vw, vh)).toBe(true);
  await foto(page, testInfo, `tutorial-fim-${testInfo.project.name}`);
  await bora.click();

  // Level 1 right away: no menu, no guide and no name to type.
  const s = await waitForState(page, (x) => x.mode === 'levels' && x.status === 'playing', 'fase 1');
  expect(s.level).toBe(1);
  await page.waitForTimeout(600);
  await foto(page, testInfo, `fase-1-${testInfo.project.name}`);
  await page.evaluate(() => (window as any).__bb.win());
  const pegar = page.getByRole('button', { name: 'Pegar presente' });
  await expect(pegar).toBeVisible({ timeout: 15_000 });
  await foto(page, testInfo, `vitoria-1-${testInfo.project.name}`);
  await pegar.click();

  // Then the menu, with Capi's gift on him.
  await waitForState(page, (x) => x.screen === 'home', 'menu');
  await expect(page.getByText(PRESENTE)).toBeVisible();
  expect((await state(page)).unlockedHats).toContain('oculos_sol');
  // While the guide is up, the menu underneath can't be reached.
  await expect(page.getByRole('button', { name: /^Jogar · Fase/ })).toHaveCount(0);
  expect(inside((await bora.boundingBox())!, vw, vh)).toBe(true);
  await page.waitForTimeout(400);
  await foto(page, testInfo, `guia-presente-${testInfo.project.name}`);
  await bora.click();
  await page.getByRole('button', { name: /^Jogar · Fase 2/ }).click();
  await waitForState(page, (x) => x.screen === 'game' && x.level === 2, 'fase 2');
});

test('"Pular tutorial" leva à fase 1; pela pausa se vai ao menu, e o guia não volta', async ({ page }) => {
  await openFresh(page);
  await page.getByRole('button', { name: 'Pular tutorial' }).click();
  await page.getByRole('button', { name: 'Bora!' }).click();
  await waitForState(page, (x) => x.mode === 'levels' && x.status === 'playing', 'fase 1');
  await page.getByRole('button', { name: 'Pausar' }).click();
  await page.getByRole('button', { name: 'Menu' }).click();
  await waitForState(page, (x) => x.screen === 'home', 'menu');
  await expect(page.getByText(PRESENTE)).toBeVisible();
  await page.getByRole('button', { name: 'Bora!' }).click();
  await expect(page.getByRole('button', { name: /^Jogar · Fase 1/ })).toBeVisible();

  // Opening the game again: the menu (with the daily gift, which waited for
  // the guide), without the guide.
  await page.reload();
  await page.waitForFunction(() => (window as any).__bb !== undefined, null, { timeout: 30_000 });
  await expect(
    page
      .getByRole('button', { name: /^Pegar o presente do dia/ })
      .or(page.getByRole('button', { name: /^Jogar · Fase 1/ })),
  ).toBeVisible();
  await expect(page.getByText(PRESENTE)).toHaveCount(0);
});

test('menu que cresce: o Infinito abre na fase 5 e o Capi aponta para Modos', async ({ page }, testInfo) => {
  // The daily gift already opened by itself today.
  const d = new Date();
  const giftShown = d.getFullYear() * 10000 + (d.getMonth() + 1) * 100 + d.getDate();
  const novo = { seen_tutorial: true, seen_menu: true, seen_guia_menu: true, seen_menu_cresce: true, giftShown };
  const outras = { seen_news_daily: true, seen_news_duel: true, seen_news_missoes: true, seen_news_convite: true };
  // Before it opens, nothing locked takes room on the menu.
  await openFresh(page, { ...novo, level: 2 });
  await expect(page.getByRole('button', { name: /^Jogar · Fase 2/ })).toBeVisible();
  for (const nome of ['Infinito', 'Modos', 'Desafio diário', 'Missões Diárias', 'Passe do Capi', 'Convidar amigos']) {
    await expect(page.getByRole('button', { name: nome })).toHaveCount(0);
  }
  await expect(page.getByRole('button', { name: /^Ranking/ })).toHaveCount(0);

  await openFresh(page, { ...novo, ...outras, level: 5 });
  await expect(page.getByText(/Liberei o modo Infinito/)).toBeVisible();
  await page.waitForTimeout(400);
  await snap(page, testInfo, `menu-modo-liberado-${testInfo.project.name}`);
  await page.getByRole('button', { name: 'Bora!' }).click();
  const jogar = (await page.getByRole('button', { name: /^Jogar · Fase 5/ }).boundingBox())!;
  const modos = (await page.getByRole('button', { name: 'Modos' }).boundingBox())!;
  // By "Jogar", on the same line, and smaller.
  expect(modos.x).toBeGreaterThan(jogar.x + jogar.width);
  expect(Math.abs(modos.y + modos.height / 2 - (jogar.y + jogar.height / 2))).toBeLessThan(12);
  expect(modos.width).toBeLessThan(jogar.width);
  await page.getByRole('button', { name: 'Modos' }).click();
  await page.getByRole('button', { name: /^Infinito/ }).click();
  await waitForState(page, (s) => s.screen === 'game' && s.mode === 'endless', 'Infinito aberto pelo menu');
});
