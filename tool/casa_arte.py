"""Builds the art of the Casa do Capi (assets/casa/) from the Gemini
paintings in art/casa/.

    python3 tool/casa_arte.py

Sources: sala-vazia.jpg (the room, the tree bare) and sala-enfeitada.jpg
(the same room with the tree complete), both 1530x2720 and aligned.

Output, all on the same 1080x1920 grid (lib/core/casa.dart has where each
piece goes):
  assets/casa/sala.webp        the room with the bare tree
  assets/casa/completa.webp    just the complete tree, with a soft edge, to
                               fade in over the room
  assets/casa/enfeite_<n>.webp the ornaments, cut from the complete tree
  assets/casa/estrela.webp     the star
"""
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
from scipy.spatial import ConvexHull

K = 1080 / 1530
SAIDA = "assets/casa"

# The ornaments with nothing in front, in source pixels: middle,
# hue range, least saturation and least brightness.
CUBOS = {
    "azul1": ((848, 1088), (0.48, 0.68), 45, 90),
    "azul2": ((603, 1377), (0.48, 0.68), 60, 70),
    "vermelho1": ((669, 1071), (0.93, 1.05), 110, 110),
    "vermelho2": ((900, 1228), (0.93, 1.05), 110, 110),
    "amarelo1": ((839, 931), (0.10, 0.18), 120, 170),
    "amarelo2": ((857, 1434), (0.10, 0.18), 120, 170),
    "roxo": ((922, 1587), (0.70, 0.90), 60, 70),
}
# The tree's region that changes between the two paintings.
ARVORE = (340, 600, 1200, 1800)


def mascara(e, centro, faixa, sat, brilho, raio=62):
    """The ornament at [centro]: its colour, then its convex outline."""
    hsv = np.asarray(e.convert("HSV")).astype(float)
    h = hsv[..., 0] / 255
    if faixa[1] > 1:
        h = np.where(h < 0.06, h + 1, h)
    yy, xx = np.mgrid[0 : e.height, 0 : e.width]
    perto = np.hypot(xx - centro[0], yy - centro[1]) < raio
    m = perto & (h >= faixa[0]) & (h <= faixa[1]) & (hsv[..., 1] > sat) & (hsv[..., 2] > brilho)
    m = ndimage.binary_opening(m, iterations=5)
    rot, n = ndimage.label(m)
    tam = ndimage.sum(m, rot, range(1, n + 1))
    m = rot == 1 + int(np.argmax(tam))
    ys, xs = np.nonzero(m)
    pts = np.stack([xs, ys], 1)
    casca = pts[ConvexHull(pts).vertices]
    im = Image.new("L", e.size, 0)
    ImageDraw.Draw(im).polygon([tuple(map(int, p)) for p in casca], fill=255)
    return im


def recorte(e, m, nome):
    rgba = e.copy()
    rgba.putalpha(m.filter(ImageFilter.GaussianBlur(1.3)))
    x0, y0, x1, y1 = m.getbbox()
    cx = (x0 - 4, y0 - 4, x1 + 4, y1 + 4)
    rgba = rgba.crop(cx)
    rgba = rgba.resize((round(rgba.width * K), round(rgba.height * K)), Image.LANCZOS)
    rgba.save(f"{SAIDA}/{nome}.webp", quality=90, method=6)
    meio = ((cx[0] + cx[2]) / 2 * K, (cx[1] + cx[3]) / 2 * K)
    print(nome, rgba.size, "centro", tuple(round(v) for v in meio))


def main():
    os.makedirs(SAIDA, exist_ok=True)
    v = Image.open("art/casa/sala-vazia.jpg").convert("RGB")
    e = Image.open("art/casa/sala-enfeitada.jpg").convert("RGB")
    v.resize((1080, 1920), Image.LANCZOS).save(f"{SAIDA}/sala.webp", quality=84, method=6)

    for nome, cubo in CUBOS.items():
        recorte(e, mascara(e, *cubo), f"enfeite_{nome}")

    # Roughly around the star, so that nothing of the beams comes along.
    pts = [(138, 2), (174, 80), (278, 92), (226, 160), (224, 264), (138, 226), (54, 264), (54, 168), (2, 92), (104, 80)]
    im = Image.new("L", e.size, 0)
    ImageDraw.Draw(im).polygon([(((x - 10) / 2 + 476) / K, ((y - 10) / 2 + 462) / K) for x, y in pts], fill=255)
    estrela = np.asarray(im) > 0
    # The star: everything golden around the top (brighter than the beams).
    hsv = np.asarray(e.convert("HSV")).astype(float)
    dif = np.abs(np.asarray(e).astype(float) - np.asarray(v).astype(float)).max(-1)
    yy, xx = np.mgrid[0 : e.height, 0 : e.width]
    m = (np.hypot(xx - 765, yy - 745) < 105) & (dif > 40) & (hsv[..., 1] > 70) & (hsv[..., 2] > 170)
    m = ndimage.binary_fill_holes(ndimage.binary_opening(m, iterations=2)) & estrela
    rot, n = ndimage.label(m)
    m = rot == 1 + int(np.argmax(ndimage.sum(m, rot, range(1, n + 1))))
    recorte(e, Image.fromarray((m * 255).astype(np.uint8)), "estrela")

    a = Image.new("L", e.size, 0)
    ImageDraw.Draw(a).rectangle((ARVORE[0] + 40, ARVORE[1] + 40, ARVORE[2] - 40, ARVORE[3] - 40), fill=255)
    c = e.copy()
    c.putalpha(a.filter(ImageFilter.GaussianBlur(18)))
    c = c.crop(ARVORE)
    c.resize((round(c.width * K), round(c.height * K)), Image.LANCZOS).save(f"{SAIDA}/completa.webp", quality=84, method=6)
    print("completa em", tuple(round(x * K) for x in ARVORE))


if __name__ == "__main__":
    main()
