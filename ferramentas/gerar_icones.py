#!/usr/bin/env python3
"""Desenha os ícones da interface e grava duas folhas em assets/interface:
icones.png (branco com alfa, para teclas, marcadores e menus) e icones_sdf.png (distância, para gravar no élitro).
Precisa de numpy, scipy, Pillow e rsvg-convert. Grade de 6 colunas, na ordem de NOMES."""
import math, os, subprocess, tempfile, io
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt as edt

W = 'fill="#fff"'; K = 'fill="#000"'
def tr(d, w=4, c="#fff", cap="round"): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="{cap}" stroke-linejoin="round"/>'
def ch(d, c="#fff"): return f'<path d="{d}" fill="{c}"/>'
def ci(x, y, r, c="#fff"): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>'
def an(x, y, r, w=4, c="#fff"): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="none" stroke="{c}" stroke-width="{w}"/>'
def giro(s, a, x=50, y=50): return f'<g transform="rotate({a} {x} {y})">{s}</g>'
def pol(a, r, x=50, y=50): a = math.radians(a - 90); return x + math.cos(a) * r, y + math.sin(a) * r
def gota(x, y, r, comp, a=0):  # gota com a ponta para cima
    return giro(ch(f"M{x} {y-comp} C{x+r*.35} {y-comp*.45} {x+r} {y-r*.55} {x+r} {y} A{r} {r} 0 0 1 {x-r} {y} C{x-r} {y-r*.55} {x-r*.35} {y-comp*.45} {x} {y-comp}Z"), a, x, y)

def chifre():
    # besouro-rinoceronte de frente: o chifre grande se abre em forquilha, os dois do peito fecham em pinça
    s = ch("M44.5 66 C45.5 50 46 40 44.5 31 C42 23 35 18.5 27 18 C31 11 40 10.5 45.5 15.5 C47.5 17.5 49 20 50 23 C51 20 52.5 17.5 54.5 15.5 C60 10.5 69 11 73 18 C65 18.5 58 23 55.5 31 C54 40 54.5 50 55.5 66Z")
    s += ch("M50 58 C66 58 80 66 84 80 C78 92 64 96 50 96 C36 96 22 92 16 80 C20 66 34 58 50 58Z")
    for d in (1, -1):
        s += ch(f"M{50+d*33} 78 C{50+d*44} 66 {50+d*42} 48 {50+d*25} 36 C{50+d*29} 49 {50+d*28} 58 {50+d*18} 66Z")
        s += tr(f"M{50+d*7} 68 C{50+d*18} 70 {50+d*27} 74 {50+d*31} 81", 2.6, "#000") + ci(50 + d * 15.5, 81, 4.4, "#000")
        s += tr(f"M{50+d*4} 91 C{50+d*12} 91 {50+d*18} 90 {50+d*24} 87.5", 2.4, "#000")
    return s + tr("M50 30 L50 62", 2.4, "#000")
def asa():
    s = ch("M8 74 C14 50 36 20 66 12 C82 8 94 16 92 32 C89 54 62 74 34 80 C24 82 14 81 8 74Z")
    s += ch("M14 74 C20 54 40 27 67 18.5 C79 15 87.5 20 86 32 C83 50 60 68 34 74.5 C26 76.5 19 77 14 74Z", "#000")
    s += tr("M10 75 C30 56 50 38 82 21", 3.2) + tr("M10 75 C34 62 60 50 86 34", 3) + tr("M10 75 C32 70 56 62 76 50", 2.8)
    s += tr("M36 53 L43 63", 2.2) + tr("M50 41 L58 53.5", 2.2) + tr("M64 31 L73 43", 2.2) + tr("M52 60 L56 66", 2.2) + tr("M34 41 L40 48", 2.2) + tr("M50 27 L56 36", 2.2) + tr("M66 47 L70 54", 2.2)
    s += ci(10, 76, 4.6)
    return s
