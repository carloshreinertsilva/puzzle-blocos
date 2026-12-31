import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { chromium } from '@playwright/test';
import { montarMp4 } from './mp4';

/**
 * Montagem dos vídeos curtos (7 a 14 s): o jogo no meio da tela, longe dos
 * botões do TikTok e do Instagram, e o Capi no alto fazendo um desafio desde
 * o primeiro quadro. O Chrome instalado desenha, mistura os sons do jogo e
 * codifica (H.264 + AAC): não precisa do ffmpeg.
 */
export type Pose = 'aponta' | 'preocupado' | 'comemora' | 'feliz' | 'triste';
/** Lugar de uma letra; com [w] e [h], mostra também o contorno da peça. */
export type Ponto = { x: number; y: number; w?: number; h?: number };
export type Roteiro = {
  /** Falas do Capi, em segundos ("|" quebra a linha, <b>destaque</b>). */
  falas: { de: number; texto: string; pose: Pose }[];
  /** Contagem 3-2-1: quando começa e quanto dura cada número. */
  contagem?: { de: number; passo: number };
  /** Letras A, B, C sobre as peças (posições na tela do jogo), até [ate]. */
  letras?: { ate: number; pontos: Ponto[] };
  /** Sons do jogo (assets/audio). */
  sons: { em: number; arquivo: string; volume?: number }[];
  /** Narração (e2e/clipes/voz). Com ela, os sons do jogo ficam mais baixos. */
  voz?: { em: number; arquivo: string }[];
  /** Música de fundo (assets/audio/musica; a licença permite, veja CREDITOS.md). */
  musica: 'menu' | 'fases' | 'blitz';
  /** Cartão final: convite e duração. */
  fim: { convite: string; dura: number };
};

const RAIZ = join(__dirname, '..', '..');

export async function montar(o: { quadros: string; total: number; fps: number; roteiro: Roteiro; saida: string }) {
  const navegador = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    const page = await navegador.newPage();
    const tipos: Record<string, string> = {
      jpg: 'image/jpeg', png: 'image/png', webp: 'image/webp', wav: 'audio/wav', mp3: 'audio/mpeg', ttf: 'font/ttf',
    };
    // Um endereço local só desta página: os arquivos saem direto do disco.
    await page.route('**/*', (r) => {
      const c = decodeURIComponent(new URL(r.request().url()).pathname);
      if (c === '/') return r.fulfill({ contentType: 'text/html', body: '<!doctype html><title>montagem</title>' });
      const arq = c.startsWith('/q/') ? join(o.quadros, c.slice(3)) : join(RAIZ, c.slice(1));
      try {
        return r.fulfill({ contentType: tipos[arq.split('.').pop()!] ?? '', body: readFileSync(arq) });
      } catch {
        return r.fulfill({ status: 404, body: '' });
      }
    });
    await page.goto('http://localhost:8799/');
    const r: any = await page.evaluate(`(${DESENHO})(${JSON.stringify({ ...o, saida: '' })})`);
    const b = (s: string) => Buffer.from(s, 'base64');
    const mp4 = montarMp4({
      largura: 1080, altura: 1920, fps: o.fps,
      video: { dados: b(r.v), tamanhos: r.vt, chaves: r.vk, config: b(r.vc) },
      som: { dados: b(r.s), tamanhos: r.st, config: b(r.sc), taxa: 48000 },
    });
    writeFileSync(o.saida, mp4);
    return { segundos: r.vt.length / o.fps, cor: r.cor, mb: mp4.length / 1e6 };
  } finally {
    await navegador.close();
  }
}

