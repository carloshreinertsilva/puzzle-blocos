import { expect, type Page, test } from '@playwright/test';
import { openFresh, snap, state, VETERAN, waitForState } from './helpers';

// O iPhone começa pela Vila do Capi (lib/core/modo_vila.dart). No navegador
// o modo só liga com a ponte de testes e `?vila=1`.

/** Arrasta todas as peças da obra aberta para o lugar delas. */
async function montar(page: Page) {
  const total = (await state(page)).obra!.pieces;
  for (let i = 0; i < total; i++) {
    const path = JSON.parse(await page.evaluate((p) => (window as any).__bb.obraDrag(p), i));
    expect(path, `peça ${i} na bandeja`).not.toBeNull();
    await page.mouse.move(path.from.x, path.from.y);
    await page.mouse.down();
    await page.mouse.move(path.from.x, path.from.y - 20, { steps: 3 });
    await page.mouse.move(path.to.x, path.to.y, { steps: 10 });
    await page.waitForTimeout(60);
    await page.mouse.up();
    await page.waitForTimeout(150);
    await waitForState(page, (x) => x.obra!.placed === i + 1, `peça ${i} encaixada`);
  }
}

/** Constrói o item escolhido no mercado e espera ele cair na ilha. */
async function construir(page: Page, item: string, n: number, guiada = false) {
  await page.getByRole('button', { name: `Construir ${item}` }).click();
  const s = await waitForState(page, (x) => x.screen === 'obra', `obra de ${item}`);
  if (guiada) {
    // A primeira obra é guiada: o Capi já mostra onde vai a peça, sem contar dica.
    expect(s.obra!.hint).not.toBeNull();
    await montar(page);
  } else {
    await page.evaluate(() => (window as any).__bb.win());
  }
  const pronta = await waitForState(page, (x) => x.obra!.solved, 'obra pronta');
  expect(pronta.obra!.hints).toBe(0);
  await page.getByRole('button', { name: 'Construir na vila' }).click();
  await waitForState(page, (x) => x.screen === 'village' && x.villageItems!.length === n, `${item} na vila`);
  await page.waitForTimeout(2600);
}

test('iPhone: jogador novo começa na Vila, monta 3 obras grátis e vai para o tutorial', async ({ page }, testInfo) => {
  test.setTimeout(180_000);
  await openFresh(page, {}, '/?vila=1');
  await waitForState(page, (x) => x.screen === 'village', 'vila primeiro');
  await expect(page.getByText(/Oi, eu sou o Capi! Bora construir a minha vila/)).toBeVisible();
  // Sem volta: a Vila é a primeira tela.
  await expect(page.getByRole('button', { name: 'Voltar' })).toHaveCount(0);
  await snap(page, testInfo, `vila-comeco-${testInfo.project.name}`);

  await construir(page, 'Canteiro de flores', 1, true);
  await construir(page, 'Cerquinha', 2);
  await construir(page, 'Banco da lagoa', 3);
  expect((await state(page)).stars).toBe(0);

  // As próximas custam estrelas: "Jogar" leva ao tutorial e à fase 1.
  await expect(page.getByText(/As próximas obras custam estrelas/)).toBeVisible();
  await snap(page, testInfo, `vila-tres-${testInfo.project.name}`);
  await page.getByRole('button', { name: 'Jogar' }).click();
  await expect(page.getByText(/Eu sou o Capi/)).toBeVisible();
  expect((await state(page)).screen).toBe('game');
});

test('iPhone: quem já joga abre o app e a Vila aparece sobre o menu', async ({ page }) => {
  const d = new Date();
  const hoje = d.getFullYear() * 10000 + (d.getMonth() + 1) * 100 + d.getDate();
  await openFresh(page, { ...VETERAN, giftShown: hoje, level: 4, stars: 10, seen_guia_menu: true }, '/?vila=1');
  await waitForState(page, (x) => x.screen === 'village', 'vila ao abrir');
  // Os itens custam estrelas de novo (nenhum é grátis para quem já joga).
  await expect(page.getByRole('button', { name: /^Canteiro de flores, 18 estrelas/ })).toBeVisible();
  await page.getByRole('button', { name: 'Voltar' }).click();
  await waitForState(page, (x) => x.screen === 'home', 'menu');
  await expect(page.getByRole('button', { name: /^Jogar · Fase 4/ })).toBeVisible();
});

test('Android e navegador: o começo continua pelo tutorial', async ({ page }) => {
  await openFresh(page);
  await expect(page.getByText(/Eu sou o Capi/)).toBeVisible();
  expect((await state(page)).screen).toBe('game');
});
