import { expect, test } from '@playwright/test';
import { openFresh, snap, waitForState } from './helpers';

// A tela do Capi antes da pergunta de rastreamento da Apple. No navegador só
// aparece com a ponte de testes e `?rastreio=1`; a pergunta em si é do iOS.
test('a tela do Capi explica o rastreamento e "Continuar" volta ao jogo', async ({ page }, testInfo) => {
  await openFresh(page, {}, '/?vila=1&rastreio=1');
  await waitForState(page, (x) => x.screen === 'village', 'vila');
  await expect(page.getByText(/os anúncios ajudam a nossa equipe/)).toBeVisible();
  await page.waitForTimeout(500);
  await snap(page, testInfo, `rastreamento-${testInfo.project.name}`);
  await page.getByRole('button', { name: 'Continuar' }).click();
  await expect(page.getByText(/os anúncios ajudam a nossa equipe/)).toHaveCount(0);
  await expect(page.getByRole('button', { name: 'Construir Canteiro de flores' })).toBeVisible();
});
