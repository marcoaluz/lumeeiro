"""Lumeeiro: oficina de malhas. Campos de distância (SDF) -> malha lisa com normal analítica, oclusão e curvatura por vértice -> GLB.
Tudo é gerado aqui, sem arquivo de terceiros. Convenção: frente = -Z, cima = +Y, 1 unidade = altura do herói."""
import json, struct, numpy as np
from skimage.measure import marching_cubes
F = np.float32
def V(*a): return np.array(a, F)
# ---------- campos ----------
def smin(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k; return np.minimum(a, b) - h * h * k * .25
def smax(a, b, k): return -smin(-a, -b, k)
def elip(P, c, r):
    r = np.asarray(r, F); q = P - np.asarray(c, F); k0 = np.sqrt(((q / r) ** 2).sum(-1)); k1 = np.sqrt(((q / (r * r)) ** 2).sum(-1)) + 1e-9
    return np.where(k0 < 1e-4, -r.min(), k0 * (k0 - 1) / k1)
def rot(P, eixo, ang, c=(0, 0, 0)):
    """gira os pontos (inverso do objeto) em torno de c"""
    c = np.asarray(c, F); s, k = np.sin(-ang), np.cos(-ang); q = P - c; x, y, z = q[..., 0], q[..., 1], q[..., 2]
    if eixo == 'x': o = np.stack([x, y * k - z * s, y * s + z * k], -1)
    elif eixo == 'y': o = np.stack([x * k + z * s, y, -x * s + z * k], -1)
    else: o = np.stack([x * k - y * s, x * s + y * k, z], -1)
    return (o + c).astype(F)
def curva(pts, n=24):
    """Catmull-Rom pelos pontos"""
    p = np.asarray(pts, float); p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); m = len(p) - 3; o = []
    for t in np.linspace(0, m - 1e-6, n):
        i = int(t); u = t - i; a, b, c, d = p[i:i + 4]; o.append(.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    return np.array(o, F)
def tubo(P, pts, raio, bloco=60000):
    """distância a um tubo de raio variável; devolve (d, t 0..1, vetor até o eixo)"""
    pts = np.asarray(pts, F); r = np.asarray(raio, F); r = np.interp(np.linspace(0, 1, len(pts)), np.linspace(0, 1, len(r)), r).astype(F)
    a = pts[:-1]; ab = pts[1:] - a; l2 = (ab ** 2).sum(-1) + 1e-12; D = np.empty(len(P), F); T = np.empty(len(P), F); W = np.empty((len(P), 3), F)
    for i in range(0, len(P), bloco):
        q = P[i:i + bloco, None] - a[None]; t = np.clip((q * ab).sum(-1) / l2, 0, 1); v = q - t[..., None] * ab; d = np.sqrt((v ** 2).sum(-1)) - (r[:-1] + (r[1:] - r[:-1]) * t); j = d.argmin(1); k = np.arange(len(j)); D[i:i + bloco] = d[k, j]; T[i:i + bloco] = (j + t[k, j]) / len(a); W[i:i + bloco] = v[k, j]
    return D, T, W
def cone(P, a, b, ra, rb): return tubo(P, [a, b], [ra, rb])[0]
def esp(P): Q = P.copy(); Q[..., 0] = np.abs(Q[..., 0]); return Q
def suave(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def _hash(i): 
    i = i.astype(np.int64); h = (i[..., 0] * 374761393 + i[..., 1] * 668265263 + i[..., 2] * 2147483647 + 1274126177) & 0xffffffff; h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff; return ((h ^ (h >> 16)) & 0xffffff) / float(0xffffff)
def ruido(P, f=1.0):
    q = P * f; i = np.floor(q); u = q - i; u = u * u * (3 - 2 * u); r = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1): r = r + _hash(i + np.array([dx, dy, dz])) * np.where(dx, u[..., 0], 1 - u[..., 0]) * np.where(dy, u[..., 1], 1 - u[..., 1]) * np.where(dz, u[..., 2], 1 - u[..., 2])
    return (r * 2 - 1).astype(F)
def fbm(P, f=1.0, o=3): return sum(ruido(P + 7.3 * i, f * 2 ** i) * .5 ** i for i in range(o)).astype(F)
# ---------- malha ----------
class Malha:
    def __init__(s, v, f, n, uv=None, cor=None, uv2=None, tan=None): s.v = np.asarray(v, F); s.f = np.asarray(f, np.uint32); s.n = np.asarray(n, F); m = len(s.v); s.uv = np.zeros((m, 2), F) if uv is None else np.asarray(uv, F); s.cor = np.ones((m, 4), F) if cor is None else np.asarray(cor, F); s.uv2 = None if uv2 is None else np.asarray(uv2, F); s.tan = None if tan is None else np.asarray(tan, F)
    def espelho(s):
        g = np.array([-1, 1, 1], F); t = None if s.tan is None else s.tan * np.array([-1, 1, 1, -1], F); return Malha(s.v * g, s.f[:, ::-1], s.n * g, s.uv, s.cor, s.uv2, t)
    def move(s, d): return Malha(s.v + np.asarray(d, F), s.f, s.n, s.uv, s.cor, s.uv2, s.tan)
    def __add__(s, o): 
        u2 = None if s.uv2 is None and o.uv2 is None else np.vstack([np.zeros((len(s.v), 2), F) if s.uv2 is None else s.uv2, np.zeros((len(o.v), 2), F) if o.uv2 is None else o.uv2])
        t = None if s.tan is None or o.tan is None else np.vstack([s.tan, o.tan]); return Malha(np.vstack([s.v, o.v]), np.vstack([s.f, o.f + len(s.v)]), np.vstack([s.n, o.n]), np.vstack([s.uv, o.uv]), np.vstack([s.cor, o.cor]), u2, t)
def grad(f, P, e):
    g = np.empty_like(P)
    for i in range(3): d = np.zeros(3, F); d[i] = e; g[:, i] = f(P + d) - f(P - d)
    return g / (2 * e)
def malha(f, lo, hi, h, n_e=None):
    """superfície f=0 com passo h, avaliando fino só perto da casca"""
    lo = np.asarray(lo, F); hi = np.asarray(hi, F); B = 8; nb = np.ceil((hi - lo) / (h * B)).astype(int); n = nb * B + 1
    gc = np.stack(np.meshgrid(*[lo[i] + (np.arange(nb[i]) + .5) * h * B for i in range(3)], indexing='ij'), -1).reshape(-1, 3).astype(F)
    dc = f(gc).reshape(nb); vol = np.repeat(np.repeat(np.repeat(np.where(dc > 0, 1, -1).astype(F), B, 0), B, 1), B, 2); vol = np.pad(vol, ((0, 1),) * 3, mode='edge') * h * 4
    lim = h * B * .87 * 1.9 + h * 2; at = np.argwhere(np.abs(dc) < lim); of = np.stack(np.meshgrid(*[np.arange(B + 1)] * 3, indexing='ij'), -1).reshape(-1, 3)
    for i in range(0, len(at), 400):
        ix = (at[i:i + 400, None] * B + of[None]).reshape(-1, 3); vol[ix[:, 0], ix[:, 1], ix[:, 2]] = f((lo + ix * h).astype(F))
    v, t, _, _ = marching_cubes(vol, 0.0); v = (lo + v * h).astype(F); e = n_e or h * .35
    for _ in range(2):
        g = grad(f, v, e); l2 = np.maximum((g ** 2).sum(-1, keepdims=True), .05); v = v - np.clip(f(v)[:, None] * g / l2, -h * .6, h * .6)
    N = grad(f, v, e); N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-9
    a, b, c = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]; fn = np.cross(b - a, c - a); ar = (fn ** 2).sum(-1); t = t[ar > 1e-18]; fn = fn[ar > 1e-18]
    inv = (fn * N[t].mean(1)).sum(-1) < 0
    if inv.mean() > .5: t = t[:, ::-1]
    return Malha(v, t, N)
