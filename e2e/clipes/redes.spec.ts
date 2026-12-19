import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { test, type Page } from '@playwright/test';
import { bestMove, loadScenario, openApp, state, waitForState } from '../tests/helpers';
import { Gravador } from './gravador';

/**
 * Cenas brutas do jogo para os memes e desafios das redes (sem logo e sem
 * cartão final): a montagem com o texto e o Capi é feita depois por
 * tool/redes/montar.py. Rodar:
 *   npx playwright test -c playwright.clipes.config.ts redes.spec.ts
 * As cenas ficam em REDES_SAIDA (padrão: e2e/clipes/saida/redes/).
 */

test.setTimeout(20 * 60_000);
test.beforeEach(async ({ page }) => Gravador.prepararRelogio(page));

const SAIDA = process.env.REDES_SAIDA ?? join(__dirname, 'saida', 'redes');
mkdirSync(SAIDA, { recursive: true });

// "A, B ou C?": três buracos 3x3 para o quadradão. A e C limpam 2 linhas;
// B limpa 2 linhas e 2 colunas (4 de uma vez).
const ABC = {
  board: [
    '...bbbbb',
    '...bgb.b',
    '...bbbbb',
    'bbbb...b',
    'bgbb...b',
    '........',
    '...bbbbb',
    '...bbgbb',
  ],
  tray: ['dot0', 'o30', 'i20'],
};
const ABC_CASAS = { A: { row: 0, col: 0 }, B: { row: 3, col: 4 }, C: { row: 5, col: 0 } };

// "Só preciso de uma peça reta": a coluna da direita pede a peça de 4 em pé,
// e a bandeja só tem peças em L.
const RETA = {
  board: [
    'bbbbbbb.',
    'bbgbbbb.',
    'bbbbbgb.',
    'bgbbbbb.',
    'b..b..b.',
    '..b...b.',
    '.b...b..',
    'b....b..',
  ],
  tray: ['l40', 'l45', 'l46'],
};

// O combo grande (o mesmo dos clipes): 3 linhas e 3 colunas de uma vez.
const COMBO = {
  board: [
    '.bb.b..b',
    '.bbb..b.',
    '.bb..g..',
    'bgb.b..b',
    'bbbb.b..',
    '...bbb..',
    '...bgb..',
    '...bbgbb',
  ],
  tray: ['i31', 'o20', 'o30'],
};
const JOGADAS_COMBO = [
  { slot: 0, row: 0, col: 0 },
  { slot: 1, row: 5, col: 6 },
  { slot: 2, row: 5, col: 0 },
];

async function jogar(g: Gravador, page: Page, m: { slot: number; row: number; col: number }, depoisMs = 650, arrastarMs = 520) {
  const path = JSON.parse(
    await page.evaluate(([s, r, c]) => (window as any).__bb.dragPath(s, r, c), [m.slot, m.row, m.col]),
  );
  if (!path) throw new Error(`Peça ${m.slot} não cabe em ${m.row},${m.col}.`);
  const antes = JSON.stringify((await state(page)).board);
  await g.arrastar(path.from, path.to, arrastarMs);
  await g.ate(async () => {
    const s = await state(page);
    return s.status !== 'playing' || JSON.stringify(s.board) !== antes;
  });
  await g.esperar(depoisMs);
}

async function jogarSozinho(g: Gravador, page: Page, n: number, depoisMs = 650) {
  for (let i = 0; i < n; i++) {
    const s = await state(page);
    if (s.status !== 'playing') break;
    const m = bestMove(s);
    if (!m) break;
    await jogar(g, page, m, depoisMs);
  }
}

async function abrirInfinito(page: Page) {
  await page.getByRole('button', { name: 'Modos' }).click();
  await page.getByRole('button', { name: 'Infinito' }).click();
  await waitForState(page, (s) => s.screen === 'game' && s.kind === 'endless', 'infinito aberto');
  for (let i = 0; i < 6; i++) {
    const s = await state(page);
    if (s.intros!.length === 0 && s.status === 'playing') break;
    const ok = page.getByRole('button', { name: 'Entendi!' });
    if (await ok.isVisible()) await ok.click();
    await page.waitForTimeout(500);
  }
  await page.waitForTimeout(2200);
}

async function cena(page: Page, nome: string, corpo: (g: Gravador) => Promise<void>) {
  const g = new Gravador(page, nome, SAIDA, { largura: 1080, altura: 1920, semLojas: true, semMarca: true });
  await g.comecar();
  await corpo(g);
  console.log(`Cena: ${await g.terminar(undefined, 0)}`);
}

/** Onde fica, na tela (px do vídeo), o meio de cada casa de destino da peça. */
async function casas(page: Page, slot: number, alvos: Record<string, { row: number; col: number }>) {
  const out: Record<string, { x: number; y: number }> = {};
  for (const [k, a] of Object.entries(alvos)) {
    const p = JSON.parse(await page.evaluate(([s, r, c]) => (window as any).__bb.dragPath(s, r, c), [slot, a.row, a.col]));
    out[k] = { x: Math.round(p.to.x * 3), y: Math.round(p.to.y * 3) };
  }
  return out;
}

test('abc', async ({ page }) => {
  await openApp(page, { level: 30 });
  await abrirInfinito(page);
  await loadScenario(page, ABC);
  await page.waitForTimeout(400);
  writeFileSync(join(SAIDA, 'abc.json'), JSON.stringify(await casas(page, 1, ABC_CASAS)));
  await cena(page, 'abc-pergunta', async (g) => g.esperar(6000));
  await cena(page, 'abc-resposta', async (g) => {
    await g.esperar(700);
    await jogar(g, page, { slot: 1, ...ABC_CASAS.B }, 2600, 700);
  });
});

test('reta', async ({ page }) => {
  await openApp(page, { level: 30 });
  await abrirInfinito(page);
  await loadScenario(page, RETA);
  await page.waitForTimeout(400);
  await cena(page, 'reta', async (g) => g.esperar(6000));
});

test('combo-limpo', async ({ page }) => {
  await openApp(page, { level: 30 });
  await abrirInfinito(page);
  await loadScenario(page, COMBO);
  await page.waitForTimeout(400);
  await cena(page, 'combo-limpo', async (g) => {
    await g.esperar(300);
    for (const m of JOGADAS_COMBO) await jogar(g, page, m, 900);
    await g.esperar(800);
  });
});

test('jogando', async ({ page }) => {
  await openApp(page, { level: 30 });
  await abrirInfinito(page);
  await cena(page, 'jogando', async (g) => {
    await g.esperar(300);
    await jogarSozinho(g, page, 10, 450);
  });
});