def lanterna():
    # abdome do vaga-lume: três anéis e a luz embaixo
    s = ch("M50 6 C66 6 76 16 77 30 L23 30 C24 16 34 6 50 6Z")
    s += ch("M22.4 35 L77.6 35 C78 41 77 46.5 75 51.5 L25 51.5 C23 46.5 22 41 22.4 35Z")
    s += ch("M27.2 56.5 L72.8 56.5 C67 68 58 74 50 76 C42 74 33 68 27.2 56.5Z")
    s += tr("M50 10 L50 26", 2.4, "#000")
    for a, r0, r1 in ((180, 34, 45), (152, 35, 45), (208, 35, 45), (126, 37, 46), (234, 37, 46)):
        x0, y0 = pol(a, r0, 50, 50); x1, y1 = pol(a, r1, 50, 50); s += tr(f"M{x0:.1f} {y0:.1f}L{x1:.1f} {y1:.1f}", 3.6)
    return s
def carapaca():
    s = ch("M50 30 C70 30 82 42 82 60 C82 78 66 92 50 96 C34 92 18 78 18 60 C18 42 30 30 50 30Z")
    s += tr("M50 32 L50 95", 2.8, "#000")
    for d in (1, -1):
        for k, (a, b) in enumerate(((10, 7), (19, 13.5), (26.5, 19))):
            s += tr(f"M{50+d*a} {36+k*3.4} C{50+d*(a+3)} {54} {50+d*(a+1)} {74-k*2} {50+d*b*.62:.1f} {88-k*5}", 1.9, "#000")
    s += ch("M50 9 C63 9 72 16 75 28 C67 25 59 24 50 24 C41 24 33 25 25 28 C28 16 37 9 50 9Z")
    s += tr("M43 9 C40 5 36 3 31 4", 2.6) + tr("M57 9 C60 5 64 3 69 4", 2.6)
    return s
def nova():
    s = ci(50, 50, 11.5)
    for i in range(16):
        a = i * 22.5; long = i % 2 == 0; r1 = 46 if i % 4 == 0 else (39 if long else 29); w = 3.0 if long else 1.9; r0 = 17.5
        x0, y0 = pol(a, r1); xa, ya = pol(a - w * 57 / 22, r0 + 2); xb, yb = pol(a + w * 57 / 22, r0 + 2); xc, yc = pol(a, r0)
        s += ch(f"M{x0:.2f} {y0:.2f}L{xa:.2f} {ya:.2f}Q{xc:.2f} {yc:.2f} {xb:.2f} {yb:.2f}Z")
    return s
def faisca():
    # fagulha em voo: a luz na frente e o rastro atrás
    s = giro(ch("M66 6 C67.5 22 74 28.5 92 32 C74 35.5 67.5 42 66 60 C64.5 42 58 35.5 40 32 C58 28.5 64.5 22 66 6Z"), 0)
    s += ch("M8 92 C22 72 34 58 49 45 C52 46.5 53.5 48 55 51 C42 66 28 78 8 92Z")
    s += tr("M10 66 C17 56 25 48 33 41", 3.4) + tr("M34 90 C44 83 52 75 59 67", 3.4)
    return s + ci(87, 13, 3.6) + ci(86, 55, 2.6)
def ima():
    # duas antenas em ferradura puxam gotas de luz
    s = tr("M25 34 L25 58 A25 25 0 0 0 75 58 L75 34", 13, cap="butt")
    s += ch("M18.5 15 C18.5 11 31.5 11 31.5 15 L31.5 28 L18.5 28Z") + ch("M68.5 15 C68.5 11 81.5 11 81.5 15 L81.5 28 L68.5 28Z")
    return s + gota(50, 57, 6.4, 13, 180) + gota(50, 35, 4.8, 10, 180) + gota(50, 17, 3.5, 7.5, 180)
def vento():
    s = tr("M8 40 C28 34 44 46 62 40 C76 35 78 18 66 15 C57 13 52 22 58 27", 5)
    s += tr("M8 56 C30 50 52 62 74 55 C90 50 94 66 84 71 C77 74 71 68 75 63", 5)
    s += tr("M16 72 C28 68 38 74 50 72 C60 70 64 82 56 86 C51 88 47 84 49 81", 4.2)
    s += tr("M14 26 C22 23 30 27 40 26", 3.6)
    return s