def oclusao(f, m, escala=.06, forca=1.0):
    o = 0; 
    for i, w in ((.25, .35), (.5, .3), (1.0, .22), (2.0, .13)): h = escala * i; o = o + w * np.clip(1 - f(m.v + m.n * h) / h, 0, 1.2)
    return np.clip(1 - o * forca, 0, 1).astype(F)
def curvatura(f, m, e):
    """>0 em quina convexa, <0 em vinco"""
    s = 0
    for i in range(3): d = np.zeros(3, F); d[i] = e; s = s + f(m.v + d) + f(m.v - d)
    return ((s - 6 * f(m.v)) / e).astype(F)
def grade(fn, nu, nv, fecha_v=False, eu=1e-3, ev=1e-3):
    """superfície por parâmetros fn(u,v)->(...,3); normal e tangente por diferença"""
    u = np.linspace(0, 1, nu); v = np.linspace(0, 1, nv); U, W = np.meshgrid(u, v, indexing='ij'); p = fn(U, W); du = fn(np.clip(U + eu, 0, 1), W) - fn(np.clip(U - eu, 0, 1), W); dv = fn(U, W + ev if fecha_v else np.clip(W + ev, 0, 1)) - fn(U, W - ev if fecha_v else np.clip(W - ev, 0, 1)); n = np.cross(dv, du); n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-12; t = du / (np.linalg.norm(du, axis=-1, keepdims=True) + 1e-12)
    i = np.arange(nu * nv).reshape(nu, nv); a, b, c, d = i[:-1, :-1].ravel(), i[1:, :-1].ravel(), i[1:, 1:].ravel(), i[:-1, 1:].ravel(); fc = np.vstack([np.stack([a, d, b], 1), np.stack([d, c, b], 1)]); P = p.reshape(-1, 3); N = n.reshape(-1, 3)
    fn_ = np.cross(P[fc[:, 1]] - P[fc[:, 0]], P[fc[:, 2]] - P[fc[:, 0]]); s = (fn_ * N[fc].mean(1)).sum(-1)
    if np.median(s) < 0: fc = fc[:, ::-1]
    fc = fc[(fn_ ** 2).sum(-1) > 1e-18]; T = np.concatenate([t.reshape(-1, 3), np.ones((nu * nv, 1))], 1); bt = np.cross(N, T[:, :3]); T[:, 3] = np.where((bt * dv.reshape(-1, 3)).sum(-1) >= 0, 1, -1)
    return Malha(P, fc, N, np.stack([U.ravel(), W.ravel()], 1), tan=T)
