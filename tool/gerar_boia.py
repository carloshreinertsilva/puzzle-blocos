"""Desenha a boia de pato em 3D, já no tamanho da cintura da capivara, em
duas camadas: a inteira (vai atrás do corpo) e só a metade da frente.

Uso: python tool/gerar_boia.py <pasta de saída>

Precisa de numpy e Pillow. As medidas são em distâncias entre os olhos da
capivara na pose "feliz". A origem é o centro da boia.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

ESCALA = 267  # pixels por distância entre os olhos
SUPER = 2
MEIA_LARGURA, ACIMA, ABAIXO = 1.5, 1.0, 0.85

RAIO, TUBO = 1.08, 0.27
INCLINACAO = np.radians(20)
# Cabeça do pato: na frente, um pouco à direita.
GIRO = np.radians(38)
CAB = np.array([RAIO * np.sin(GIRO), 0.46, RAIO * np.cos(GIRO)])
R_CAB = 0.31

AMARELO, LARANJA, PRETO, BRANCO, ROSA = (
    np.array(c) / 255.0
    for c in [(255, 205, 28), (255, 128, 30), (38, 28, 26), (255, 255, 255), (255, 150, 110)]
)


def no_pato(p):
    """Coordenadas em relação à cabeça, com o bico virado quase para a câmera."""
    a = np.radians(14)
    q = p - CAB
    x = q[..., 0] * np.cos(a) - q[..., 2] * np.sin(a)
    z = q[..., 0] * np.sin(a) + q[..., 2] * np.cos(a)
    return np.stack([x, q[..., 1], z], -1)


def elipsoide(p, c, r):
    r = np.array(r)
    k = np.linalg.norm((p - np.array(c)) / r, axis=-1)
    return (k - 1) * r.min()


def juntar(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def partes(p):
    anel = np.hypot(np.hypot(p[..., 0], p[..., 2]) - RAIO, p[..., 1]) - TUBO
    q = no_pato(p)
    cabeca = np.linalg.norm(q, axis=-1) - R_CAB
    pescoco = elipsoide(p, CAB - np.array([0, 0.28, 0]), (0.2, 0.24, 0.2))
    amarelo = juntar(juntar(cabeca, pescoco, 0.1), anel, 0.1)
    cima = elipsoide(q, (0, -0.045, R_CAB + 0.03), (0.17, 0.048, 0.13))
    baixo = elipsoide(q, (0, -0.095, R_CAB), (0.12, 0.04, 0.1))
    bico = juntar(cima, baixo, 0.015)
    olhos = np.minimum(
        elipsoide(q, (-0.135, 0.07, 0.265), (0.045, 0.06, 0.035)),
        elipsoide(q, (0.135, 0.07, 0.265), (0.045, 0.06, 0.035)),
    )
    return amarelo, bico, olhos


def dist(p):
    return np.minimum.reduce(partes(p))


def main() -> None:
    saida = Path(sys.argv[1])
    saida.mkdir(parents=True, exist_ok=True)
    e = ESCALA * SUPER
    w, h = round(2 * MEIA_LARGURA * e), round((ACIMA + ABAIXO) * e)
    X, Y = np.meshgrid(
        (np.arange(w) + 0.5) / e - MEIA_LARGURA, ACIMA - (np.arange(h) + 0.5) / e
    )
    s, c = np.sin(INCLINACAO), np.cos(INCLINACAO)
    cima, rumo = np.array([0, c, -s]), np.array([0, -s, -c])
    p = X[..., None] * np.array([1.0, 0, 0]) + Y[..., None] * cima - 4 * rumo
    p = p.reshape(-1, 3)
    vivos, bateu = np.arange(len(p)), np.zeros(len(p), bool)
    for _ in range(140):
        d = dist(p[vivos])
        ok = d < 8e-4
        bateu[vivos[ok]] = True
        p[vivos] += (d * 0.8)[:, None] * rumo
        vivos = vivos[~ok & (p[vivos] @ rumo < 4)]
        if not len(vivos):
            break
    q = p[bateu]
    eps = 1e-3
    n = np.stack([dist(q + eps * v) - dist(q - eps * v) for v in np.eye(3)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)

    partes_q = np.stack(partes(q), -1)
    qual = partes_q.argmin(-1)
    cor = np.stack([AMARELO, LARANJA, PRETO])[qual].copy()
    r = no_pato(q)
    for lado in (-1, 1):
        # Bochecha e brilho do olho.
        b = np.linalg.norm((r - np.array([lado * 0.2, -0.06, 0.23])) / 0.085, axis=-1)
        k = (np.clip(1.6 - b * 1.6, 0, 1) * 0.75 * (qual == 0))[:, None]
        cor = cor * (1 - k) + ROSA * k
        b = np.linalg.norm(r - np.array([lado * 0.135 - 0.012, 0.095, 0.3]), axis=-1)
        cor[(b < 0.02) & (qual == 2)] = BRANCO

    luz = np.array([-0.45, 0.8, 0.55])
    luz /= np.linalg.norm(luz)
    # Sombra suave de contato (amostras ao longo da normal).
    ao = sum((t - dist(q + t * n)).clip(0) / 2**i for i, t in enumerate((0.05, 0.1, 0.2)))
    ao = np.clip(1 - 1.6 * ao, 0.45, 1)
    dif = np.clip((n @ luz + 0.35) / 1.35, 0, 1)
    ceu = 0.5 + 0.5 * n[:, 1]
    claro = (0.5 + 0.2 * ceu + 0.45 * dif) * ao
    # Sombra quente: o amarelo escurece para o laranja, não para o cinza.
    tom = np.clip(claro, 0, 1.12)[:, None] ** np.array([0.55, 1.0, 1.5])
    rgb = cor * tom
    meio = luz - rumo
    meio /= np.linalg.norm(meio)
    ne = np.clip(n @ meio, 0, 1)
    rgb += (0.5 * ne**70 + 0.16 * ne**14)[:, None]
    borda = (1 - np.clip(-(n @ rumo), 0, 1)) ** 3
    rgb += (0.16 * borda)[:, None] * np.array([1, 0.75, 0.4])

    img = np.zeros((h * w, 4))
    img[bateu] = np.concatenate([np.clip(rgb, 0, 1), np.ones((len(q), 1))], -1)
    frente = img.copy()
    idx = np.flatnonzero(bateu)
    frente[idx[q[:, 2] < 0]] = 0
    for nome, m in (("boia_inteira", img), ("boia_frente", frente)):
        # Reduz com alfa pré-multiplicado, para a borda não escurecer.
        m = m.reshape(h, w, 4).copy()
        m[..., :3] *= m[..., 3:]
        m = m.reshape(h // SUPER, SUPER, w // SUPER, SUPER, 4).mean((1, 3))
        a = np.maximum(m[..., 3:], 1e-6)
        m[..., :3] = m[..., :3] / a
        Image.fromarray((m.clip(0, 1) * 255 + 0.5).astype("uint8")).save(
            saida / f"{nome}.png"
        )


if __name__ == "__main__":
    main()