def sombra():
    # folha cobrindo a luz
    s = an(62, 36, 24, 4)
    for a in (0, 45, 90, 135):
        x0, y0 = pol(a - 20, 29.5, 62, 36); x1, y1 = pol(a - 20, 36, 62, 36); s += tr(f"M{x0:.1f} {y0:.1f}L{x1:.1f} {y1:.1f}", 3.4)
    f = "M10 90 C6 56 24 34 66 30 C74 62 50 88 10 90Z"
    s += f'<path d="{f}" fill="#fff" stroke="#000" stroke-width="7" stroke-linejoin="round"/>' + ch(f)
    s += tr("M11 89 C24 72 40 54 60 37", 2.8, "#000")
    for a, b in ((26, 71), (36, 59), (46, 48.5)):
        s += tr(f"M{a} {b} C{a+1} {b-6} {a+1} {b-11} {a-1} {b-16}", 2, "#000") + tr(f"M{a} {b} C{a+7} {b+1} {a+13} {b+2} {a+18} {b+1}", 2, "#000")
    return s
def brasa():
    s = ch("M52 4 C56 20 78 32 78 58 C78 78 66 94 50 94 C34 94 22 80 22 62 C22 50 28 42 34 34 C36 42 39 45 43 46 C41 30 44 16 52 4Z")
    s += ch("M51 44 C54 54 65 60 65 72 C65 82 58 88 50 88 C42 88 35.5 82 35.5 73 C35.5 66 39 62 42 58 C43.5 62 45 63.5 47.5 64 C46.5 57 48 50 51 44Z", "#000")
    s += ch("M50 66 C52 72 57.5 74 57.5 79 C57.5 83.5 54 85.5 50 85.5 C46 85.5 42.8 83 42.8 79 C42.8 75 48 72 50 66Z")
    return s
def leque():
    s = ""
    for a, k in ((0, 1.0), (-38, .78), (38, .78)):
        f = ch(f"M50 {92-84*k:.1f} C{50+7*k:.1f} {92-62*k:.1f} {50+6.5*k:.1f} {92-40*k:.1f} 50 {92-26*k:.1f} C{50-6.5*k:.1f} {92-40*k:.1f} {50-7*k:.1f} {92-62*k:.1f} 50 {92-84*k:.1f}Z") + tr(f"M50 {92-19*k:.1f} L50 {92-13*k:.1f}", 3.6)
        s += giro(f, a, 50, 92)
    return s + ci(50, 91, 6.5) + ci(26, 17, 2.8) + ci(74, 17, 2.8)
def escudo():
    s = ch("M50 6 C62 14 76 18 88 18 C90 48 80 78 50 95 C20 78 10 48 12 18 C24 18 38 14 50 6Z") + ch("M50 15 C60 21.5 70 25 80 26 C80.5 49 72 71 50 85.5 C28 71 19.5 49 20 26 C30 25 40 21.5 50 15Z", "#000")
    s += ch("M50 24 C58 29 65 31.5 72.5 32.5 C72 50 65.5 65 50 76.5Z") + tr("M42 31 C36 34 32 35 28.5 35.5 C29 50 33 61 42 69.5", 3.6)
    return s
def companheira():
    s = an(50, 50, 39, 3.4); s += ch("M50 0 A50 50 0 0 1 100 50 L50 50Z", "#000")
    s += ci(40, 58, 15) + tr("M40 38 L40 34", 3.4) + tr("M20 58 L16 58", 3.4) + tr("M26 44 L23 41", 3.4) + tr("M26 72 L23 75", 3.4) + tr("M40 78 L40 82", 3.4) + tr("M54 72 L57 75", 3.4)
    s += ci(76, 24, 9) + ch("M70 17 C58 6 50 8 48 14 C52 20 62 22 70 21Z") + ch("M79 16 C80 4 88 0 93 3 C95 10 90 17 83 19Z")
    return s
def perfura():
    s = an(62, 38, 20, 4.4) + '<path d="M4 96 L80 20" stroke="#000" stroke-width="15"/>'
    s += ch("M95 5 C92 22 84 34 70 42 L58 30 C66 16 78 8 95 5Z") + ch("M60 34 L66 40 C48 62 28 80 6 94 C20 72 38 52 60 34Z")
    return s