def pelos(m, peso, qtd, comp, raio, dir=(0, 0, .6), sem=1, var=.45, curva_=.35, lados=3, uv2=None, ruidoso=.5):
    """cerdas: agulhas de 3 lados com uma dobra. uv.x = altura no fio, uv.y = sorteio. dir pode ser função(v,n)"""
    g = np.random.default_rng(sem); a, b, c = m.v[m.f[:, 0]], m.v[m.f[:, 1]], m.v[m.f[:, 2]]; ar = np.linalg.norm(np.cross(b - a, c - a), axis=1) * peso[m.f].mean(1)
    if ar.sum() <= 0: return None
    k = g.choice(len(ar), qtd, p=ar / ar.sum()); w = g.dirichlet([1, 1, 1], qtd).astype(F); it = m.f[k]; p = (m.v[it] * w[..., None]).sum(1); n = (m.n[it] * w[..., None]).sum(1); n /= np.linalg.norm(n, axis=1, keepdims=True); cor = (m.cor[it] * w[..., None]).sum(1)
    d = dir(p, n) if callable(dir) else np.asarray(dir, F)[None]; e = n + d + g.normal(0, ruidoso * .5, (qtd, 3)); e /= np.linalg.norm(e, axis=1, keepdims=True); L = (comp * peso[it].mean(1) ** .5 * (1 + var * g.uniform(-1, 1, qtd)))[:, None]; e2 = e + d * curva_ - n * curva_ * .4; e2 /= np.linalg.norm(e2, axis=1, keepdims=True)
    x = np.cross(e, [0.3, .9, .2]); x /= np.linalg.norm(x, axis=1, keepdims=True); y = np.cross(e, x); base = p - n * raio; meio = base + e * L * .55; fim = meio + e2 * L * .45; vs = []; ns = []; us = []
    for q, r, h in ((base, raio, 0.), (meio, raio * .7, .55)):
        for j in range(lados): an = j / lados * 6.28318; o = x * np.cos(an) + y * np.sin(an); vs.append(q + o * r); ns.append(o); us.append(h)
    vs.append(fim); ns.append(e2); us.append(1.); nv = len(vs); vs = np.stack(vs, 1).reshape(-1, 3); ns = np.stack(ns, 1).reshape(-1, 3); s = np.repeat(g.random(qtd), nv); uv = np.stack([np.tile(us, qtd), s], 1); t = []
    for j in range(lados): q = (j + 1) % lados; t += [[j, q, lados + j], [q, lados + q, lados + j], [lados + j, lados + q, 2 * lados]]
    t = (np.array(t)[None] + np.arange(qtd)[:, None, None] * nv).reshape(-1, 3); u2 = None
    if m.uv2 is not None: u2 = np.repeat(m.uv2[it[:, 0]], nv, 0)
    return Malha(vs, t, ns, uv, np.repeat(cor, nv, 0), u2)
