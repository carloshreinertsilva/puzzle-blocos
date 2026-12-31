import type { Page } from '@playwright/test';
import { bestMove, state, waitForState, type GameState } from '../tests/helpers';
import type { Gravador } from './gravador';

/** Tabuleiros e jogadas que os clipes (e os vídeos curtos) usam. */

// Um tabuleiro preparado para um combo grande: as duas primeiras peças
// completam o desenho e o quadradão 3x3 limpa 3 linhas e 3 colunas de uma vez.
export const COMBO = {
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
export const JOGADAS_COMBO = [
  { slot: 0, row: 0, col: 0 },
  { slot: 1, row: 5, col: 6 },
  { slot: 2, row: 5, col: 0 },
];

// "Você consegue?": as três primeiras colunas estão cheias até a linha 5 e
// as duas últimas linhas só têm o canto esquerdo vazio. A peça 2x3 (o
// retângulo do meio) no canto fecha 2 linhas e 3 colunas de uma vez.
export const DESAFIO = {
  board: [
    'bbb.b..b',
    'bbbb..b.',
    'bgb..b..',
    'bbb.bb..',
    'bbg..b.b',
    'bbb...b.',
    '...bbbbb',
    '...bbgbb',
  ],
  tray: ['i40', 'r60', 'dot0'],
};
export const RESPOSTA_DESAFIO = { slot: 1, row: 6, col: 0 };

// A coluna da direita vazia nas 4 primeiras linhas, que estão cheias no
// resto: a peça de 4 em pé limpa 4 linhas de uma vez.
export const COLUNA = {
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
  tray: ['i41', 'o20', 'dot0'],
};
export const RESPOSTA_COLUNA = { slot: 0, row: 0, col: 7 };

/** Uma jogada, arrastando a peça como um dedo, e o que vem depois. */
export async function jogar(
  g: Gravador,
  page: Page,
  m: { slot: number; row: number; col: number },
  depoisMs = 650,
  arrastarMs = 520,
) {
  const path = JSON.parse(
    await page.evaluate(([s, r, c]) => (window as any).__bb.dragPath(s, r, c), [m.slot, m.row, m.col]),
  );
  if (!path) throw new Error(`Peça ${m.slot} não existe.`);
  const antes = JSON.stringify((await state(page)).board);
  await g.arrastar(path.from, path.to, arrastarMs);
  await g.ate(async () => {
    const s = await state(page);
    return s.status !== 'playing' || JSON.stringify(s.board) !== antes;
  });
  await g.esperar(depoisMs);
}

/** Jogadas automáticas (as melhores que o robô acha) por até [n] lances. */
export async function jogarSozinho(g: Gravador, page: Page, n: number, depoisMs = 650, arrastarMs = 520) {
  for (let i = 0; i < n; i++) {
    const s = await state(page);
    if (s.status !== 'playing') break;
    const m = bestMove(s);
    if (!m) break;
    await jogar(g, page, m, depoisMs, arrastarMs);
  }
}

/** Fecha os cartões de novidade ("Entendi!") até a partida poder ser jogada. */
export async function fecharApresentacoes(page: Page) {
  for (let i = 0; i < 6; i++) {
    const s = await state(page);
    if (s.screen === 'game' && s.intros!.length === 0 && s.status === 'playing') break;
    const ok = page.getByRole('button', { name: 'Entendi!' });
    if (await ok.isVisible()) await ok.click();
    await page.waitForTimeout(500);
  }
  await waitForState(page, (s) => s.intros!.length === 0 && s.status === 'playing', 'partida pronta');
}

/** O modo Infinito (sem metas, nada termina a partida no meio do combo). */
export async function abrirInfinito(page: Page) {
  await page.getByRole('button', { name: 'Modos' }).click();
  await page.getByRole('button', { name: 'Infinito' }).click();
  await waitForState(page, (s) => s.screen === 'game' && s.kind === 'endless', 'infinito aberto');
  await fecharApresentacoes(page);
  // Espera o letreiro "Modo infinito" sumir.
  await page.waitForTimeout(2200);
}

export const naTela = (page: Page, cond: (s: GameState) => boolean) => async () => cond(await state(page));