def folego():
    s = ""
    for dx, w in ((0, 1.0), (30, .92)):
        s += ch(f"M{12+dx} 14 C{34+dx} 24 {52+dx} 36 {62+dx} 50 C{52+dx} 64 {34+dx} 76 {12+dx} 86 C{24+dx} 72 {30+dx} 62 {31+dx} 50 C{30+dx} 38 {24+dx} 28 {12+dx} 14Z") if dx == 0 else f'<path d="M{12+dx} 14 C{34+dx} 24 {52+dx} 36 {62+dx} 50 C{52+dx} 64 {34+dx} 76 {12+dx} 86 C{24+dx} 72 {30+dx} 62 {31+dx} 50 C{30+dx} 38 {24+dx} 28 {12+dx} 14Z" fill="#fff" stroke="#000" stroke-width="7" stroke-linejoin="round"/>'
    return s
def eco():
    s = "".join(giro(ch("M50 3 L52.6 14 L47.4 14Z") if i % 2 else ch("M50 1 L53.4 17 L46.6 17Z"), i * 30) for i in range(12))
    return s + ch("M50 80 C30 65 23 54 24.5 43 C26 33 34 28 41 30 C45.5 31.3 48.5 34.5 50 38.5 C51.5 34.5 54.5 31.3 59 30 C66 28 74 33 75.5 43 C77 54 70 65 50 80Z")
def flor():
    # bromélia vista de frente: folhas em roseta e o lampião no meio
    s = ""
    for i in range(8):
        a = i * 45; L = 46 if i % 2 == 0 else 38; w = 8.4 if i % 2 == 0 else 6.6
        s += giro(ch(f"M50 {50-L} C{50+w} {50-L*.62:.1f} {50+w} {50-L*.42:.1f} {50+3.2} {50-15.5} L{50-3.2} {50-15.5} C{50-w} {50-L*.42:.1f} {50-w} {50-L*.62:.1f} 50 {50-L}Z"), a)
    return s + ci(50, 50, 10.5)
def ferrao(): return ch("M50 6 C56 34 66 58 80 80 C68 73 59 71 50 71 C41 71 32 73 20 80 C34 58 44 34 50 6Z") + ch("M50 78 C56 78 61 80 65 84 C58 85 53 89 50 95 C47 89 42 85 35 84 C39 80 44 78 50 78Z")
def objetivo(): return ch("M50 6 C54 30 70 46 94 50 C70 54 54 70 50 94 C46 70 30 54 6 50 C30 46 46 30 50 6Z")
def perigo(): return an(50, 50, 40, 6) + ch("M50 22 C57 22 57 30 55 42 L53 58 C52.5 61 47.5 61 47 58 L45 42 C43 30 43 22 50 22Z") + ci(50, 71, 5.4)
def seta(): return ch("M50 12 C58 34 70 54 88 72 C74 66 62 63 50 63 C38 63 26 66 12 72 C30 54 42 34 50 12Z")
def rato(lado=0, roda=False):
    s = f'<rect x="24" y="8" width="52" height="84" rx="26" fill="none" stroke="#fff" stroke-width="5"/>' + tr("M24 42 L76 42", 4, cap="butt")
    s += tr("M50 10 L50 42", 4, cap="butt")
    if lado < 0: s += ch("M24 42 L24 34 A26 26 0 0 1 50 8 L50 42Z")
    if lado > 0: s += ch("M76 42 L76 34 A26 26 0 0 0 50 8 L50 42Z")
    return s
