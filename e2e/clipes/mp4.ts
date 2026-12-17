/**
 * Monta um MP4 (H.264 + AAC) com as amostras que o navegador codificou, sem
 * precisar do ffmpeg. O índice (moov) vai no começo, como as redes pedem.
 */
export type Faixa = {
  dados: Buffer;
  tamanhos: number[];
  /** avcC do vídeo ou AudioSpecificConfig do som. */
  config: Buffer;
};

const u16 = (...v: number[]) => Buffer.from(v.flatMap((n) => [(n >> 8) & 255, n & 255]));
const u32 = (...v: number[]) => {
  const b = Buffer.alloc(v.length * 4);
  v.forEach((n, i) => b.writeUInt32BE(n >>> 0, i * 4));
  return b;
};
const txt = (s: string) => Buffer.from(s, 'latin1');
const caixa = (tipo: string, ...partes: Buffer[]) => {
  const c = Buffer.concat(partes);
  return Buffer.concat([u32(c.length + 8), txt(tipo), c]);
};
const MATRIZ = u32(0x10000, 0, 0, 0, 0x10000, 0, 0, 0, 0x40000000);

export function montarMp4(o: {
  largura: number;
  altura: number;
  fps: number;
  video: Faixa & { chaves: number[] };
  som: Faixa & { taxa: number };
}): Buffer {
  const { video, som, fps, largura, altura } = o;
  const nv = video.tamanhos.length;
  const ns = som.tamanhos.length;
  const msV = Math.round((nv / fps) * 1000);
  const msS = Math.round((ns * 1024 * 1000) / som.taxa);

  // Pedaços de um segundo, vídeo e som intercalados.
  const porV = fps;
  const porS = Math.floor(som.taxa / 1024);
  const pedacos: { faixa: 0 | 1; n: number; dados: Buffer }[] = [];
  const cursor = [0, 0];
  const pos = [0, 0];
  while (cursor[0] < nv || cursor[1] < ns) {
    for (const faixa of [0, 1] as const) {
      const f = faixa === 0 ? video : som;
      const lista = f.tamanhos.slice(cursor[faixa], cursor[faixa] + (faixa === 0 ? porV : porS));
      if (!lista.length) continue;
      const bytes = lista.reduce((a, b) => a + b, 0);
      pedacos.push({ faixa, n: lista.length, dados: f.dados.subarray(pos[faixa], pos[faixa] + bytes) });
      cursor[faixa] += lista.length;
      pos[faixa] += bytes;
    }
  }

  const tabelas = (faixa: 0 | 1, base: number, entrada: Buffer, delta: number) => {
    const f = faixa === 0 ? video : som;
    const stsc: number[] = [];
    const stco: number[] = [];
    let onde = base;
    let ultimo = -1;
    for (const p of pedacos) {
      if (p.faixa === faixa) {
        stco.push(onde);
        if (p.n !== ultimo) stsc.push(stco.length, p.n, 1);
        ultimo = p.n;
      }
      onde += p.dados.length;
    }
    return caixa(
      'stbl',
      caixa('stsd', u32(0, 1), entrada),
      caixa('stts', u32(0, 1, f.tamanhos.length, delta)),
      ...(faixa === 0 ? [caixa('stss', u32(0, video.chaves.length, ...video.chaves.map((k) => k + 1)))] : []),
      caixa('stsc', u32(0, stsc.length / 3, ...stsc)),
      caixa('stsz', u32(0, 0, f.tamanhos.length, ...f.tamanhos)),
      caixa('stco', u32(0, stco.length, ...stco)),
    );
  };

  const avc1 = caixa(
    'avc1',
    Buffer.alloc(6), u16(1), Buffer.alloc(16), u16(largura, altura), u32(0x480000, 0x480000, 0), u16(1),
    Buffer.alloc(32), u16(24, 0xffff),
    caixa('avcC', video.config),
    caixa('colr', txt('nclx'), u16(1, 1, 1), Buffer.from([0])),
  );
  const desc = (tag: number, ...p: Buffer[]) => {
    const c = Buffer.concat(p);
    return Buffer.concat([Buffer.from([tag, c.length]), c]);
  };
  const mp4a = caixa(
    'mp4a',
    Buffer.alloc(6), u16(1), Buffer.alloc(8), u16(2, 16, 0, 0), u32(som.taxa * 65536),
    caixa(
      'esds',
      u32(0),
      desc(
        3,
        u16(2), Buffer.from([0]),
        desc(4, Buffer.from([0x40, 0x15, 0, 0, 0]), u32(160000, 160000), desc(5, som.config)),
        desc(6, Buffer.from([2])),
      ),
    ),
  );

  const faixa = (n: 0 | 1, base: number) => {
    const v = n === 0;
    const escala = v ? fps * 1000 : som.taxa;
    const delta = v ? 1000 : 1024;
    const total = (v ? nv : ns) * delta;
    return caixa(
      'trak',
      caixa(
        'tkhd',
        u32(3, 0, 0, n + 1, 0, v ? msV : msS, 0, 0), u16(0, n, v ? 0 : 0x100, 0), MATRIZ,
        u32(v ? largura * 65536 : 0, v ? altura * 65536 : 0),
      ),
      caixa(
        'mdia',
        caixa('mdhd', u32(0, 0, 0, escala, total), u16(0x55c4, 0)),
        caixa('hdlr', u32(0, 0), txt(v ? 'vide' : 'soun'), Buffer.alloc(12), txt('CapiBlocks\0')),
        caixa(
          'minf',
          v ? caixa('vmhd', u32(1), Buffer.alloc(8)) : caixa('smhd', u32(0, 0)),
          caixa('dinf', caixa('dref', u32(0, 1), caixa('url ', u32(1)))),
          tabelas(n, base, v ? avc1 : mp4a, delta),
        ),
      ),
    );
  };
  const ftyp = caixa('ftyp', txt('isom'), u32(512), txt('isomiso2avc1mp41'));
  const moov = (base: number) =>
    caixa(
      'moov',
      caixa(
        'mvhd',
        u32(0, 0, 0, 1000, Math.max(msV, msS), 0x10000), u16(0x100, 0), u32(0, 0), MATRIZ, Buffer.alloc(24), u32(3),
      ),
      faixa(0, base),
      faixa(1, base),
    );
  // Duas passadas: o tamanho do índice não muda com as posições.
  const base = ftyp.length + moov(0).length + 8;
  return Buffer.concat([ftyp, moov(base), caixa('mdat', ...pedacos.map((p) => p.dados))]);
}
