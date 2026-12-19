"""Monta vídeos verticais (1080x1920, 60 qps) para TikTok, Reels e Shorts.

Layout: o jogo fica um pouco menor, na parte de baixo (ESCALA), e o texto vai
numa faixa própria no alto, numa caixa branca opaca. Assim o texto nunca
cobre o placar nem os botões do jogo. O fundo atrás do jogo é o próprio vídeo
desfocado e escurecido.

Som: Video(musica='trilha.mp3', musica_de=12) põe a trilha do próprio jogo,
com entrada e saída suaves e volume normalizado para as redes; efeitos
sonoros pontuais entram com v.som(Som('clear.wav', em=3.2)).

Uso (de um roteiro em Python):

    from montagem import Video, Trecho, Texto, Capi, jogo, ROSA
    v = Video('saida.mp4', acento=ROSA)
    v.trecho(Trecho('cena.mp4', de=2.0, dura=4.0))
    v.texto(Texto(['Eu: só preciso de *uma peça reta*'], de=0, ate=3))
    v.capi(Capi('capi_triste', de=3, x=900, y=1700))
    v.montar()

Em Texto, *palavra* sai na cor de destaque do vídeo. jogo(x, y) converte um
ponto da gravação (1080x1920) para a tela final. Precisa do ffmpeg e do
Pillow. As animações do Capi (MOV com fundo transparente) ficam em CAPI_ANIM.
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

# o jogo ocupa 80% da tela, encostado embaixo; a faixa do texto fica em cima
ESCALA = 0.8
JW, JH = int(W * ESCALA), int(H * ESCALA)
JX, JY = (W - JW) // 2, H - JH
FAIXA = JY  # 384 px
# cena deitada (gravada em 4:5, 1080x1350): usa a largura toda, logo abaixo da faixa
DW, DH = 1080, 1350

ESCURO = (24, 24, 40)
# cores de destaque, tiradas de cada jogo
ROSA = (226, 72, 96)      # blocos do CapiBlocks
LARANJA = (226, 104, 36)  # botões do CapiFind!
VERMELHO = (214, 48, 72)  # contador de mortes do CapiHard
ROXO = (112, 72, 230)     # Wisp!
AMARELO = (255, 206, 48)


def jogo(x: float, y: float) -> tuple[int, int]:
    """Ponto da gravação original (1080x1920) -> ponto na tela final."""
    return int(JX + x * ESCALA), int(JY + y * ESCALA)


@dataclass
class Trecho:
    """Um pedaço de uma cena: [de, de+dura) do arquivo. congelar: segura o
    último quadro por mais N segundos. escuro: 0..1 (noite). zoom: aproxima
    devagar até esse fator. vel: velocidade (0.5 = câmera lenta). recorte:
    (x, y, largura) de um pedaço da gravação para aproximar, 9:16 (4:5 se
    deitado). deitado: a gravação é 1080x1350 e ocupa a largura toda.
    cheio: a gravação 9:16 ocupa a tela inteira, sem faixas desfocadas."""

    arquivo: str
    de: float = 0.0
    dura: float | None = None
    congelar: float = 0.0
    escuro: float = 0.0
    zoom: float = 1.0
    vel: float = 1.0
    recorte: tuple | None = None
    deitado: bool = False
    cheio: bool = False


@dataclass
class Texto:
    """Linhas de texto. estilo 'faixa' (padrão) = caixa branca na faixa do
    alto; 'grande' = letra branca com contorno, em y; 'contador' = número num
    círculo amarelo centrado em (x, y)."""

    linhas: list[str]
    de: float = 0.0
    ate: float = 999.0
    estilo: str = 'faixa'
    y: int = 300
    x: int = W // 2
    tamanho: int = 0  # 0 = automático


@dataclass
class Capi:
    """Uma animação do Capi (pasta CAPI_ANIM/<nome>.mov), em loop, centrada
    em (x, y) da tela final."""

    nome: str
    de: float = 0.0
    ate: float = 999.0
    x: int = 540
    y: int = 1500
    tamanho: int = 520


@dataclass
class Imagem:
    """Uma imagem PNG do tamanho da tela por cima."""

    arquivo: str
    de: float = 0.0
    ate: float = 999.0


@dataclass
class Som:
    """Um efeito sonoro que toca no segundo `em` do vídeo final."""

    arquivo: str
    em: float = 0.0
    volume: float = 1.0


@dataclass
class Video:
    saida: str
    acento: tuple = ROSA
    musica: str | None = None
    musica_de: float = 0.0  # de que segundo da trilha começar
    musica_vol: float = 1.0
    musica_ate: float | None = None  # corta a trilha nesse segundo (ex.: para trocar de música)
    fade_fim: float = 0.6  # 0 = corte seco, para o vídeo repetir sem emenda
    comprimir: bool = False  # para trilha com picos (batidas), que sairia baixa
    trechos: list[Trecho] = field(default_factory=list)
    camadas: list = field(default_factory=list)
    sons: list[Som] = field(default_factory=list)

    def som(self, s: Som):
        self.sons.append(s)
        return self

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
            if not (self.musica or self.sons):
                _sobrepor(base, self.camadas, Path(self.saida), Path(tmp), self.acento)
            else:
                mudo = Path(tmp) / 'mudo.mp4'
                _sobrepor(base, self.camadas, mudo, Path(tmp), self.acento)
                _sonorizar(mudo, self, Path(self.saida))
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
        # tamanho da cena (sw x sh) e a caixa dela na tela final
        sw, sh = (DW, DH) if t.deitado else (W, H)
        jw, jh, jx, jy = (DW, DH, 0, FAIXA) if t.deitado else (JW, JH, JX, JY)
        if t.cheio:
            jw, jh, jx, jy = W, H, 0, 0
        src = [f'scale={sw}:{sh}:force_original_aspect_ratio=decrease',
               f'pad={sw}:{sh}:(ow-iw)/2:(oh-ih)/2:color=0x1b2440', f'fps={FPS}']
        if t.recorte:
            rx, ry, rw = t.recorte
            src.append(f'crop={rw}:{rw * sh // sw}:{rx}:{ry},scale={sw}:{sh}')
        if t.vel != 1.0:
            src.append(f'setpts=PTS/{t.vel}')
        if t.congelar > 0:
            src.append(f'tpad=stop_mode=clone:stop_duration={t.congelar}')
        if t.zoom != 1.0:
            total = dura / t.vel + t.congelar
            z = f'(1+{t.zoom - 1}*min(t/{total},1))'
            src.append(f"scale=w='{sw}*{z}':h='{sh}*{z}':eval=frame,crop={sw}:{sh}")
        # setsar: sem isto a cena deitada grava pixel não quadrado e sai esticada
        fim = 'setsar=1,format=yuv420p'
        if t.escuro > 0:
            fim = f'eq=brightness={-0.3 * t.escuro}:saturation={1 - 0.4 * t.escuro},' + fim
        filtro = (
            f"[0:v]{','.join(src)},split[a][b];"
            f'[a]scale={W // 8}:{H // 8},boxblur=6:2,scale={W}:{H},eq=brightness=-0.22:saturation=0.8[fundo];'
            f'[b]scale={jw}:{jh}[jogo];'
            f'[fundo][jogo]overlay={jx}:{jy},{fim}'
        )
        p = tmp / f'parte{i}.mp4'
        _ff(['-ss', str(t.de), '-t', str(dura), '-i', t.arquivo, '-filter_complex', filtro, '-an',
             '-c:v', 'libx264', '-crf', '16', '-preset', 'fast', str(p)])
        partes.append(p)
    lista = tmp / 'lista.txt'
    lista.write_text('\n'.join(f"file '{p.as_posix()}'" for p in partes))
    _ff(['-f', 'concat', '-safe', '0', '-i', str(lista), '-c', 'copy', str(saida)])


def _fonte(tam):
    return ImageFont.truetype(str(FONTE), tam)


def _partes(linha: str):
    """'Eu: *só* isso' -> [('Eu: ', False), ('só', True), (' isso', False)]."""
    out, dest = [], False
    for pedaco in linha.split('*'):
        if pedaco:
            out.append((pedaco, dest))
        dest = not dest
    return out


def _largura(d, linha, f):
    return sum(d.textlength(p, font=f) for p, _ in _partes(linha))


def _png_texto(t: Texto, arq: Path, acento):
    img = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if t.estilo == 'faixa':
        # o maior tamanho que cabe na faixa: até 92 px
        tam = t.tamanho or 92
        while tam > 52:
            f = _fonte(tam)
            cabe_larg = max(_largura(d, l, f) for l in t.linhas) <= W - 2 * 56 - 2 * 48
            cabe_alt = len(t.linhas) * tam * 1.15 + 56 <= FAIXA - 60
            if cabe_larg and cabe_alt:
                break
            tam -= 2
        f = _fonte(tam)
        alt = int(tam * 1.15)
        larg = [_largura(d, l, f) for l in t.linhas]
        cw = int(max(larg)) + 2 * 48
        ch = alt * len(t.linhas) + 56
        x0, y0 = (W - cw) // 2, (FAIXA - ch) // 2 + 4
        d.rounded_rectangle((x0 + 6, y0 + 10, x0 + cw + 6, y0 + ch + 10), radius=40, fill=(0, 0, 0, 90))
        d.rounded_rectangle((x0, y0, x0 + cw, y0 + ch), radius=40, fill=(255, 255, 255, 255))
        y = y0 + 22
        for l, lw in zip(t.linhas, larg):
            x = (W - lw) / 2
            for p, dest in _partes(l):
                d.text((x, y), p, font=f, fill=acento if dest else ESCURO)
                x += d.textlength(p, font=f)
            y += alt
    elif t.estilo == 'contador':
        tam = t.tamanho or 120
        f = _fonte(tam)
        r = int(tam * 0.78)
        d.ellipse((t.x - r, t.y - r, t.x + r, t.y + r), fill=AMARELO, outline=ESCURO, width=8)
        txt = t.linhas[0]
        caixa = d.textbbox((0, 0), txt, font=f)
        d.text((t.x - (caixa[0] + caixa[2]) / 2, t.y - (caixa[1] + caixa[3]) / 2), txt, font=f, fill=ESCURO)
    else:  # grande
        tam = t.tamanho or 96
        f = _fonte(tam)
        alt = int(tam * 1.12)
        y = t.y
        for l in t.linhas:
            x = (W - _largura(d, l, f)) / 2
            for p, dest in _partes(l):
                d.text((x, y), p, font=f, fill=AMARELO if dest else (255, 255, 255),
                       stroke_width=max(6, tam // 9), stroke_fill=ESCURO)
                x += d.textlength(p, font=f)
            y += alt
    img.save(arq)


def _sonorizar(mudo: Path, v: Video, saida: Path):
    """Trilha (com fade de entrada e saída) + efeitos, normalizado em -14 LUFS."""
    dur = _duracao(mudo)
    entradas = ['-i', str(mudo)]
    filtros, mistura = [], []
    n = 1
    if v.musica:
        ate = min(v.musica_ate or dur, dur)
        corte = f',afade=t=out:st={max(ate - 0.06, 0)}:d=0.06' if ate < dur else ''
        entradas += ['-stream_loop', '-1', '-ss', str(v.musica_de), '-i', v.musica]
        filtros.append(
            f'[{n}:a]atrim=0:{ate},asetpts=PTS-STARTPTS,aformat=sample_rates=48000:channel_layouts=stereo,'
            f'volume={v.musica_vol},afade=t=in:d=0.15{corte}[m]'
        )
        mistura.append('[m]')
        n += 1
    for s in v.sons:
        ms = int(s.em * 1000)
        entradas += ['-i', s.arquivo]
        filtros.append(
            f'[{n}:a]aformat=sample_rates=48000:channel_layouts=stereo,volume={s.volume},'
            f'adelay={ms}|{ms}[s{n}]'
        )
        mistura.append(f'[s{n}]')
        n += 1
    fim = f'afade=t=out:st={max(dur - v.fade_fim, 0)}:d={v.fade_fim},' if v.fade_fim > 0 else ''
    if v.comprimir:
        fim = 'acompressor=threshold=0.06:ratio=5:attack=3:release=90:makeup=3,' + fim
    filtros.append(
        f"{''.join(mistura)}amix=inputs={len(mistura)}:normalize=0:duration=longest,"
        f'atrim=0:{dur},{fim}loudnorm=I=-14:TP=-1.5:LRA=11[a]'
    )
    _ff([*entradas, '-filter_complex', ';'.join(filtros), '-map', '0:v', '-map', '[a]',
         '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', '-t', str(dur),
         '-movflags', '+faststart', str(saida)])


def _sobrepor(base: Path, camadas, saida: Path, tmp: Path, acento):
    entradas = ['-i', str(base)]
    filtros = []
    atual = '0:v'
    dur = _duracao(base)
    for i, c in enumerate(camadas, start=1):
        rotulo = f'v{i}'
        ate = min(c.ate, dur)
        if isinstance(c, Texto):
            png = tmp / f'texto{i}.png'
            _png_texto(c, png, acento)
            entradas += ['-loop', '1', '-t', str(dur), '-i', str(png)]
            filtros.append(f"[{atual}][{i}:v]overlay=0:0:enable='between(t,{c.de},{ate})'[{rotulo}]")
        elif isinstance(c, Capi):
            mov = CAPI_ANIM / f'{c.nome}.mov'
            entradas += ['-stream_loop', '-1', '-i', str(mov)]
            filtros.append(
                f'[{i}:v]scale={c.tamanho}:{c.tamanho},setpts=PTS-STARTPTS+{c.de}/TB[c{i}];'
                f"[{atual}][c{i}]overlay={c.x - c.tamanho // 2}:{c.y - c.tamanho // 2}"
                f":enable='between(t,{c.de},{ate})':eof_action=pass[{rotulo}]"
            )
        elif isinstance(c, Imagem):
            entradas += ['-loop', '1', '-t', str(dur), '-i', c.arquivo]
            filtros.append(f"[{atual}][{i}:v]overlay=0:0:enable='between(t,{c.de},{ate})'[{rotulo}]")
        atual = rotulo
    args = entradas
    if filtros:
        args += ['-filter_complex', ';'.join(filtros), '-map', f'[{atual}]']
    args += ['-t', str(dur), '-r', str(FPS), '-c:v', 'libx264', '-preset', 'slow', '-crf', '18',
             '-pix_fmt', 'yuv420p', '-movflags', '+faststart', str(saida)]
    _ff(args)