def rato_move(): return rato() + tr("M4 50 L14 50", 0.1)
def analogico(): return an(50, 50, 38, 5) + ci(50, 50, 20) + "".join(giro(ch("M50 1 L56 8.5 L44 8.5Z"), a) for a in (0, 90, 180, 270))
def direcional(): return ch("M36 10 Q36 6 40 6 L60 6 Q64 6 64 10 L64 36 L90 36 Q94 36 94 40 L94 60 Q94 64 90 64 L64 64 L64 90 Q64 94 60 94 L40 94 Q36 94 36 90 L36 64 L10 64 Q6 64 6 60 L6 40 Q6 36 10 36 L36 36Z") + ci(50, 50, 8, "#000")
def ps_x(): return tr("M26 26 L74 74 M74 26 L26 74", 9)
def ps_o(): return an(50, 50, 28, 9)
def ps_q(): return '<rect x="25" y="25" width="50" height="50" rx="2" fill="none" stroke="#fff" stroke-width="9"/>'
def ps_t(): return tr("M50 21 L79 71 L21 71Z", 9)
def voltar(): return tr("M64 18 L32 50 L64 82", 10)
def certo(): return tr("M18 54 L41 76 L83 26", 10)
def estrela_guia(): return ci(50, 50, 30) + an(50, 50, 44, 4)
def onda(): return tr("M10 66 C24 30 34 30 44 50 C54 70 66 70 90 32", 8)
def cursor(): return ch("M20 8 L20 84 L40 66 L54 94 L66 88 L53 61 L80 60Z")
def camera(): return ch("M8 30 Q8 24 14 24 L30 24 L37 14 L63 14 L70 24 L86 24 Q92 24 92 30 L92 80 Q92 86 86 86 L14 86 Q8 86 8 80Z") + ci(50, 53, 22, "#000") + ci(50, 53, 14)

NOMES = {"chifre": chifre, "asa": asa, "lanterna": lanterna, "carapaca": carapaca, "nova": nova, "faisca": faisca,
    "ima": ima, "vento": vento, "sombra": sombra, "brasa": brasa, "flor": flor, "ferrao": ferrao,
    "objetivo": objetivo, "perigo": perigo, "seta": seta, "rato": rato, "rato_e": lambda: rato(-1), "rato_d": lambda: rato(1),
    "analogico": analogico, "direcional": direcional, "ps_x": ps_x, "ps_o": ps_o, "ps_q": ps_q, "ps_t": ps_t,
    "voltar": voltar, "certo": certo, "camera": camera, "leque": leque, "escudo": escudo, "companheira": companheira, "perfura": perfura, "folego": folego, "eco": eco}
GRAVADOS = list(NOMES)[:12] + ["leque", "escudo", "companheira", "perfura", "folego", "eco"]  # os que vão no élitro das cartas
CEL = 384; MARGEM = 32; COL = 6; ESP = 28.0

def desenha(f):
    n = CEL * 4; m = MARGEM * 4; e = (n - 2 * m) / 100
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{n}" height="{n}"><rect width="{n}" height="{n}" fill="#000"/><g transform="translate({m} {m}) scale({e})">{f()}</g></svg>'
    with tempfile.NamedTemporaryFile("w", suffix=".svg", delete=False) as t: t.write(svg)
    png = subprocess.run(["rsvg-convert", t.name], capture_output=True, check=True).stdout; os.unlink(t.name)
    return Image.open(io.BytesIO(png)).convert("L")

def main():
    raiz = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "interface"); os.makedirs(raiz, exist_ok=True)
    lin = -(-len(NOMES) // COL); folha = np.zeros((lin * CEL, COL * CEL, 4), np.uint8); folha[..., :3] = 255; sdf = np.zeros((3 * CEL, COL * CEL), np.uint8)
    for i, (n, f) in enumerate(NOMES.items()):
        g = desenha(f); y, x = i // COL * CEL, i % COL * CEL
        folha[y:y + CEL, x:x + CEL, 3] = np.asarray(g.resize((CEL, CEL), Image.LANCZOS))
        if n in GRAVADOS:
            q = GRAVADOS.index(n); y, x = q // COL * CEL, q % COL * CEL
            b = np.asarray(g) > 127; d = (edt(b) - edt(~b)) / 4.0; d = d.reshape(CEL, 4, CEL, 4).mean((1, 3))
            sdf[y:y + CEL, x:x + CEL] = np.clip(127.5 + d / ESP * 127.5, 0, 255).astype(np.uint8)
    Image.fromarray(folha).save(os.path.join(raiz, "icones.png"), optimize=True); Image.fromarray(sdf).save(os.path.join(raiz, "icones_sdf.png"), optimize=True)
    print(folha.shape, sdf.shape, list(NOMES))
main()
