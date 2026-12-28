"""Oficina dos bichos das quatro terras: peças com cor pintada no vértice e esqueleto por atributo (a pose sai do shader bicho_rig.gdshaderinc).
Cor = albedo sRGB + oclusão. UV = (película, aspereza); no olho, coordenada da faceta; no pelo, altura no fio. UV2 = (tecido 0 corpo 1 pelo 2 olho composto 3 olho de lente, calor).
K0 = pivô 1 + peça, K1 = pivô 2 + peso do 2º osso, K2 = eixo + peso ao longo. Peças: 0 corpo, 1..4 pernas, 5 cabeça, 6 abdômen em arco, 7..9 dobradiças, 10 fita, 11 antena."""
import os, sys, json, numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); from criaturas_base import *; from criaturas_heroi import tab
CAMPOS = ("v", "n", "c", "uv", "uv2", "k0", "k1", "k2")
def cor(*a): return np.asarray(a, F)
def mist(a, b, t): t = np.clip(np.asarray(t, F), 0, 1)[..., None]; return a * (1 - t) + b * t
g2 = lambda x, c, s: np.exp(-((x - c) / s) ** 2)
class Peca:
    def __init__(s, v, f, n, c=None, uv=None, uv2=None, k0=None, k1=None, k2=None, g=None):
        s.g = np.zeros(len(f), bool) if g is None else np.asarray(g, bool); m = len(v); z = lambda k: np.zeros((m, k), F); s.v = np.asarray(v, F); s.f = np.asarray(f, np.uint32); s.n = np.asarray(n, F); s.c = np.ones((m, 4), F) if c is None else np.asarray(c, F); s.uv = z(2) if uv is None else np.asarray(uv, F); s.uv2 = z(2) if uv2 is None else np.asarray(uv2, F); s.k0 = z(4) if k0 is None else np.asarray(k0, F); s.k1 = z(4) if k1 is None else np.asarray(k1, F); s.k2 = z(4) if k2 is None else np.asarray(k2, F)
    def __add__(s, o):
        if o is None: return s
        return Peca(*[np.vstack([s.v, o.v]), np.vstack([s.f, o.f + len(s.v)])] + [np.vstack([getattr(s, k), getattr(o, k)]) for k in CAMPOS[1:]], g=np.concatenate([s.g, o.g]))
    __radd__ = lambda s, o: s if o in (None, 0) else o + s
    def espelho(s):
        g = np.array([-1, 1, 1], F); e = np.array([1, -1, -1], F); k0, k1, k2 = s.k0.copy(), s.k1.copy(), s.k2.copy(); k0[:, :3] *= g; k1[:, :3] *= g; k2[:, :3] *= e; return Peca(s.v * g, s.f[:, ::-1], s.n * g, s.c, s.uv, s.uv2, k0, k1, k2, s.g)
    def par(s): return s + s.espelho()
    def rig(s, cod, piv=(0, 0, 0), peso=0., piv2=(0, 0, 0), peso2=0., eixo=(1, 0, 0)):
        m = len(s.v); u = np.ones(m, F); s.k0 = np.concatenate([np.tile(np.asarray(piv, F), (m, 1)), (u * cod)[:, None]], 1); s.k1 = np.concatenate([np.tile(np.asarray(piv2, F), (m, 1)), (u * peso2)[:, None]], 1); e = np.asarray(eixo, F); e = e / (np.linalg.norm(e) + 1e-9); s.k2 = np.concatenate([np.tile(e, (m, 1)), (u * peso)[:, None]], 1); return s
    def pinta(s, rgb, ao=1., filme=0., rug=.35, tecido=0, calor=0.):
        m = len(s.v); u = np.ones(m, F); s.c = np.concatenate([np.clip(np.broadcast_to(np.asarray(rgb, F), (m, 3)), 0, 1), (u * ao)[:, None]], 1).astype(F); s.uv = np.stack([u * filme, u * rug], 1).astype(F); s.uv2 = np.stack([u * tecido, u * calor], 1).astype(F); return s
