"""Monta vídeos verticais (1080x1920, 60 qps) para TikTok, Reels e Shorts.

Junta trechos de cenas gravadas (e2e/clipes/redes.spec.ts e os gravadores
dos outros jogos) e põe por cima textos no estilo de meme e as animações do
Capi. Sem som: a música em alta entra no app, na hora de publicar.

Uso (de um roteiro em Python):

    from montagem import Video, Trecho, Texto, Capi
    v = Video('saida.mp4')
    v.trecho(Trecho('cena.mp4', de=2.0, dura=4.0))
    v.texto(Texto(['eu: só preciso de uma peça reta'], de=0, ate=3))
    v.capi(Capi('capi_triste', de=3, ate=6, x=540, y=1500))
    v.montar()

Precisa do ffmpeg e do Pillow. As animações do Capi (MOV com fundo
transparente) ficam em CAPI_ANIM; a fonte é a do jogo.
"""

from __future__ import annotations

import os
import subprocess
import tempfile
from dataclasses import dataclass, field
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[2]
FONTE = RAIZ / 'assets' / 'fonts' / 'LilitaOne-Regular.ttf'
CAPI_ANIM = Path(os.environ.get('CAPI_ANIM', 'D:/Claude/midia/capi-anim'))
W, H, FPS = 1080, 1920, 60
AMARELO = (255, 214, 64)


@dataclass
class Trecho:
    """Um pedaço de uma cena: [de, de+dura) do arquivo. congelar: segura o
    último quadro por mais N segundos. escuro: 0..1 (noite). zoom: aproxima
    devagar até esse fator. vel: velocidade (0.5 = câmera lenta)."""

    arquivo: str
    de: float = 0.0
    dura: float | None = None
    congelar: float = 0.0
    escuro: float = 0.0
    zoom: float = 1.0
    vel: float = 1.0


@dataclass
class Texto:
    """Linhas de texto. *palavra* fica amarela. estilo 'meme' = faixa branca
    com letra preta no alto; 'grande' = letra branca com contorno."""

    linhas: list[str]
    de: float = 0.0
    ate: float = 999.0
    estilo: str = 'grande'
    y: int = 300
    tamanho: int = 86


@dataclass
class Capi:
    """Uma animação do Capi (pasta CAPI_ANIM/<nome>.mov), em loop."""

    nome: str
    de: float = 0.0
    ate: float = 999.0
    x: int = 540
    y: int = 1500
    tamanho: int = 520


@dataclass
class Imagem:
    """Uma imagem PNG qualquer por cima (já no tamanho certo)."""

    arquivo: str
    de: float = 0.0
    ate: float = 999.0
    x: int = 0
    y: int = 0


@dataclass
class Video:
    saida: str
    trechos: list[Trecho] = field(default_factory=list)
    camadas: list = field(default_factory=list)

    def trecho(self, t: Trecho):
        self.trechos.append(t)
        return self

    def texto(self, t: Texto):
        self.camadas.append(t)
        return self

    def capi(self, c: Capi):
        self.camadas.append(c)
        return self

    def imagem(self, i: Imagem):
        self.camadas.append(i)
        return self

    def montar(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp) / 'base.mp4'
            _juntar(self.trechos, base, Path(tmp))
            _sobrepor(base, self.camadas, Path(self.saida), Path(tmp))
        print(self.saida)


def _ff(args):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', *args], check=True)


