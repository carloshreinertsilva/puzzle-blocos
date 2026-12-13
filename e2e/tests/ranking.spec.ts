import { expect, test, type Page } from '@playwright/test';
import { digitar, openApp, snap, state } from './helpers';

// Nos testes o ranking fica na memória, com três rivais em cada placar
// (lib/testing/test_bridge.dart); nos celulares ele fica no Firebase.

async function abrirRanking(page: Page) {
  await page.getByRole('button', { name: /^Ranking/ }).click();
  await expect(page.getByRole('button', { name: 'Ranking: Torre do Capi' })).toBeVisible({ timeout: 30_000 });
}

/** Uma linha da lista: as dos outros jogadores são um grupo (com o botão de
 * denunciar dentro); a do próprio jogador é só o texto. */
const linha = (page: Page, texto: string) =>
  page.getByRole('group', { name: texto, exact: true }).or(page.getByText(texto, { exact: true })).first();

async function digitarNome(page: Page, nome: string) {
  await digitar(page.getByRole('textbox', { name: 'Nome no ranking' }), nome);
  await page.getByRole('button', { name: 'Salvar meu nome no ranking' }).click();
}

test.describe('Ranking do jogo', () => {
  test('escolhe o nome (com filtro), entra nas listas e vê a própria posição', async ({ page }, testInfo) => {
    await openApp(page, { level: 21, towerBestHeight: 30, bestScore: 4000 });
    await abrirRanking(page);

    // O nome automático pode ser trocado; palavrão e nome curto não passam.
    await page.getByRole('button', { name: 'Escolher meu nome no ranking' }).click();
    await expect(page.getByText('Seu nome no ranking')).toBeVisible();
    await digitarNome(page, 'M3rd4');
    await expect(page.getByText('Esse nome não pode. Escolha outro, por favor.').first()).toBeVisible();
    await digitarNome(page, 'Zé');
    await expect(page.getByText('O nome precisa de pelo menos 3 letras.').first()).toBeVisible();
    await digitarNome(page, 'Carlos');
    await expect(page.getByText('Seu nome no ranking')).toHaveCount(0);
    await expect(page.getByRole('button', { name: 'Escolher meu nome no ranking' })).toHaveCount(0);

    // O recorde de sempre (30 andares) fica atrás só da Bia (40).
    await page.getByRole('button', { name: 'Sempre' }).click();
    await expect(linha(page, '1º lugar: Bia Blocos, 40 andares')).toBeVisible();
    await expect(linha(page, '2º lugar: Carlos, 30 andares')).toBeVisible();
    await expect(linha(page, '2º lugar: Você, 30 andares')).toBeVisible();
    await snap(page, testInfo, `ranking-${testInfo.project.name}`);
    const s = await state(page);
    expect(s.ranking!.nome).toBe('Carlos');
    expect(s.ranking!.linhas).toMatchObject({ torre_geral: 30, infinito_geral: 4000, fases_geral: 20 });

    // Outro placar, e a semana (em que ainda não jogou).
    await page.getByRole('button', { name: 'Ranking: Fases' }).click();
    await expect(linha(page, '2º lugar: Zeca, 48 fases')).toBeVisible();
    await expect(linha(page, '4º lugar: Você, 20 fases')).toBeVisible();
    await page.getByRole('button', { name: 'Esta semana' }).click();
    await expect(page.getByText('Jogue esta semana para entrar na lista!')).toBeVisible();

    await page.getByRole('button', { name: 'Voltar' }).click();
    await expect(page.getByRole('button', { name: /^Jogar · Fase/ })).toBeVisible();
  });

  test('denunciar um nome tira a linha da lista', async ({ page }) => {
    await openApp(page, { level: 21, rankingNome: JSON.stringify('Carlos') });
    await abrirRanking(page);
    await page.getByRole('button', { name: 'Sempre' }).click();
    await expect(linha(page, '2º lugar: Zeca, 24 andares')).toBeVisible();
    await page.getByRole('button', { name: 'Denunciar o nome Zeca' }).click();
    await page.getByRole('button', { name: 'Denunciar', exact: true }).click();
    await expect(page.getByRole('group', { name: /Zeca/ })).toHaveCount(0);
    await expect(linha(page, '2º lugar: Lia_22, 12 andares')).toBeVisible();
    expect((await state(page)).ranking!.denuncias).toBe(1);
  });

  test('sem escolher nome, o jogador entra nas listas com um automático', async ({ page }) => {
    await openApp(page, { level: 21, towerBestHeight: 30, bestScore: 4000 });
    await expect
      .poll(async () => (await state(page)).ranking!.linhas)
      .toMatchObject({ torre_geral: 30, infinito_geral: 4000, fases_geral: 20 });
    const s = await state(page);
    expect(s.ranking!.nome).toMatch(/^Capi \d{4}$/);
    expect(s.ranking!.nomes).toEqual([s.ranking!.nome]);
  });
});