def bloco(f, lo, hi, h, pinta, ao=.1, cv=1.):
    """sólido por campo de distância; pinta(v, n, k) -> (rgb, película, aspereza, calor); k = curvatura .5 neutra"""
    m = malha(f, lo, hi, h); a = oclusao(f, m, ao); k = np.clip(.5 + curvatura(f, m, h * 1.5) * .5 * cv, 0, 1); r = pinta(m.v, m.n, k); return Peca(m.v, m.f, m.n).pinta(r[0], a, *r[1:3], 0, r[3] if len(r) > 3 else 0.)
def superf(p, nu, nv, fecha=False):
    """grade p(U,V)->(...,3); devolve peça, U, V"""
    m = grade(p, nu, nv, fecha, 1e-3, 2e-3 if fecha else 1e-3); return Peca(m.v, m.f, m.n), m.uv[:, 0], m.uv[:, 1]
def haste(c, raio, nl=10, ach=(1., 1.), cima=(0, 1, 0), ond=None):
    """tubo varrido ao longo de c; ach = achatamento (lado, cima); ond(t, a) multiplica o raio. devolve peça, t, ângulo"""
    c = np.asarray(c, float); n = len(c); tg = np.gradient(c, axis=0); tg /= np.linalg.norm(tg, axis=1, keepdims=True); N = np.empty_like(c); u = np.asarray(cima, float)
    for i in range(n): u = u - tg[i] * (u @ tg[i]); u /= np.linalg.norm(u) + 1e-9; N[i] = u
    B = np.cross(tg, N); t = np.linspace(0, 1, n); r = tab(t, np.linspace(0, 1, len(raio)), raio) if len(raio) != n else np.asarray(raio); a = np.arange(nl + 1) / nl * 2 * np.pi; T, A = np.meshgrid(t, a, indexing='ij'); R = r[:, None] * (1 if ond is None else ond(T, A)); ax = np.broadcast_to(np.asarray(ach[0]), (n,))[:, None]; ay = np.broadcast_to(np.asarray(ach[1]), (n,))[:, None]
    P = c[:, None] + (np.sin(A) * R * ax)[..., None] * B[:, None] + (np.cos(A) * R * ay)[..., None] * N[:, None]; du = np.gradient(P, axis=0); Q = np.concatenate([P[:, -2:-1], P, P[:, 1:2]], 1); dv = (Q[:, 2:] - Q[:, :-2]); no = np.cross(dv, du); no /= np.linalg.norm(no, axis=-1, keepdims=True) + 1e-12
    if ((P - c[:, None]) * no).sum() < 0: no = -no
    i = np.arange(n * (nl + 1)).reshape(n, nl + 1); p, q, s, w = i[:-1, :-1].ravel(), i[1:, :-1].ravel(), i[1:, 1:].ravel(), i[:-1, 1:].ravel(); f = np.vstack([np.stack([p, q, s], 1), np.stack([p, s, w], 1)]); V_ = P.reshape(-1, 3); N_ = no.reshape(-1, 3); fn = np.cross(V_[f[:, 1]] - V_[f[:, 0]], V_[f[:, 2]] - V_[f[:, 0]])
    if (fn * N_[f].mean(1)).sum() < 0: f = f[:, ::-1]
    return Peca(V_, f, N_), T.ravel(), A.ravel()
def espinho(b, d, comp, r, lados=4):
    d = np.asarray(d, float); d /= np.linalg.norm(d); x = np.cross(d, [.31, .87, .2]); x /= np.linalg.norm(x); y = np.cross(d, x); vs = []; ns = []
    for j in range(lados): a = j / lados * 6.28318; o = x * np.cos(a) + y * np.sin(a); vs.append(np.asarray(b) + o * r); ns.append(o)
    vs.append(np.asarray(b) + d * comp); ns.append(d); f = [[j, (j + 1) % lados, lados] for j in range(lados)]; return Peca(vs, f, ns)