def _duracao(arq) -> float:
    r = subprocess.run(
        ['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(arq)],
        capture_output=True, text=True, check=True,
    )
    return float(r.stdout.strip())


def _juntar(trechos: list[Trecho], saida: Path, tmp: Path):
    partes = []
    for i, t in enumerate(trechos):
        dura = t.dura if t.dura is not None else _duracao(t.arquivo) - t.de
        filtros = [f'scale={W}:{H}:force_original_aspect_ratio=decrease', f'pad={W}:{H}:(ow-iw)/2:(oh-ih)/2:color=0x1b2440', f'fps={FPS}']
        if t.vel != 1.0:
            filtros.append(f'setpts=PTS/{t.vel}')
        if t.zoom != 1.0:
            total = dura / t.vel + t.congelar
            z = f'(1+{t.zoom - 1}*min(t/{total},1))'
            filtros.append(f"scale=w='{W}*{z}':h='{H}*{z}':eval=frame,crop={W}:{H}")
        if t.escuro > 0:
            filtros.append(f'eq=brightness={-0.35 * t.escuro}:saturation={1 - 0.4 * t.escuro}')
        if t.congelar > 0:
            filtros.append(f'tpad=stop_mode=clone:stop_duration={t.congelar}')
        filtros.append('format=yuv420p')
        p = tmp / f'parte{i}.mp4'
        _ff(['-ss', str(t.de), '-t', str(dura), '-i', t.arquivo, '-vf', ','.join(filtros), '-an',
             '-c:v', 'libx264', '-crf', '16', '-preset', 'fast', str(p)])
        partes.append(p)
    lista = tmp / 'lista.txt'
    lista.write_text('\n'.join(f"file '{p.as_posix()}'" for p in partes))
    _ff(['-f', 'concat', '-safe', '0', '-i', str(lista), '-c', 'copy', str(saida)])


def _fonte(tam):
    return ImageFont.truetype(str(FONTE), tam)


def _partes(linha: str):
    """'eu: *só* isso' -> [('eu: ', branco), ('só', amarelo), (' isso', branco)]."""
    out, dest = [], False
    for k, pedaco in enumerate(linha.split('*')):
        if pedaco:
            out.append((pedaco, dest))
        dest = not dest
    return out


def _png_texto(t: Texto, arq: Path):
    img = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    f = _fonte(t.tamanho)
    alt = int(t.tamanho * 1.12)
    larguras = [sum(d.textlength(p, font=f) for p, _ in _partes(l)) for l in t.linhas]
    if t.estilo == 'meme':
        caixa_w = min(W - 60, int(max(larguras) + 90))
        caixa_h = alt * len(t.linhas) + 70
        x0 = (W - caixa_w) // 2
        d.rounded_rectangle((x0, t.y, x0 + caixa_w, t.y + caixa_h), radius=36, fill=(255, 255, 255, 245))
        y = t.y + 35
        for l, lw in zip(t.linhas, larguras):
            x = (W - lw) / 2
            for p, dest in _partes(l):
                d.text((x, y), p, font=f, fill=(214, 60, 60) if dest else (20, 20, 30))
                x += d.textlength(p, font=f)
            y += alt
    else:
        y = t.y
        for l, lw in zip(t.linhas, larguras):
            x = (W - lw) / 2
            for p, dest in _partes(l):
                d.text((x, y), p, font=f, fill=AMARELO if dest else (255, 255, 255),
                       stroke_width=max(6, t.tamanho // 9), stroke_fill=(20, 22, 58))
                x += d.textlength(p, font=f)
            y += alt
    img.save(arq)


def _sobrepor(base: Path, camadas, saida: Path, tmp: Path):
    entradas = ['-i', str(base)]
    filtros = []
    atual = '0:v'
    dur = _duracao(base)
    for i, c in enumerate(camadas, start=1):
        rotulo = f'v{i}'
        ate = min(c.ate, dur)
        if isinstance(c, Texto):
            png = tmp / f'texto{i}.png'
            _png_texto(c, png)
            entradas += ['-loop', '1', '-t', str(dur), '-i', str(png)]
            filtros.append(f"[{atual}][{i}:v]overlay=0:0:enable='between(t,{c.de},{ate})'[{rotulo}]")
        elif isinstance(c, Capi):
            mov = CAPI_ANIM / f'{c.nome}.mov'
            entradas += ['-stream_loop', '-1', '-i', str(mov)]
            filtros.append(
                f'[{i}:v]scale={c.tamanho}:{c.tamanho},setpts=PTS-STARTPTS+{c.de}/TB[c{i}];'
                f"[{atual}][c{i}]overlay={c.x - c.tamanho // 2}:{c.y - c.tamanho // 2}:enable='between(t,{c.de},{ate})':eof_action=pass[{rotulo}]"
            )
        elif isinstance(c, Imagem):
            entradas += ['-loop', '1', '-t', str(dur), '-i', c.arquivo]
            filtros.append(f"[{atual}][{i}:v]overlay={c.x}:{c.y}:enable='between(t,{c.de},{ate})'[{rotulo}]")
        atual = rotulo
    args = entradas
    if filtros:
        args += ['-filter_complex', ';'.join(filtros), '-map', f'[{atual}]']
    args += ['-t', str(dur), '-r', str(FPS), '-c:v', 'libx264', '-preset', 'slow', '-crf', '18',
             '-pix_fmt', 'yuv420p', '-movflags', '+faststart', str(saida)]
    _ff(args)
