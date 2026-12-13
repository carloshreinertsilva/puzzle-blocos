import { mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { expect, test, type Page, type TestInfo } from '@playwright/test';
import { snap, state, waitForState } from './helpers';

/**
 * A revisão da Apple, passo a passo, como o revisor faz: instalação nova,
 * em inglês, achando cada uma das 15 compras só pelo que está escrito em
 * docs/loja/ios/revisao-2.1-compras-2.md. Usa a loja simulada (a compra
 * passa na hora) e muda a data do aparelho como o revisor faria nos
 * Ajustes do iPhone.
 *
 * Com CAPTURAS=1, salva as telas numeradas em docs/loja/ios/passo-a-passo/
 * (só no tamanho de iPhone):
 *   CAPTURAS=1 npx playwright test revisao_apple --project=iphone-pro-max
 */
test.use({ locale: 'en-US' });
// Each test reopens the app several times (new days, Level 8).
test.describe.configure({ timeout: 480_000 });

/** A new install with the phone in English (test builds read the language
 * from the address; a real iPhone, from its settings). */
async function instalar(page: Page) {
  await page.goto('/?lang=en');
  await page.waitForFunction(() => (window as any).__bb !== undefined, null, { timeout: 30_000 });
}

const DIA = 86_400_000;

/** The six legendary outfits, by the names the shop shows in English. */
const LENDARIOS = ['Hero Mask', 'Angel Wings', 'Rainbow Fur', 'Galaxy Fur', 'Diamond Necklace', 'Jetpack'];
const LENDARIO = new RegExp(`^Buy (${LENDARIOS.join('|')}) for `);

/** The device clock, moved like the reviewer does in Settings → Date & Time
 * (it survives reopening the app, like the phone's own date). */
async function relogio(page: Page) {
  await page.addInitScript(() => {
    const Real = Date;
    const desvio = () => Number(localStorage.getItem('__desvio') ?? 0);
    class Relogio extends Real {
      constructor(...args: any[]) {
        if (args.length === 0) super(Real.now() + desvio());
        // @ts-ignore
        else super(...args);
      }
      static now() {
        return Real.now() + desvio();
      }
    }
    (window as any).Date = Relogio;
  });
}

async function avancarDias(page: Page, dias: number) {
  await page.evaluate((ms) => {
    const atual = Number(localStorage.getItem('__desvio') ?? 0);
    localStorage.setItem('__desvio', String(atual + ms));
  }, dias * DIA);
}

async function captura(page: Page, testInfo: TestInfo, nome: string) {
  await page.waitForTimeout(500);
  if (process.env.CAPTURAS && testInfo.project.name === 'iphone-pro-max') {
    const pasta = join(__dirname, '..', '..', 'docs', 'loja', 'ios', 'passo-a-passo');
    mkdirSync(pasta, { recursive: true });
    await page.screenshot({ path: join(pasta, `${nome}.png`) });
  }
  await snap(page, testInfo, nome);
}

/** What may open over the menu when the app is reopened, as the steps
 * tell the reviewer: the daily gift ("Claim", then "Close") and Capi
 * telling about a mode just unlocked ("Let's go!"). */
async function limparMenu(page: Page) {
  const loja = page.getByRole('button', { name: 'Shop', exact: true });
  for (let i = 0; i < 12; i++) {
    await page.waitForTimeout(700);
    const pegar = page.getByRole('button', { name: /^Claim the day \d+ gift/ });
    const bora = page.getByRole('button', { name: "Let's go!" });
    const fechar = page.getByRole('button', { name: 'Close' });
    const agoraNao = page.getByRole('button', { name: 'Not now' });
    if (await pegar.isVisible()) await pegar.click();
    else if (await bora.isVisible()) await bora.click();
    else if (await agoraNao.isVisible()) await agoraNao.click();
    else if (await fechar.isVisible()) await fechar.click();
    else if (await loja.isVisible()) return;
  }
  await expect(loja).toBeVisible();
}

/** Reopens the app (after changing the date, as the reviewer would). */
async function reabrir(page: Page) {
  await page.reload();
  await page.waitForFunction(() => (window as any).__bb !== undefined, null, { timeout: 30_000 });
  await limparMenu(page);
}

async function abrirLoja(page: Page) {
  await page.getByRole('button', { name: 'Shop', exact: true }).click();
  await expect(page.getByText("Capi's Shop").first()).toBeVisible({ timeout: 30_000 });
}

async function fecharLoja(page: Page) {
  await page.getByRole('button', { name: 'Close' }).click();
  await expect(page.getByText("Capi's Shop")).toHaveCount(0, { timeout: 10_000 });
}

/** A new install, in English, up to the main menu, as the steps say. */
async function ateOMenu(page: Page, testInfo?: TestInfo) {
  await instalar(page);
  const pular = page.getByRole('button', { name: 'Skip tutorial' });
  await expect(pular).toBeVisible({ timeout: 30_000 });
  if (testInfo) await captura(page, testInfo, '01-tutorial-skip');
  await pular.click();
  const bora = page.getByRole('button', { name: "Let's go!" });
  await expect(bora).toBeVisible();
  if (testInfo) await captura(page, testInfo, '02-tutorial-lets-go');
  await bora.click();
  // Level 1 comes first; the pause leads to the menu.
  await waitForState(page, (x) => x.mode === 'levels' && x.status === 'playing', 'level 1');
  await page.getByRole('button', { name: 'Pause' }).click();
  await page.getByRole('button', { name: 'Menu' }).click();
  await waitForState(page, (x) => x.screen === 'home', 'menu');
  await expect(page.getByText(/A gift for you/)).toBeVisible();
  if (testInfo) await captura(page, testInfo, '03-guia-presente');
  await page.getByRole('button', { name: "Let's go!" }).click();
  await expect(page.getByRole('button', { name: /^Play · Level 1/ })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Shop', exact: true })).toBeVisible();
}

test('as 15 compras, a partir de uma instalação nova em inglês', async ({ page }, testInfo) => {
  await relogio(page);
  await ateOMenu(page, testInfo);
  await captura(page, testInfo, '04-menu-shop');

  await abrirLoja(page);
  // Nothing in the shop says the purchases are not sold here.
  await expect(page.getByText(/not for sale|Android|Google Play/i)).toHaveCount(0);
  await expect(page.getByRole('button', { name: 'Restore purchases' })).toBeVisible();
  await captura(page, testInfo, '05-loja-topo');

  const vista = async (nome: RegExp) => {
    const b = page.getByRole('button', { name: nome });
    await b.scrollIntoViewIfNeeded();
    await expect(b).toBeVisible();
    return b;
  };
  // Every one-off item of the first days, each with its price.
  const inicial = await vista(/^Buy Starter Pack for /);
  await expect(page.getByText(/^Limited-time offer: ends in 3 days/)).toBeVisible();
  await vista(/^Buy Remove ads for /);
  // A new player's piggy bank already holds 150 stars: it can be bought at
  // once, without playing.
  const cofrinho = await vista(/^Break the piggy bank for /);
  await expect(page.getByText('150 of 400 stars saved')).toBeVisible();
  await captura(page, testInfo, '06-loja-pacote-inicial-cofrinho');
  const antesDoCofrinho = (await state(page)).stars ?? 0;
  await cofrinho.click();
  await expect.poll(async () => (await state(page)).stars).toBe(antesDoCofrinho + 150);
  // Broken: it says how much is missing until the next time.
  await vista(/^Capi's Piggy Bank, .+: 150 more stars needed to break it$/);
  await expect(page.getByText('150 more stars needed to break it (minimum 150).')).toBeVisible();
  await vista(LENDARIO);
  await expect(page.getByText("Today's deals")).toBeVisible();
  await captura(page, testInfo, '07-loja-ofertas-do-dia');
  await vista(/^Open the Capi Pass$/);
  await vista(/^Buy 150 stars for /);
  await vista(/^Buy 400 stars for /);
  await vista(/^Buy 1,000 stars for /);
  await vista(/^Buy Tool kit for /);
  await captura(page, testInfo, '08-loja-estrelas-kit');

  // Buying: consumables first.
  let estrelas = (await state(page)).stars ?? 0;
  for (const [nome, n] of [['150 stars', 150], ['400 stars', 400], ['1,000 stars', 1000]] as const) {
    await (await vista(new RegExp(`^Buy ${nome} for `))).click();
    estrelas += n;
    await expect.poll(async () => (await state(page)).stars).toBe(estrelas);
  }
  await (await vista(/^Buy Tool kit for /)).click();
  await expect
    .poll(() => page.evaluate(() => localStorage.getItem('flutter.tool_hammer')))
    .not.toBeNull();

  // Today's legendary outfit.
  const lendario = await vista(LENDARIO);
  const nomeLendario = (await lendario.getAttribute('aria-label')) ?? (await lendario.textContent()) ?? '';
  await lendario.click();
  await expect(page.getByText(/ is yours!/).first()).toBeVisible();

  // The starter pack (it also removes the ads, so "Remove ads" then shows
  // as already owned: see the steps).
  await inicial.scrollIntoViewIfNeeded();
  await inicial.click();
  await expect(page.getByText(/^Remove ads: already yours/)).toBeVisible({ timeout: 15_000 });
  expect(await page.evaluate(() => localStorage.getItem('flutter.ownedProducts'))).toContain('pacote_inicial');

  // The pass: from the shop to its own screen, where it is bought.
  await (await vista(/^Open the Capi Pass$/)).click();
  const premium = page.getByRole('button', { name: /^Unlock the Pass premium track for / });
  await expect(premium).toBeVisible({ timeout: 15_000 });
  await captura(page, testInfo, '09-passe-premium');
  await premium.click();
  await expect.poll(async () => (await state(page)).passe?.premium).toBe(true);
  await page.getByRole('button', { name: 'Close' }).click();
  console.log(`lendário de hoje: ${nomeLendario}`);
});

test('Remover anúncios e depois o Pacote Inicial, e o Cofrinho com 150 estrelas', async ({ page }) => {
  await relogio(page);
  await ateOMenu(page);
  await abrirLoja(page);
  await page.getByRole('button', { name: /^Buy Remove ads for / }).click();
  await expect(page.getByText(/^Remove ads: already yours/)).toBeVisible({ timeout: 15_000 });
  // The starter pack stays on sale in its 3 days, and still delivers.
  const inicial = page.getByRole('button', { name: /^Buy Starter Pack for / });
  await inicial.scrollIntoViewIfNeeded();
  await inicial.click();
  await expect(inicial).toHaveCount(0, { timeout: 15_000 });
  expect(await page.evaluate(() => localStorage.getItem('flutter.ownedProducts'))).toContain('pacote_inicial');
  await expect.poll(async () => (await state(page)).stars).toBeGreaterThanOrEqual(500);
  await fecharLoja(page);

  // The piggy bank: the new player's 150 first, then again once 150 more
  // stars are earned by playing.
  for (let vez = 0; vez < 2; vez++) {
    if (vez === 1) await page.evaluate(() => (window as any).__bb.earnStars(150));
    await abrirLoja(page);
    const quebrar = page.getByRole('button', { name: /^Break the piggy bank for / });
    await quebrar.scrollIntoViewIfNeeded();
    await expect(quebrar).toBeVisible();
    const antes = (await state(page)).stars!;
    await quebrar.click();
    await expect.poll(async () => (await state(page)).stars).toBe(antes + 150);
    await expect(page.getByRole('button', { name: /^Break the piggy bank for / })).toHaveCount(0);
    await fecharLoja(page);
  }
});

test('os 6 lendários: um por dia, mudando a data do aparelho', async ({ page }, testInfo) => {
  await relogio(page);
  await ateOMenu(page);
  const vistos = new Set<string>();
  for (let dia = 0; dia < 6; dia++) {
    if (dia > 0) {
      await avancarDias(page, 1);
      // Reopening the app on a new day opens the daily gift first (done
      // once; then the shop is just opened again, which also reads the date).
      if (dia === 1) await reabrir(page);
    }
    await abrirLoja(page);
    const b = page.getByRole('button', { name: LENDARIO });
    await b.scrollIntoViewIfNeeded();
    await expect(b).toBeVisible();
    const rotulo = (await b.getAttribute('aria-label')) ?? (await b.textContent()) ?? '';
    const nome = LENDARIO.exec(rotulo)?.[1] ?? rotulo;
    vistos.add(nome);
    await b.click();
    await expect(page.getByText(/ is yours!/).first()).toBeVisible();
    if (dia === 1) await captura(page, testInfo, '11-lendario-outro-dia');
    await fecharLoja(page);
  }
  expect([...vistos].sort()).toEqual([...LENDARIOS].sort());
  // Setting the date back, even before the install, breaks nothing.
  await avancarDias(page, -30);
  await abrirLoja(page);
  await expect(page.getByRole('button', { name: /^Buy Starter Pack for / })).toBeVisible();
  await expect(page.getByText('Limited-time offer: ends in 3 days')).toBeVisible();
  // All six are owned by now: today's shows as "Yours".
  await expect(page.getByText("Today's deals")).toBeVisible();
});

test('oferta de boas-vindas: fase 8 e a data 3 dias à frente', async ({ page }, testInfo) => {
  await relogio(page);
  await ateOMenu(page);
  // As if the reviewer played up to Level 8 (see the measured time in the
  // steps): the level is saved like the game saves it.
  await page.evaluate(() => localStorage.setItem('flutter.level', '8'));
  await reabrir(page);
  await expect(page.getByRole('button', { name: /^Play · Level 8/ })).toBeVisible({ timeout: 30_000 });
  await abrirLoja(page);
  // Still within the starter pack's 3 days: no welcome offer yet.
  await expect(page.getByRole('button', { name: /^Buy Starter Pack for / })).toBeVisible();
  await expect(page.getByRole('button', { name: /^Buy Welcome offer for / })).toHaveCount(0);
  // Stars (or the kit, the piggy bank, the pass) don't take the offer away.
  const estrelas = page.getByRole('button', { name: /^Buy 150 stars for / });
  await estrelas.scrollIntoViewIfNeeded();
  await estrelas.click();
  await expect.poll(async () => (await state(page)).stars).toBeGreaterThanOrEqual(150);
  await fecharLoja(page);

  await avancarDias(page, 3);
  await reabrir(page);
  await abrirLoja(page);
  await expect(page.getByRole('button', { name: /^Buy Starter Pack for / })).toHaveCount(0);
  const oferta = page.getByRole('button', { name: /^Buy Welcome offer for / });
  await expect(oferta).toBeVisible();
  await expect(page.getByText(/^Limited-time offer: ends in 2 days/)).toBeVisible();
  await captura(page, testInfo, '10-oferta-boas-vindas');
  const antes = (await state(page)).stars!;
  await oferta.click();
  await expect.poll(async () => (await state(page)).stars).toBe(antes + 100);
  await expect(oferta).toHaveCount(0);
  // Just once.
  await fecharLoja(page);
  await abrirLoja(page);
  await expect(page.getByRole('button', { name: /^Buy Welcome offer for / })).toHaveCount(0);
});