def perna(cod, pts, joelho, raio, pinta, n=30, nl=9, ach=(1., 1.), espinhos=0, comp_e=.1, cor_e=(.05, .04, .03), ond=None, faixa_e=(.45, .85), filme=0.):
    """pts do quadril à ponta; joelho = fração 0..1 no arco. O eixo é o da dobra natural: ângulo positivo fecha."""
    c = curva(pts, 160); L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(c, axis=0), axis=1))]); L /= L[-1]; s = np.unique(np.concatenate([np.linspace(0, 1, n), joelho + np.linspace(-.05, .05, 7)])); s = s[(s >= 0) & (s <= 1)]; q = np.stack([np.interp(s, L, c[:, k]) for k in range(3)], 1); r = tab(s, np.linspace(0, 1, len(raio)), raio)
    jo = np.array([np.interp(joelho, L, c[:, k]) for k in range(3)]); ex = np.cross(jo - c[0], c[-1] - jo); ex = ex / (np.linalg.norm(ex) + 1e-9); p, t0, a = haste(q, r, nl, ach, ex, ond); t = s[(np.arange(len(p.v)) // (nl + 1))]; w2 = suave(joelho - .035, joelho + .035, t); cc = pinta(p.v, p.n, t, a); p.pinta(cc[0], .55 + .45 * suave(0, .2, t), filme if len(cc) < 3 else cc[2], cc[1]); p.rig(cod, c[0], t, jo, w2, ex)
    for i in range(espinhos):
        u = faixa_e[0] + (faixa_e[1] - faixa_e[0]) * (i // 2 + .5) / max(1, (espinhos + 1) // 2); k = int(np.searchsorted(L, u)); tg = c[min(k + 2, 159)] - c[k - 1]; tg /= np.linalg.norm(tg); lado = np.cross(tg, ex) * -1; o = lado + ex * (.55 if i % 2 else -.55) + tg * .75; e = espinho(c[k], o, comp_e + float(np.interp(u, s, r)), comp_e * .13); e.pinta(cor_e, 1, 0, .35); e.rig(cod, c[0], u, jo, float(suave(joelho - .035, joelho + .035, u)), ex); p = p + e
    return p
def olho_composto(c, r, dirc, pinta, n=22, ate=2.2, gira=0.):
    """calota com coordenada plana para as facetas"""
    def p(U, W0): t = U * ate; a = W0 * 2 * np.pi; return np.stack([np.sin(t) * np.cos(a), np.sin(t) * np.sin(a), np.cos(t)], -1)
    b, U, W0 = superf(p, n, n + 9, True); b.n = b.v.copy(); z = np.asarray(dirc, F); z = z / np.linalg.norm(z); x = np.cross(V(0, 1, 0), z); x /= np.linalg.norm(x); y = np.cross(z, x); M = np.stack([x, y, z]); q = b.v @ M; b.uv = np.stack([U * ate * np.cos(W0 * 6.28318 + gira), U * ate * np.sin(W0 * 6.28318 + gira)], 1).astype(F); o = Peca(q * np.asarray(r, F) + np.asarray(c, F), b.f, q / np.asarray(r, F), uv=b.uv); o.n /= np.linalg.norm(o.n, axis=1, keepdims=True); fc = np.cross(o.v[o.f[:, 1]] - o.v[o.f[:, 0]], o.v[o.f[:, 2]] - o.v[o.f[:, 0]])
    if (fc * o.n[o.f].mean(1)).sum() < 0: o.f = o.f[:, ::-1]
    uv = o.uv.copy(); o.pinta(pinta(q, o.v), .45 + .55 * suave(ate, ate * .6, U * ate), tecido=2); o.uv = uv; return o
def olho_lente(c, r, dirc, brilho, n=16):
    """olho de aranha: esfera de vidro; a cor é o brilho do fundo"""
    o = olho_composto(c, r, dirc, lambda q, v: np.tile(cor(*brilho), (len(q), 1)), n, 1.75); uv = o.uv.copy(); o.uv2[:, 0] = 3; o.uv = uv; return o
def pelagem(m, peso, qtd, comp, larg, dir=(0, 0, .5), sem=1, var=.4, tinta=None, bagunca=.35, dobra=.35, seg=1):
    """fios em lâmina: um triângulo cada (ou dois lances, seg=2). Herdam o osso do vértice de onde nascem. Ordem sorteada: os níveis de detalhe usam só os primeiros."""
    g = np.random.default_rng(sem); a, b, c = m.v[m.f[:, 0]], m.v[m.f[:, 1]], m.v[m.f[:, 2]]; ar = np.linalg.norm(np.cross(b - a, c - a), axis=1) * peso[m.f].mean(1); k = g.choice(len(ar), qtd, p=ar / ar.sum()); w = g.dirichlet([1, 1, 1], qtd).astype(F); it = m.f[k]; mix = lambda x: (x[it] * w[..., None]).sum(1); p = mix(m.v); n = mix(m.n); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
    d = dir(p, n) if callable(dir) else np.asarray(dir, F)[None]; mecha = np.stack([ruido(p, 9.), ruido(p + 5.1, 9.), ruido(p - 3.7, 9.)], 1); e = n + d + g.normal(0, bagunca * .55, (qtd, 3)) + mecha * bagunca * .9; e /= np.linalg.norm(e, axis=1, keepdims=True); L = (comp(p) if callable(comp) else comp) * (peso[it] * w).sum(1) ** .5 * (1 + var * g.uniform(-1, 1, qtd)); L = L[:, None]; x = np.cross(e, g.normal(0, 1, (qtd, 3))); x /= np.linalg.norm(x, axis=1, keepdims=True) + 1e-9; W = larg * g.uniform(.7, 1.3, (qtd, 1)); base = p - n * larg; col = mix(m.c[:, :3]) if tinta is None else tinta(p, g); col = np.clip(col * g.uniform(.86, 1.14, (qtd, 1)), 0, 1); ns = n * .8 + e * .6; ns /= np.linalg.norm(ns, axis=1, keepdims=True)
    if seg == 1: vs = [base - x * W, base + x * W, base + e * L]; al = [0., 0., 1.]; tr = [[0, 1, 2]]
    else: e2 = e + d * dobra; e2 /= np.linalg.norm(e2, axis=1, keepdims=True); me = base + e * L * .5; vs = [base - x * W, base + x * W, me - x * W * .75, me + x * W * .75, me + e2 * L * .5]; al = [0., 0., .5, .5, 1.]; tr = [[0, 1, 3], [0, 3, 2], [2, 3, 4]]
    nv = len(vs); f = (np.array(tr)[None] + np.arange(qtd)[:, None, None] * nv).reshape(-1, 3); R = lambda z: np.repeat(z, nv, 0); j = it[np.arange(qtd), w.argmax(1)]; o = Peca(np.stack(vs, 1).reshape(-1, 3), f, R(ns), k0=R(m.k0[j]), k1=R(m.k1[j]), k2=R(m.k2[j])); h = np.tile(al, qtd).astype(F); o.c = np.concatenate([R(col), R(mix(m.c[:, 3:4]))], 1).astype(F); o.uv = np.stack([h, R(g.random((qtd, 1)))[:, 0]], 1).astype(F); o.uv2 = np.stack([np.ones(len(h)), np.zeros(len(h))], 1).astype(F); return o
def pelame(m, peso, qtd, comp, larg, *r, grosso=3.2, **q):
    """pelo fino para perto e, para longe, um décimo de fios bem mais grossos"""
    a = pelagem(m, peso, qtd, comp, larg, *r, **q); b = pelagem(m, peso, max(40, qtd // 10), comp, larg * grosso, *r, **q); b.g[:] = True; return a + b
def asa(comp, frente, tras, raiz, idx, copias, varrida=0., arco=.05, nu=15, nv=7, onda=.05, leque=None, uvy=(0, 1)):
    """lâmina de asa no plano XZ a partir da raiz, para +X; frente/tras = [(u, z)...]. K0 = raiz + lado*(índice+1); K1.w = quanto gira ao recolher; UV2 = (cópia 0..1, índice)"""
    def p(U, W0):
        if leque: an = leque[0] + (leque[1] - leque[0]) * W0; r = comp * U * (1 - .10 * np.abs(np.sin(W0 * np.pi * 7)) * U ** 4) * tab(W0, [0, .25, .6, 1], [1, 1.0, .94, .78]); return np.stack([r * np.cos(an), onda * comp * np.sin(W0 * np.pi * 14) * U * .35 + arco * comp * U * (1 - U), r * np.sin(an)], -1)
        fr = tab(U, *zip(*frente)); tr = tab(U, *zip(*tras)); cd = tr - fr; return np.stack([U * comp, onda * cd * np.sin(W0 * 9) * U + arco * comp * U * U, fr + cd * W0 + varrida * U * comp], -1)
    b, U, W0 = superf(p, nu, nv); r = None
    for i in range(copias):
        k = len(b.v); m = Peca(b.v + np.asarray(raiz, F), b.f, b.n, uv=np.stack([U, uvy[0] + (uvy[1] - uvy[0]) * W0], 1), uv2=np.tile([[i / max(copias - 1, 1), idx]], (k, 1))); m.k0 = np.tile(np.array([*raiz, idx + 1.], F), (k, 1)); m.k1 = np.zeros((k, 4), F); m.k1[:, 3] = (1 - W0) if leque else 1.
        r = m if r is None else r + m
    e = r.espelho(); e.k0[:, 3] *= -1; return r + e
def baralha(f):
    """sorteia a ordem dos fios (faces seguidas que dividem vértices são o mesmo fio)"""
    a = f.min(1); b = np.maximum.accumulate(f.max(1)); novo = np.concatenate([[True], a[1:] > b[:-1]]); fio = np.cumsum(novo) - 1; o = np.random.default_rng(1).permutation(fio[-1] + 1); return f[np.argsort(o[fio], kind="stable")]
def grava(caminho, bichos):
    """bichos: {nome: {superfície: Peca}} -> .bin + .json para bichos_assar.gd"""
    b = bytearray(); d = {}
    def poe(a): o = len(b); b.extend(a.tobytes()); return [o, len(b) - o]
    for nome, sup in bichos.items():
        d[nome] = []
        for s, m in sup.items():
            fino = 0
            if s == "pelo": fino = int((~m.g).sum()) * 3; m.f = np.vstack([baralha(m.f[~m.g])] + ([baralha(m.f[m.g])] if m.g.any() else []))
            d[nome].append({"n": s, "fino": fino, "V": poe(m.v.astype('<f4')), "N": poe(m.n.astype('<f4')), "C": poe((np.clip(m.c, 0, 1)).astype('<f4')), "UV": poe(m.uv.astype('<f4')), "UV2": poe(m.uv2.astype('<f4')), "K0": poe(m.k0.astype('<f2')), "K1": poe(m.k1.astype('<f2')), "K2": poe(m.k2.astype('<f2')), "I": poe(m.f[:, ::-1].astype('<u4'))}); print(f"  {nome:10s} {s:6s} {len(m.f):7d} tri {len(m.v):7d} vert")
    open(caminho + ".bin", "wb").write(bytes(b)); json.dump(d, open(caminho + ".json", "w")); print(caminho, len(b) // 1024, "KB")
