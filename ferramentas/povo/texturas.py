"""Texturas do povo, todas desenhadas aqui -> assets/texturas/. Gravura = distância até a linha (0,5 na beira), para o traço ficar nítido de qualquer distância.
heroi_gravura.png: R élitro (UV), G dorso (|x|, z), B arabesco ladrilhável, A faixas de membro (ângulo, altura)."""
import os, numpy as np, cv2; from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as gf
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "texturas"); S = 2048
class Tela:
    def __init__(s, w=S, h=S, ax=1., lad=False): s.a = np.zeros((h, w), np.uint8); s.w, s.h, s.ax, s.lad = w, h, ax, lad
    def linha(s, pts, e=7, fino=None):
        """pts em 0..1; espessura em pixels da tela de 2048; fino = espessura na ponta"""
        p = np.asarray(pts, float); n = len(p); des = [(0, 0)] if not s.lad else [(i, j) for i in (-1, 0, 1) for j in (-1, 0, 1)]
        for ox, oy in des:
            for k in range(n - 1):
                g = e if fino is None else e + (fino - e) * k / max(n - 2, 1); a, b = p[k] + (ox, oy), p[k + 1] + (ox, oy); cv2.line(s.a, (int(a[0] * s.w * 16), int(a[1] * s.h * 16)), (int(b[0] * s.w * 16), int(b[1] * s.h * 16)), 255, max(1, int(round(g))), cv2.LINE_8, 4)
    def ponto(s, c, r):
        for ox, oy in ([(0, 0)] if not s.lad else [(i, j) for i in (-1, 0, 1) for j in (-1, 0, 1)]): cv2.ellipse(s.a, (int((c[0] + ox) * s.w), int((c[1] + oy) * s.h)), (int(r), int(r * s.ax)), 0, 0, 360, 255, -1)
    def circ(s, c, r, e=7, a0=0., a1=6.2832): t = np.linspace(a0, a1, 90); s.linha(np.stack([c[0] + np.cos(t) * r, c[1] + np.sin(t) * r * s.ax * s.w / s.h], 1), e)
    def voluta(s, c, r, ang, giro=1, voltas=1.6, e=8, cauda=None):
        """espiral que nasce no ponto cauda (se houver) e enrola em c"""
        t = np.linspace(0, 1, 90); th = ang + giro * t * voltas * 6.2832; q = r * (1 - t) ** .75 + r * .10; p = np.stack([c[0] + np.cos(th) * q, c[1] + np.sin(th) * q * s.ax * s.w / s.h], 1)
        if cauda is not None: a = np.asarray(cauda, float); d = p[0] - a; tg = p[1] - p[0]; tg /= np.linalg.norm(tg) + 1e-9; m = p[0] - tg * np.linalg.norm(d) * .55; u = np.linspace(0, 1, 40)[:, None]; p = np.vstack([(1 - u) ** 2 * a + 2 * u * (1 - u) * m + u * u * p[0], p])
        s.linha(p, e, e * .6); s.ponto(p[-1], e * .9)
    def dist(s, alc=26):
        m = s.a > 0
        if s.lad: m = np.pad(m, 64, mode="wrap")
        d = np.where(m, edt(m), -edt(~m)); d = d[64:-64, 64:-64] if s.lad else d; return np.clip(.5 + d / (2 * alc), 0, 1).reshape(1024, S // 1024, 1024, S // 1024).mean((1, 3))
def cat(p, n=60):
    from scipy.interpolate import splprep, splev; p = np.asarray(p, float); k = min(3, len(p) - 1); tck, _ = splprep(p.T, s=0, k=k); return np.stack(splev(np.linspace(0, 1, n), tck), 1)
def elitro():
    t = Tela(ax=1.5) # x = ao longo, y = do meio para fora
    for v, e in ((.045, 9), (.075, 5), (.925, 9), (.895, 5)): u = np.linspace(.03, .93, 60); t.linha(np.stack([u, v + (.5 - v) * np.clip((u - .72) / .28, 0, 1) ** 2.2], 1), e)
    c = (.155, .47); t.circ(c, .040, 9); t.circ(c, .054, 5); t.ponto(c, 26)
    for i in range(16): a = i / 16 * 6.2832; L = .104 if i % 2 == 0 else .083; t.linha([(c[0] + np.cos(a) * .064, c[1] + np.sin(a) * .064 * 1.5), (c[0] + np.cos(a) * L, c[1] + np.sin(a) * L * 1.5)], 13 if i % 2 == 0 else 8, 2)
    t.linha(cat([(.262, .47), (.42, .455), (.60, .49), (.78, .47), (.95, .50)]), 10, 4)
    for x, l, g, r in ((.30, -1, 1, .040), (.30, 1, -1, .040), (.44, -1, 1, .037), (.44, 1, -1, .037), (.575, -1, 1, .032), (.575, 1, -1, .032), (.70, -1, 1, .025), (.70, 1, -1, .025), (.80, -1, 1, .017), (.80, 1, -1, .017)): t.voluta((x + .075, .47 + l * r * 4.0), r, -1.57 * l + 3.14 * 0, g, 1.35, 8, (x, .468)); t.linha(cat([(x + .02, .47 + l * .012), (x + .055, .47 + l * r * 1.1), (x + .115, .47 + l * r * 1.6)], 24), 7, 2)
    for i in range(20): u = .06 + i * .040; t.ponto((u, .118 + (.5 - .118) * max(0, (u - .72) / .28) ** 2.2), 5); t.ponto((u, .855 + (.5 - .855) * max(0, (u - .72) / .28) ** 2.2), 5)
    return t.dist()
def dorso():
    t = Tela(ax=.72) # x = |x| / .36, y = (z + .36) / .5
    c = (0., .43); t.circ(c, .105, 10); t.circ(c, .135, 5); t.circ(c, .050, 7)
    for i in range(17): a = -1.5708 + i / 16 * 3.1416; L = .285 if i % 2 == 0 else .225; t.linha([(np.cos(a) * .155, c[1] + np.sin(a) * .155 * .72), (np.cos(a) * L, c[1] + np.sin(a) * L * .72)], 15 if i % 2 == 0 else 9, 2)
    t.linha(cat([(.08, .10), (.28, .115), (.42, .18), (.50, .32), (.56, .50), (.72, .72), (.92, .88)]), 9); t.linha(cat([(.08, .13), (.27, .145), (.39, .205), (.465, .33), (.525, .51), (.68, .735), (.90, .905)]), 5)
    t.linha(cat([(.06, .80), (.22, .79), (.38, .74), (.52, .73), (.66, .80)]), 8); t.linha(cat([(.52, .73), (.46, .62), (.40, .52)]), 8, 6); t.voluta((.395, .435), .046, 1.6, 1, 1.5, 8, (.42, .56)); t.voluta((.345, .235), .036, -1.0, -1, 1.4, 7, (.20, .165)); t.voluta((.47, .625), .030, .6, 1, 1.3, 7, (.40, .738)); t.voluta((.20, .690), .038, 1.9, 1, 1.4, 7, (.34, .752)); t.voluta((.08, .700), .030, 1.4, -1, 1.3, 6, (.18, .795)); t.voluta((.66, .580), .034, 2.6, -1, 1.4, 7, (.575, .53))
    for k in range(9): t.ponto((.10 + k * .035, .168 + .0035 * k * k * .35), 5)
    return t.dist()
def arabesco():
    t = Tela(lad=True) # duas ramas onduladas, com volutas alternadas
    for y0, f in ((.25, 0.), (.75, 1.5708)):
        x = np.linspace(0, 1, 121); y = y0 + .075 * np.sin(x * 12.5664 + f); t.linha(np.stack([x, y], 1), 9)
        for k in range(4):
            xc = (k + .5 - f / 3.1416) / 4 + .0; s = 1 if np.sin(xc * 12.5664 + f) < 0 else -1; yc = y0 + s * .055; xa = xc - .135; ya = y0 + .075 * np.sin(xa * 12.5664 + f); t.voluta((xc + .012, yc + s * .012), .062, -1.57 * s, s, 1.7, 8, (xa, ya))
            for q in range(3): a = s * (1.0 + q * .5); t.linha([(xc + .012 + np.cos(a) * .078, yc + s * .012 + np.sin(a) * .078), (xc + .012 + np.cos(a) * .108, yc + s * .012 + np.sin(a) * .108)], 8, 2)
            t.ponto((xc - .10, yc + s * .045), 7); t.ponto((xc - .125, yc + s * .075), 5)
    return t.dist()
def faixas():
    t = Tela(lad=True)
    for y in (.10, .135, .46, .495, .86, .895): t.linha([(0, y), (1, y)], 8 if y in (.10, .495, .86) else 4)
    for k in range(6): x = k / 6; t.linha([(x, .17), (x + 1 / 12, .43), (x + 1 / 6, .17)], 8); t.ponto((x + 1 / 12, .27), 9); t.ponto((x, .36), 6)
    for k in range(4): x = (k + .5) / 4; t.circ((x, .675), .045, 7); t.ponto((x, .675), 14); [t.linha([(x + np.cos(a) * .058, .675 + np.sin(a) * .058), (x + np.cos(a) * .10, .675 + np.sin(a) * .10)], 9, 2) for a in np.arange(12) / 12 * 6.2832]
    return t.dist()
def sinais():
    """LUMEEIRO na escrita dos besouros: chifre, asa, sol e raiz. Distância à linha, uma linha de oito sinais"""
    t = Tela(2048, 512, ax=1.); q = lambda i, x, y: ((i + .5 + x * .40) / 8, .5 - y * .36); L = lambda i, p, e=17, f=None: t.linha(cat([q(i, *a) for a in p], 40) if len(p) > 2 else [q(i, *a) for a in p], e, f); P = lambda i, x, y, r=15: t.ponto(q(i, x, y), r)
    L(0, [(-.5, 1), (-.62, .2), (-.35, -.6), (.65, -.9)], 20, 5); P(0, .25, .15); L(0, [(-.55, .1), (-.95, .45)], 13, 4)
    L(1, [(-.75, .95), (-.6, -.2), (0, -.8), (.6, -.2), (.75, .95)], 18); L(1, [(0, -.3), (0, .85)], 13, 4); P(1, 0, -.45, 11)
    L(2, [(-.85, -.95), (-.75, .3), (-.35, .85), (0, .1)], 18); L(2, [(.85, -.95), (.75, .3), (.35, .85), (0, .1)], 18); L(2, [(0, .1), (0, -.7)], 12, 4)
    for i in (3, 4): L(i, [(-.45, 1), (-.62, 0), (-.45, -1)], 19); L(i, [(-.55, .75), (.1, .95), (.7, .7)], 14, 4); L(i, [(-.6, .0), (.05, .15), (.6, -.05)], 14, 4); L(i, [(-.55, -.75), (.1, -.7), (.7, -.95)], 14, 4); P(i, .55, .35 if i == 3 else -.42, 11)
    L(5, [(0, -1), (.05, 0), (0, .45)], 19, 9); P(5, 0, .78, 21); [L(5, [(np.cos(a) * .42, .78 + np.sin(a) * .30), (np.cos(a) * .70, .78 + np.sin(a) * .50)], 11, 4) for a in np.linspace(-.4, 3.54, 6)]
    L(6, [(-.55, -1), (-.5, 0), (-.45, .7), (.1, .95), (.55, .55), (.35, .05), (-.05, .12), (.02, .45)], 17, 8); L(6, [(-.05, -.05), (.3, -.55), (.75, -.95)], 16, 5)
    t.circ(q(7, 0, 0), .044, 18); t.circ(q(7, 0, 0), .020, 11); [t.linha([(q(7, 0, 0)[0] + np.cos(a) * .050, .5 + np.sin(a) * .050 * 4), (q(7, 0, 0)[0] + np.cos(a) * .0585, .5 + np.sin(a) * .0585 * 4)], 11, 4) for a in np.arange(8) / 8 * 6.2832]
    m = t.a > 0; d = np.where(m, edt(m), -edt(~m)); return np.clip(.5 + d / 40, 0, 1).reshape(128, 4, 512, 4).mean((1, 3))
def grava(n, a, q=None): cv2.imwrite(os.path.join(D, n), (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)[..., [2, 1, 0, 3] if a.shape[-1] == 4 else [2, 1, 0]]); print(n, a.shape, os.path.getsize(os.path.join(D, n)) // 1024, "KB")
if __name__ == "__main__":
    import sys; o = sys.argv[1:] or ["gravura"]
    if "sinais" in o: cv2.imwrite(os.path.join(D, "estatua_sinais.png"), (sinais() * 255).astype(np.uint8))
    if "gravura" in o: g = np.dstack([elitro(), dorso(), arabesco(), faixas()]); grava("heroi_gravura.png", g); cv2.imwrite("/tmp/grav.png", (np.hstack([(g[..., k] > .5) * 255. for k in range(4)])).astype(np.uint8)[::2, ::2])
