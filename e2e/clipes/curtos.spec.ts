import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { test, type Page } from '@playwright/test';
import { loadScenario, openApp, state } from '../tests/helpers';
import { abrirInfinito, COLUNA, COMBO, JOGADAS_COMBO, jogar } from './cenas';
import { FPS, Gravador } from './gravador';
import { montar, type Ponto, type Roteiro } from './montagem';

/**
 * Vídeos curtos (7 a 14 s): o Capi desafia no primeiro quadro, a resposta
 * vem rápido e o convite fecha. `npm run curtos` grava e monta todos.
 * Para mexer só nos textos, sem regravar o jogo: MONTAR=1 npm run curtos.
 */
test.setTimeout(20 * 60_000);

const SAIDA = join(__dirname, 'saida');
const TAGS = '#capivara #jogodecapivara #capiblocks #jogosmobile';

// Narração: VOZ=nome usa os arquivos nome-1.wav, nome-2.wav… de clipes/voz.
const VOZ = process.env.VOZ || undefined;

type Cena = { total: number; marcas: Record<string, number>; pontos: Ponto[] };
type Curto = {
  tabuleiro: { board: string[]; tray: (string | null)[] };
  /** Letras no tabuleiro (linha e coluna do meio de cada lugar), e não nas peças. */
  lugares?: { linha: number; coluna: number }[];
  cena: (g: Gravador, page: Page, marcar: (nome: string) => void) => Promise<void>;
  roteiro: (m: Record<string, number>, c: Cena) => Roteiro;
  post: string;
};

// Dois filhotes em linhas vizinhas, às duas faltam as 3 últimas casas: só o
// retângulo 2x3 salva os dois de uma vez.
const FILHOTES = {
  board: [
    '..b...b.',
    '.bb..b..',
    'b....b..',
    '.b.b....',
    'bpbbb...',
    'bbbpb...',
    '..b...b.',
    '.bb..b..',
  ],
  tray: ['o20', 'i30', 'r60'],
};

// Uma peça só e três lugares onde ela cabe: no canto de baixo ela fecha 2
// linhas e 3 colunas.
const LUGARES = {
  board: [
    'bbb.....',
    'bbb.....',
    'bgbb..b.',
    'bbb.b..b',
    'bbg.....',
    'bbb.....',
    '...bbbbb',
    '...bbgbb',
  ],
  tray: [null, 'r60', null],
};

