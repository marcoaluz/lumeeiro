"""Onde fica cada coisa no Cerne: a parede em (azimute, altura), as seteiras e os feixes de luar, as casinhas da colônia nas paredes, costelas e fibras. Usado por cerne_formas.py e cerne_semeia.py."""
import os; os.environ['TERRA'] = 'cerne'
from campo_geo import *
import mata_formas as mf
FL = np.array(LUGAR['flores'], float); INI = np.array(LUGAR['inicio'], float); ARE = np.array(LUGAR['arena'], float); RA = LUGAR['raio']; TOPO = 300.
FIBRAS = [o for o in OBS if o['t'] == TRONCO]; COSTELAS = [o for o in OBS if o['t'] == RAIZ_]; TORAS = [o for o in OBS if o['t'] == TORA]
SEG = mf.segs([o for o in OBS if o['t'] in (TRONCO, RAIZ_, TORA)])
def chao(x, z): return float(alt(np.array([x]), np.array([z]))[0])
_L = np.arange(124., 168.01, .25)
def raio_parede(az, y):
    """Distância ao eixo da parede na altura y (a mesma superfície de Mapa.altura até 150; daí para cima ela se fecha devagar)."""
    az, y = np.broadcast_arrays(np.asarray(az, float), np.asarray(y, float)); s = az.shape; a = az.ravel(); q = y.ravel(); H = alt(np.cos(a)[:, None] * _L, np.sin(a)[:, None] * _L); H = np.maximum.accumulate(H, 1); yy = np.minimum(q, 149.); i = np.clip((H < yy[:, None]).sum(1), 1, len(_L) - 1); k = np.arange(len(a)); h0, h1 = H[k, i - 1], H[k, i]; r = _L[i - 1] + (_L[1] - _L[0]) * np.clip((yy - h0) / np.maximum(h1 - h0, 1e-3), 0, 1); r = np.where(q > 149, r - 34. * ss(140., TOPO + 30, q) , r); return r.reshape(s)
def parede(az, y): r = raio_parede(az, y); return np.stack([np.cos(az) * r, y, np.sin(az) * r], -1)
def normal_parede(p):
    a = np.arctan2(p[2], p[0]); e = 1.2; t = parede(a + e / 150, p[1]) - parede(a - e / 150, p[1]); v = parede(a, p[1] + e) - parede(a, p[1] - e); n = nrm(np.cross(t, v)); return n * np.sign(-(n[0] * p[0] + n[2] * p[2]))

# ---------------- luar: todos os feixes são paralelos e vêm do lado de -Z, contra quem chega
LUAR = nrm(np.array([-.20, -.62, .76])); ALVOS = [((2., 1.), 7.5), ((44., -30.), 4.2), ((-50., -24.), 4.6), ((20., 62.), 5.0), ((-64., 52.), 3.6), ((74., 60.), 3.4), ((-22., -66.), 3.8)]
FEIXES = []
for (x, z), ra_ in ALVOS:
    c = np.array([x, chao(x, z), z]); t = np.arange(20, 330, .5); P = c - LUAR * t[:, None]; rr = raio_parede(np.arctan2(P[:, 2], P[:, 0]), np.clip(P[:, 1], 2, TOPO)); k = int(np.argmax(np.hypot(P[:, 0], P[:, 2]) > rr)); FEIXES.append(dict(alvo=c.tolist(), boca=P[k].tolist(), raio=ra_))

# ---------------- casinhas: {p, n, e (raio da porta), v (molde), vila}
CASAS = []
def _cabe(p, e, folga=1.0): return all(np.linalg.norm(p - np.array(c['p'])) > (e + c['e']) * 1.75 + folga for c in CASAS)
def _longe(p, k): return float(dist_seg(np.array([p], f4), *SEG, -1)[0][0]) > k
_r = R(4100)
for i, f in enumerate(FL):
    a0 = np.arctan2(f[1], f[0]); n = 0
    for _ in range(1500):
        if n >= 15: break
        a = a0 + _r.normal(0, .20); y = 4.5 + 40 * _r.random() ** 1.5; e = _r.uniform(1.05, 1.95) * (1.15 if y < 14 else .95); p = parede(np.array(a), np.array(y))
        if not _cabe(p, e) or not _longe(p, e * 1.6 + 1.): continue
        CASAS.append(dict(p=p.tolist(), n=normal_parede(p).tolist(), e=float(e), v=int([0, 1, 2, 0, 3, 1][n % 6]), vila=i, em='parede')); n += 1
def _no_tubo(o, y, a, e, vila):
    """Casinha encravada num tubo (fibra ou costela) na altura y, virada para o azimute a."""
    P = np.array(o['pts'], float); rr = np.array(o['r'], float); C, Rr, s = curva(P, rr, .5); k = int(np.argmin(np.abs(C[:, 1] - y))) if o['t'] == TRONCO else int(y * (len(C) - 1)); T = nrm(np.gradient(C, axis=0))[k]; d = np.array([np.cos(a), 0, np.sin(a)]); d = nrm(d - T * d.dot(T)); p = C[k] + d * Rr[k]
    if e > Rr[k] * .52: e = Rr[k] * .52
    if e < .8 or not _cabe(p, e, .4) or p[1] - chao(p[0], p[2]) < e * 1.6: return False
    CASAS.append(dict(p=p.tolist(), n=d.tolist(), e=float(e), v=int(_r.choice([0, 1, 3, 2])), vila=vila, em=o['id'])); return True
for o in COSTELAS + FIBRAS:
    m = np.array(o['pts'][5 if o['t'] == RAIZ_ else 1]); d = np.hypot(*(FL - m[[0, 2]]).T); v = int(np.argmin(d))
    if d[v] > (66 if o['t'] == RAIZ_ else 52): continue
    af = np.arctan2(FL[v][1] - m[2], FL[v][0] - m[0]); q = 0
    for _ in range(40):
        if q >= (4 if o['t'] == RAIZ_ else 3): break
        q += _no_tubo(o, _r.uniform(.12, .66) if o['t'] == RAIZ_ else m[1] + _r.uniform(-3, 26), af + _r.normal(0, .8), _r.uniform(.85, 1.4), v)
def perto_casa(V, em):
    """UV2: posição no plano da casinha mais perto, em raios de porta (9, 9 = longe). O shader fura onde o comprimento é menor que 1,18."""
    s = V.shape[:-1]; P = V.reshape(-1, 3); uv = np.full((len(P), 2), 9.); best = np.full(len(P), 9.); d_ = np.full(len(P), 99.)
    for c in CASAS:
        if c['em'] != em: continue
        q = P - np.array(c['p']); D = np.linalg.norm(q, axis=1); m = D < c['e'] * 1.3 + 5.5
        if not m.any(): continue
        n = np.array(c['n']); u = nrm(np.array([0, 1., 0]) - n * n[1]); l = np.cross(u, n); w = np.stack([q[m] @ l, q[m] @ u], 1) / c['e']; b = np.hypot(*w.T); k = np.flatnonzero(m); t = b < best[k]; uv[k[t]] = w[t]; best[k[t]] = b[t]; d_[k] = np.minimum(d_[k], D[m] / c['e'])
    return uv.reshape(*s, 2), d_.reshape(s)
if __name__ == '__main__': print(len(CASAS), 'casas', [sum(c['vila'] == i for c in CASAS) for i in range(3)]); [print([round(x) for x in f['boca']], [round(x) for x in f['alvo']]) for f in FEIXES]
