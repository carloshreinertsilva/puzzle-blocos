import { test } from '@playwright/test';
import { VETERAN, openFresh, playMove, state } from './helpers';

/**
 * Medição para o passo a passo da Apple (não roda no CI): quantas jogadas e
 * estrelas da fase 1 até a fase 8, com o robô guloso dos testes (mais fraco
 * que uma pessoa), e quanto o Cofrinho guarda nesse caminho:
 *   MEDIR=1 npx playwright test revisao_apple_medir --project=iphone-pro-max
 */
test('medição: da fase 1 à fase 8, jogadas e estrelas no Cofrinho', async ({ page }) => {
  test.skip(!process.env.MEDIR, 'só com MEDIR=1');
  test.setTimeout(3_600_000);
  await page.goto('/');
  await page.waitForFunction(() => (window as any).__bb !== undefined, null, { timeout: 30_000 });
  await page.getByRole('button', { name: 'Pular tutorial' }).click();
  await page.getByRole('button', { name: 'Bora!' }).click();
  await page.getByRole('button', { name: 'Pular', exact: true }).click();
  const inicio = Date.now();
  let jogadas = 0;
  let partidas = 0;
  const linhas: string[] = [];
  for (;;) {
    const s = await state(page);
    if (s.screen === 'home') {
      for (const nome of ['Bora!', 'Fechar', 'Agora não', 'Entendi!']) {
        const b = page.getByRole('button', { name: nome, exact: true });
        if (await b.isVisible()) await b.click();
      }
      const pegar = page.getByRole('button', { name: /^Pegar o presente do dia/ });
      if (await pegar.isVisible()) await pegar.click();
      const jogar = page.getByRole('button', { name: /^Jogar · Fase/ });
      if (await jogar.isVisible()) await jogar.click();
      await page.waitForTimeout(500);
      continue;
    }
    if (s.level! >= 8 && s.status === 'playing') break;
    const entendi = page.getByRole('button', { name: 'Entendi!' });
    if (await entendi.isVisible()) {
      await entendi.click();
      continue;
    }
    if (s.status === 'playing' && !s.paused && !s.showOutcome) {
      if (await playMove(page).catch(() => false)) jogadas++;
      else await page.waitForTimeout(300);
      continue;
    }
    if (s.status === 'lost' && s.showOutcome) {
      partidas++;
      const de = page.getByRole('button', { name: 'Jogar de novo' });
      if (await de.isVisible()) await de.click();
      await page.waitForTimeout(800);
      continue;
    }
    if (s.status === 'won' && s.showOutcome) {
      partidas++;
      const cofrinho = (await page.evaluate(() => localStorage.getItem('flutter.cofrinho'))) ?? '0';
      linhas.push(`fase ${s.level}: ${jogadas} jogadas até aqui, +${s.starsGained} estrelas, cofrinho ${cofrinho}`);
      const prox = page.getByRole('button', { name: 'Próxima fase' });
      if (await prox.isVisible()) await prox.click();
      await page.waitForTimeout(800);
      continue;
    }
    await page.waitForTimeout(300);
  }
  const min = ((Date.now() - inicio) / 60_000).toFixed(1);
  console.log([...linhas, `total: ${jogadas} jogadas, ${partidas} partidas, ${min} min no robô`].join('\n'));
});

/**
 * Capturas do menu (não roda no CI), na fase 1 e na fase 15, para conferir os
 * cartões tingidos:
 *   CARTOES=<pasta> npx playwright test revisao_apple_medir -g cartões \
 *     --project=iphone-pro-max --project=android-pequeno
 */
test('capturas: cartões do menu na fase 1 e na 15', async ({ page }, testInfo) => {
  const pasta = process.env.CARTOES;
  test.skip(!pasta, 'só com CARTOES=<pasta>');
  for (const level of [1, 15]) {
    const d = new Date();
    const giftShown = d.getFullYear() * 10000 + (d.getMonth() + 1) * 100 + d.getDate();
    await openFresh(page, { ...VETERAN, giftShown, level, stars: level * 12 });
    await page.waitForTimeout(2000);
    for (let i = 0; i < 8; i++) {
      const bora = page.getByRole('button', { name: 'Bora!' });
      if (!(await bora.isVisible())) break;
      await bora.click();
      await page.waitForTimeout(600);
    }
    await page.waitForTimeout(1500);
    await page.screenshot({ path: `${pasta}/menu-fase-${level}-${testInfo.project.name}.png` });
  }
});