const CURTOS: Record<string, Curto> = {
  'curto-1-qual-peca': {
    // A peça A quase resolve (3 linhas); só a B limpa as 4.
    tabuleiro: { ...COLUNA, tray: ['i31', 'i41', 'o20'] },
    cena: async (g, page, marcar) => {
      await g.esperar(3500);
      marcar('pega');
      await jogar(g, page, { slot: 1, row: 0, col: 7 }, 0, 480);
      marcar('limpa');
      await g.esperar(1700);
    },
    roteiro: (m, c) => ({
      falas: [
        { de: 0, texto: 'Qual peça limpa|<b>4 linhas?</b>', pose: 'aponta' },
        { de: 1.7, texto: 'A, B ou C?', pose: 'preocupado' },
        { de: m.limpa, texto: 'Era a <b>B!</b>|Acertou?', pose: 'comemora' },
      ],
      contagem: { de: 1.7, passo: 0.6 },
      letras: { ate: m.pega, pontos: c.pontos },
      sons: [
        ...[1.7, 2.3, 2.9].map((em) => ({ em, arquivo: 'click.wav' })),
        { em: m.pega, arquivo: 'pick.wav' },
        { em: m.limpa, arquivo: 'clear4.wav' },
        { em: m.limpa + 0.25, arquivo: 'praise4.wav' },
      ],
      musica: 'fases',
      fim: { convite: 'Vem jogar <b>grátis!</b>', dura: 1.8 },
    }),
    post: `A, B ou C? 🤔🦫 Comenta a sua resposta ANTES do zero! O jogo da capivara é grátis no Android: link na bio. ${TAGS} #desafio`,
  },
  'curto-2-salve-os-filhotes': {
    tabuleiro: FILHOTES,
    cena: async (g, page, marcar) => {
      await g.esperar(3300);
      marcar('pega');
      await jogar(g, page, { slot: 2, row: 4, col: 5 }, 0, 480);
      marcar('limpa');
      await g.esperar(1800);
    },
    roteiro: (m, c) => ({
      falas: [
        { de: 0, texto: 'Salve os <b>2 filhotes</b>|com 1 peça só!', pose: 'preocupado' },
        { de: 1.5, texto: 'Rápido!|Qual é?', pose: 'aponta' },
        { de: m.limpa, texto: '<b>Salvou os dois!</b>|Você achou?', pose: 'comemora' },
      ],
      contagem: { de: 1.5, passo: 0.6 },
      letras: { ate: m.pega, pontos: c.pontos },
      sons: [
        ...[1.5, 2.1, 2.7].map((em) => ({ em, arquivo: 'click.wav' })),
        { em: m.pega, arquivo: 'pick.wav' },
        { em: m.limpa, arquivo: 'clear2.wav' },
        { em: m.limpa + 0.25, arquivo: 'praise3.wav' },
      ],
      musica: 'menu',
      fim: { convite: 'Salve <b>mais filhotes!</b>', dura: 1.8 },
    }),
    post: `Você salvou os 2 filhotes a tempo? 🦫💛 Conta aí qual peça escolheu! Grátis no Android: link na bio. ${TAGS} #filhotes`,
  },
  'curto-3-te-desafio': {
    tabuleiro: COMBO,
    cena: async (g, page, marcar) => {
      await g.esperar(1500);
      for (const [i, j] of JOGADAS_COMBO.entries()) {
        marcar(`pega${i}`);
        await jogar(g, page, j, 0, 380);
        marcar(`solta${i}`);
        await g.esperar(i < 2 ? 420 : 2000);
      }
    },
    roteiro: (m) => ({
      falas: [
        { de: 0, texto: 'Te desafio a fazer|<b>esse combo!</b>', pose: 'aponta' },
        { de: m.pega2, texto: 'Olha a|<b>última peça…</b>', pose: 'preocupado' },
        { de: m.solta2, texto: '<b>6 de uma vez!</b>|Faz melhor?', pose: 'comemora' },
      ],
      sons: [
        ...[0, 1, 2].map((i) => ({ em: m[`pega${i}`], arquivo: 'pick.wav' })),
        ...[0, 1].map((i) => ({ em: m[`solta${i}`], arquivo: 'place.wav' })),
        { em: m.solta2, arquivo: 'clear5.wav' },
        { em: m.solta2 + 0.25, arquivo: 'praise4.wav' },
      ],
      musica: 'blitz',
      fim: { convite: 'Chama um amigo|pro <b>Duelo!</b>', dura: 1.8 },
    }),
    post: `Marca quem consegue fazer esse combo 👇🧩🦫 E chama pro Duelo! Grátis no Android: link na bio. ${TAGS} #combo`,
  },
  'curto-4-bom-dia': {
    tabuleiro: LUGARES,
    lugares: [
      { linha: 1, coluna: 5.5 },
      { linha: 7, coluna: 1.5 },
      { linha: 5, coluna: 5.5 },
    ],
    cena: async (g, page, marcar) => {
      // Tempo de sobra para achar os três lugares e responder.
      await g.esperar(8200);
      marcar('pega');
      await jogar(g, page, { slot: 1, row: 6, col: 0 }, 0, 480);
      marcar('limpa');
      await g.esperar(2300);
    },
    roteiro: (m, c) => ({
      falas: [
        { de: 0, texto: 'Bom dia! Onde|<b>limpa mais?</b>', pose: 'feliz' },
        { de: 2.6, texto: 'A, B ou C?', pose: 'aponta' },
        { de: m.limpa, texto: 'Era no <b>B!</b>|Acertou?', pose: 'comemora' },
      ],
      contagem: { de: 5, passo: 1 },
      letras: { ate: m.pega, pontos: c.pontos },
      sons: [
        ...[5, 6, 7].map((em) => ({ em, arquivo: 'click.wav' })),
        { em: m.pega, arquivo: 'pick.wav' },
        { em: m.limpa, arquivo: 'clear5.wav' },
        { em: m.limpa + 0.25, arquivo: 'praise4.wav' },
      ],
      musica: 'menu',
      voz: VOZ && [
        { em: 0.1, arquivo: `${VOZ}-1.wav` },
        { em: 2.75, arquivo: `${VOZ}-2.wav` },
        { em: m.limpa + 0.4, arquivo: `${VOZ}-3.wav` },
        { em: c.total / FPS + 0.3, arquivo: `${VOZ}-4.wav` },
      ],
      fim: { convite: 'Bom sábado|com o <b>Capi!</b>', dura: 2.8 },
    }),
    post: `Bom dia! ☕🦫 Onde você encaixa a peça: A, B ou C? Responde aí antes do zero! Grátis no Android: link na bio. ${TAGS} #desafio`,
  },
};

for (const [nome, c] of Object.entries(CURTOS)) {
  test(nome, async ({ page }) => {
    const arq = join(SAIDA, `.cena-${nome}.json`);
    const g = new Gravador(page, nome, SAIDA, { largura: 1080, altura: 1920, semLojas: true, semAbertura: true });
    if (!process.env.MONTAR || !existsSync(arq)) {
      await Gravador.prepararRelogio(page);
      await openApp(page, { level: 30 });
      await abrirInfinito(page);
      await loadScenario(page, c.tabuleiro);
      // O letreiro "Modo infinito" some antes de o vídeo começar.
      await page.clock.runFor(4000);
      await page.waitForTimeout(400);
      // As letras ficam logo acima de cada peça.
      const geo = (await state(page)).geometry!;
      const pontos: Ponto[] =
        c.lugares?.map((l) => ({
          x: geo.board.left + l.coluna * geo.board.cell,
          y: geo.board.top + l.linha * geo.board.cell,
          // O contorno da peça (retângulo de 3 por 2 casas).
          w: 3 * geo.board.cell,
          h: 2 * geo.board.cell,
        })) ?? geo.slots.map((s) => ({ x: s.x + s.w / 2, y: s.y - 6 }));
      const marcas: Record<string, number> = {};
      await g.comecar();
      await c.cena(g, page, (n) => (marcas[n] = g.agora / FPS));
      writeFileSync(arq, JSON.stringify({ total: g.agora, marcas, pontos }));
    }
    const cena: Cena = JSON.parse(readFileSync(arq, 'utf-8'));
    const saida = join(SAIDA, `${nome}.mp4`);
    const r = await montar({
      quadros: g.quadros, total: cena.total, fps: FPS, roteiro: c.roteiro(cena.marcas, cena), saida,
    });
    writeFileSync(saida.replace('.mp4', '.txt'), `${c.post}\n`);
    console.log(`${saida}: ${r.segundos.toFixed(1)} s, ${r.mb.toFixed(1)} MB`, JSON.stringify(r.cor), JSON.stringify(cena));
  });
}