/** Roda na página do Chrome. */
const DESENHO = String.raw`async (o) => {
  const { roteiro: R, fps, total } = o;
  const L = 1080, A = 1920;
  const img = async (u) => createImageBitmap(await (await fetch(u)).blob());
  const fonte = new FontFace('Lilita One', 'url(/assets/fonts/LilitaOne-Regular.ttf)');
  document.fonts.add(await fonte.load());
  const poses = {};
  for (const p of ['aponta', 'preocupado', 'comemora', 'feliz', 'triste'])
    poses[p] = await img('/assets/capi/poses/' + p + '_caramelo.webp');
  const icone = await img('/e2e/clipes/marca/icone.png');
  const selo = await img('/e2e/clipes/marca/google-play.png');
  const tela = new OffscreenCanvas(L, A);
  const g = tela.getContext('2d', { willReadFrequently: true });
  const entre = (v) => Math.max(0, Math.min(1, v));
  // Entra crescendo, passa um pouco do tamanho e assenta.
  const pulo = (t) => t <= 0 ? 0 : t < 0.16 ? 0.6 + 0.48 * (t / 0.16) : t < 0.28 ? 1.08 - 0.08 * ((t - 0.16) / 0.12) : 1;

  // O pedaço do jogo que aparece (tabuleiro e peças) e onde ele fica.
  const CORTE = { y: 112, h: 528 }, ESC = 0.8 * 3, GX = (L - 360 * ESC) / 2, GY = 408;
  const pt = (p) => ({ x: GX + p.x * ESC, y: GY + (p.y - CORTE.y) * ESC });

  const partes = (linha) => linha.split(/(<b>.*?<\/b>)/).filter(Boolean)
    .map((s) => s.startsWith('<b>') ? { s: s.slice(3, -4), b: 1 } : { s, b: 0 });
  const medir = (linha) => partes(linha).reduce((a, p) => a + g.measureText(p.s).width, 0);
  const escrever = (texto, cx, cy, tam, larg, cor, forte, contorno) => {
    const linhas = texto.split('|');
    g.textBaseline = 'middle'; g.textAlign = 'left'; g.lineJoin = 'round';
    for (;;) {
      g.font = tam + "px 'Lilita One'";
      if (tam < 30 || Math.max(...linhas.map(medir)) <= larg) break;
      tam -= 2;
    }
    linhas.forEach((l, i) => {
      let x = cx - medir(l) / 2;
      const y = cy + (i - (linhas.length - 1) / 2) * tam * 1.08;
      for (const p of partes(l)) {
        if (contorno) { g.lineWidth = tam * 0.2; g.strokeStyle = contorno; g.strokeText(p.s, x, y); }
        g.fillStyle = p.b ? forte : cor;
        g.fillText(p.s, x, y);
        x += g.measureText(p.s).width;
      }
    });
  };
  const ret = (x, y, w, h, r) => { g.beginPath(); g.roundRect(x, y, w, h, r); };

  const quadrosFim = Math.round(R.fim.dura * fps), N = total + quadrosFim, tFim = total / fps;
  const desenhar = (t, jogo) => {
    const fundo = g.createLinearGradient(0, 0, 0, A);
    fundo.addColorStop(0, '#1d2356'); fundo.addColorStop(1, '#321350');
    g.fillStyle = fundo; g.fillRect(0, 0, L, A);
    g.save();
    ret(GX, GY, 360 * ESC, CORTE.h * ESC, 40); g.clip();
    g.drawImage(jogo, 0, CORTE.y * 3, 1080, CORTE.h * 3, GX, GY, 360 * ESC, CORTE.h * ESC);
    g.restore();

    // Letras sobre as peças: dá para responder nos comentários.
    if (R.letras && t < R.letras.ate) R.letras.pontos.forEach((p, i) => {
      const q = pt(p), e = pulo(t + 0.3 - i * 0.05) * entre((R.letras.ate - t) / 0.12);
      g.save(); g.translate(q.x, q.y); g.scale(e, e);
      if (p.w) {
        const w = p.w * ESC - 12, h = p.h * ESC - 12;
        g.fillStyle = 'rgba(255,201,77,.22)'; g.strokeStyle = '#ffc94d'; g.lineWidth = 7;
        g.setLineDash([26, 16]); ret(-w / 2, -h / 2, w, h, 18); g.fill(); g.stroke(); g.setLineDash([]);
      }
      g.fillStyle = '#ffc94d'; g.strokeStyle = '#14163a'; g.lineWidth = 8;
      g.beginPath(); g.arc(0, 0, 40, 0, 7); g.fill(); g.stroke();
      escrever('ABC'[i], 0, 3, 52, 99, '#14163a', '#14163a');
      g.restore();
    });

    // O Capi e o balão. A primeira fala já está inteira no quadro 0.
    let f = R.falas[0];
    for (const x of R.falas) if (t >= x.de) f = x;
    const e = f === R.falas[0] ? 1 + 0.05 * Math.max(0, Math.sin(entre(t / 0.3) * Math.PI)) : pulo(Math.max(t - f.de, 0.01));
    const capi = poses[f.pose], h = 300, w = (capi.width / capi.height) * h;
    const salto = f.pose === 'comemora' ? -26 * Math.abs(Math.sin((t - f.de) * 8)) : -6 * Math.abs(Math.sin(t * 4));
    g.drawImage(capi, 185 - w / 2, 122 + salto, w, h);
    g.save(); g.translate(350, 262); g.scale(e, e); g.translate(-350, -262);
    g.fillStyle = '#fff'; g.shadowColor = 'rgba(0,0,0,.4)'; g.shadowBlur = 24; g.shadowOffsetY = 8;
    ret(368, 140, 652, 236, 44); g.fill();
    g.shadowColor = 'transparent';
    g.beginPath(); g.moveTo(374, 232); g.lineTo(332, 268); g.lineTo(374, 292); g.fill();
    // A contagem 3-2-1 fica no balão: o tabuleiro continua à vista.
    const c = R.contagem ? (t - R.contagem.de) / R.contagem.passo : -1;
    if (c >= 0 && c < 3) {
      escrever(f.texto, 590, 260, 72, 400, '#2a1458', '#e8452f');
      g.save(); g.translate(908, 266); g.scale(1.3 - 0.3 * entre((c % 1) * 4), 1.3 - 0.3 * entre((c % 1) * 4));
      escrever(String(3 - Math.floor(c)), 0, 0, 190, 200, '#e8452f', '#e8452f');
      g.restore();
    } else escrever(f.texto, 694, 260, 84, 596, '#2a1458', '#e8452f');
    g.restore();

    // O convite do fim.
    const b = t - tFim;
    if (b >= 0) {
      g.fillStyle = 'rgba(18,14,52,' + 0.9 * entre(b / 0.18) + ')'; g.fillRect(0, 0, L, A);
      g.save(); g.translate(L / 2, 860); g.scale(pulo(b), pulo(b)); g.translate(-L / 2, -860);
      const c = poses.comemora, ch = 470, cw = (c.width / c.height) * ch;
      g.drawImage(c, L / 2 - cw / 2, 400 - 34 * Math.abs(Math.sin(b * 6)), cw, ch);
      g.save(); ret(170, 930, 130, 130, 30); g.clip(); g.drawImage(icone, 170, 930, 130, 130); g.restore();
      escrever('Capi<b>Blocks</b>', 620, 998, 124, 600, '#fff', '#ffc94d', '#2a1458');
      escrever(R.fim.convite, L / 2, 1180, 84, 900, '#fff', '#ffc94d', '#14163a');
      const sh = 130, sw = (selo.width / selo.height) * sh;
      g.drawImage(selo, L / 2 - sw / 2, 1300, sw, sh);
      g.restore();
    }
  };

  const b64 = async (partes) => {
    const u = await new Promise((ok) => {
      const l = new FileReader(); l.onload = () => ok(l.result); l.readAsDataURL(new Blob(partes));
    });
    return u.slice(u.indexOf(',') + 1);
  };
  const copia = (c) => { const d = new Uint8Array(c.byteLength); c.copyTo(d); return d; };
  let erro = null;
  const falha = (e) => { erro = e; };

  // RGB para YUV BT.709 na faixa de vídeo (16 a 235), como as redes esperam:
  // o Chrome sozinho gera a faixa completa, que elas mostram estourada.
  const Y = new Uint8Array((L * A * 3) / 2), nU = L * A, nV = nU + nU / 4;
  const yuv = () => {
    const d = g.getImageData(0, 0, L, A).data;
    for (let i = 0, j = 0; j < nU; i += 4, j++) Y[j] = 16.5 + 0.1826 * d[i] + 0.6142 * d[i + 1] + 0.062 * d[i + 2];
    for (let y = 0, k = 0; y < A; y += 2) for (let x = 0; x < L; x += 2, k++) {
      const a = (y * L + x) * 4, b = a + L * 4;
      const r = (d[a] + d[a + 4] + d[b] + d[b + 4]) / 4;
      const v = (d[a + 1] + d[a + 5] + d[b + 1] + d[b + 5]) / 4;
      const z = (d[a + 2] + d[a + 6] + d[b + 2] + d[b + 6]) / 4;
      Y[nU + k] = 128.5 - 0.1006 * r - 0.3386 * v + 0.4392 * z;
      Y[nV + k] = 128.5 + 0.4392 * r - 0.3989 * v - 0.0403 * z;
    }
    return Y;
  };

  const v = { p: [], t: [], k: [], c: null, cor: null };
  let anterior = -1;
  const ev = new VideoEncoder({ error: falha, output: (c, m) => {
    if (m.decoderConfig) { v.c = new Uint8Array(m.decoderConfig.description); v.cor = m.decoderConfig.colorSpace; }
    if (c.timestamp <= anterior) falha(new Error('quadros fora de ordem'));
    anterior = c.timestamp;
    if (c.type === 'key') v.k.push(v.t.length);
    v.t.push(c.byteLength); v.p.push(copia(c));
  } });
  ev.configure({ codec: 'avc1.64002A', width: L, height: A, framerate: fps, bitrate: 14e6,
    hardwareAcceleration: 'prefer-software', avc: { format: 'avc' } });
  let jogo = null;
  for (let n = 0; n < N; n++) {
    if (n < total) { jogo?.close(); jogo = await img('/q/' + String(n).padStart(5, '0') + '.jpg'); }
    desenhar(n / fps, jogo);
    const q = new VideoFrame(yuv(), { format: 'I420', codedWidth: L, codedHeight: A,
      timestamp: Math.round((n * 1e6) / fps), duration: Math.round(1e6 / fps),
      colorSpace: { primaries: 'bt709', transfer: 'bt709', matrix: 'bt709', fullRange: false } });
    ev.encode(q, { keyFrame: n % (fps * 2) === 0 }); q.close();
    while (ev.encodeQueueSize > 8) await new Promise((r) => setTimeout(r, 4));
    if (erro) throw erro;
  }
  await ev.flush();

  // Os sons do jogo, cada um no seu momento.
  const ctx = new OfflineAudioContext(2, Math.ceil((N / fps) * 48000), 48000);
  // Segura os picos quando a música e os sons se somam.
  const teto = ctx.createDynamicsCompressor();
  teto.threshold.value = -6; teto.knee.value = 4; teto.ratio.value = 16;
  teto.attack.value = 0.002; teto.release.value = 0.12;
  teto.connect(ctx.destination);
  const abrir = async (u) => ctx.decodeAudioData(await (await fetch(u)).arrayBuffer());
  const trilha = ctx.createBufferSource(), volTrilha = ctx.createGain(), fimS = N / fps;
  // Bem baixinho, só de fundo. O ukulele do menu é mais suave que as outras duas.
  const volume = R.musica === 'menu' ? 0.32 : 0.22;
  trilha.buffer = await abrir('/assets/audio/musica/' + R.musica + '.mp3');
  volTrilha.gain.setValueAtTime(volume, 0);
  // A música abaixa um pouco enquanto a voz fala.
  for (const s of R.voz ?? []) {
    volTrilha.gain.setTargetAtTime(volume * 0.6, s.em - 0.1, 0.06);
    volTrilha.gain.setTargetAtTime(volume, s.em + 1.6, 0.25);
  }
  volTrilha.gain.setValueAtTime(volume, fimS - 0.8);
  volTrilha.gain.linearRampToValueAtTime(0, fimS);
  trilha.connect(volTrilha).connect(teto); trilha.start(0);
  for (const s of R.sons) {
    const fonteSom = ctx.createBufferSource(), vol = ctx.createGain();
    fonteSom.buffer = await abrir('/assets/audio/' + s.arquivo);
    vol.gain.value = (s.volume ?? 0.8) * (R.voz ? 0.6 : 1);
    fonteSom.connect(vol).connect(teto); fonteSom.start(s.em);
  }
  // A voz passa por uma sala pequena (um pouco de eco), para não soar colada por cima.
  const sala = ctx.createConvolver(), eco = ctx.createGain(), ir = ctx.createBuffer(2, 48000 * 0.35, 48000);
  for (let c = 0; c < 2; c++) {
    const d = ir.getChannelData(c);
    for (let i = 0; i < d.length; i++) d[i] = (Math.random() * 2 - 1) * Math.exp(-i / (48000 * 0.07));
  }
  sala.buffer = ir; eco.gain.value = 0.16; sala.connect(eco).connect(teto);
  for (const s of R.voz ?? []) {
    const fala = ctx.createBufferSource(), vol = ctx.createGain();
    fala.buffer = await abrir('/e2e/clipes/voz/' + s.arquivo);
    vol.gain.value = 1.25;
    fala.connect(vol); vol.connect(teto); vol.connect(sala); fala.start(s.em);
  }
  const som = await ctx.startRendering();
  const a = { p: [], t: [], c: null };
  const ea = new AudioEncoder({ error: falha, output: (c, m) => {
    if (m.decoderConfig) a.c = new Uint8Array(m.decoderConfig.description);
    a.t.push(c.byteLength); a.p.push(copia(c));
  } });
  ea.configure({ codec: 'mp4a.40.2', sampleRate: 48000, numberOfChannels: 2, bitrate: 160000 });
  for (let i = 0; i < som.length; i += 4800) {
    const n = Math.min(4800, som.length - i), d = new Float32Array(n * 2);
    d.set(som.getChannelData(0).subarray(i, i + n), 0); d.set(som.getChannelData(1).subarray(i, i + n), n);
    const q = new AudioData({ format: 'f32-planar', sampleRate: 48000, numberOfFrames: n, numberOfChannels: 2,
      timestamp: Math.round((i * 1e6) / 48000), data: d });
    ea.encode(q); q.close();
  }
  await ea.flush();
  if (erro) throw erro;
  return { v: await b64(v.p), vt: v.t, vk: v.k, vc: await b64([v.c]), cor: v.cor && JSON.parse(JSON.stringify(v.cor)),
    s: await b64(a.p), st: a.t, sc: await b64([a.c]) };
}`;
