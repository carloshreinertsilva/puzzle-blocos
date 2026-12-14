import { expect, test } from '@playwright/test';
import { overlap, snap } from './helpers';

// The page's loading screen (web/index.html) picks its art by the date, on
// the same days as the app (lib/core/cenario.dart).

const dias = [
  { dia: '2026-11-30', natal: false },
  { dia: '2026-12-01', natal: true },
  { dia: '2026-12-25', natal: true },
  { dia: '2027-01-06', natal: true },
  { dia: '2027-01-07', natal: false },
];

for (const { dia, natal } of dias) {
  test(`abertura em ${dia}: ${natal ? 'de Natal' : 'a de sempre'}`, async ({ page }, testInfo) => {
    const pedidas = new Set<string>();
    page.on('request', (r) => {
      const arte = r.url().match(/abertura\w*\.webp/);
      if (arte) pedidas.add(arte[0]);
    });
    // Without the game, the loading screen stays up.
    await page.route('**/flutter_bootstrap.js', (r) => r.abort());
    await page.clock.setFixedTime(new Date(`${dia}T12:00:00`));
    await page.goto('/');
    const fundo = await page.locator('#splash .arte').evaluate((e) => getComputedStyle(e).backgroundImage);
    const arte = natal ? 'abertura_natal.webp' : 'abertura.webp';
    expect(fundo).toContain(`/${arte}`);
    // Only the art of the day is downloaded.
    expect([...pedidas]).toEqual([arte]);
    const titulo = (await page.locator('#splash .title').boundingBox())!;
    const barra = (await page.locator('#splash .carga').boundingBox())!;
    expect(overlap(titulo, barra)).toBe(false);
    if (dia === '2026-12-25') await snap(page, testInfo, `abertura-natal-${testInfo.project.name}`);
  });
}