# ---------- GLB ----------
def glb(caminho, malhas):
    """malhas: {nome: Malha}. Cada uma vira um nó com o mesmo nome."""
    bin_ = bytearray(); bv = []; ac = []; ms = []; ns = []; tot = 0
    def poe(a, tipo, comp, alvo, mm=False, norm=False):
        while len(bin_) % 4: bin_.append(0)
        o = len(bin_); b = a.tobytes(); bin_.extend(b); bv.append({"buffer": 0, "byteOffset": o, "byteLength": len(b), "target": alvo}); d = {"bufferView": len(bv) - 1, "componentType": comp, "count": len(a) if tipo != "SCALAR" else a.size, "type": tipo}
        if mm: d["min"] = a.min(0).tolist(); d["max"] = a.max(0).tolist()
        if norm: d["normalized"] = True
        ac.append(d); return len(ac) - 1
    for nome, m in malhas.items():
        at = {"POSITION": poe(m.v.astype('<f4'), "VEC3", 5126, 34962, True), "NORMAL": poe(m.n.astype('<f4'), "VEC3", 5126, 34962), "TEXCOORD_0": poe(m.uv.astype('<f4'), "VEC2", 5126, 34962), "COLOR_0": poe((np.clip(m.cor, 0, 1) * 255 + .5).astype('u1'), "VEC4", 5121, 34962, norm=True)}
        if m.uv2 is not None: at["TEXCOORD_1"] = poe(m.uv2.astype('<f4'), "VEC2", 5126, 34962)
        if m.tan is not None: at["TANGENT"] = poe(m.tan.astype('<f4'), "VEC4", 5126, 34962)
        ms.append({"name": nome, "primitives": [{"attributes": at, "indices": poe(m.f.astype('<u4').ravel(), "SCALAR", 5125, 34963)}]}); ns.append({"name": nome, "mesh": len(ms) - 1}); tot += len(m.f); print(f"  {nome:18s} {len(m.f):7d} tri {len(m.v):7d} vert")
    while len(bin_) % 4: bin_.append(0)
    js = json.dumps({"asset": {"version": "2.0", "generator": "Lumeeiro"}, "scene": 0, "scenes": [{"nodes": list(range(len(ns)))}], "nodes": ns, "meshes": ms, "accessors": ac, "bufferViews": bv, "buffers": [{"byteLength": len(bin_)}]}).encode()
    js += b' ' * (-len(js) % 4); open(caminho, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(bin_)) + struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(bin_), 0x004E4942) + bytes(bin_)); print(caminho, tot, "tri", len(bin_) // 1024, "KB")
