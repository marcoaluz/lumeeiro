"""Obstáculos do mapa: troncos com raízes fundidas, Árvore-Mãe, toras ocas, cogumelos e pedras. Tudo por cima das formas de colisão."""
import json, sys
from mata_geo import *
OBS = json.load(open(f'{CON}/obs.json')); TRONCO, RAIZ_, TORA, COGUMELO, PEDRA = range(5)


def segs(lista):
    A, B, a, b, g = [], [], [], [], []
    for k, o in enumerate(lista):
        for i in range(len(o['pts']) - 1): A.append(o['pts'][i]); B.append(o['pts'][i + 1]); a.append(o['r'][i]); b.append(o['r'][i + 1]); g.append(k)
    return np.array(A, f4), np.array(B, f4), np.array(a, f4), np.array(b, f4), np.array(g, np.int32)


def funde(V, N, S, eu, k):
    """Estica a superfície para o encontro suave com os vizinhos. Devolve V, N, distância ao vizinho."""
    s = V.shape; P = V.reshape(-1, 3).astype(f4); M = N.reshape(-1, 3).astype(f4); d, n2, _ = dist_seg(P, *S, eu)
    h = np.clip((k - d) / k, 0, 1); e = np.where(d >= 0, h * h * k * .25, np.clip(k * .25 + d * .5, 0, None)); w = np.where(d >= 0, h * .5, np.clip(.5 + -d / k, 0, 1))[:, None]; n = nrm(M * (1 - w) + n2 * w); return (P + n * e[:, None]).reshape(s), n.reshape(s), d.reshape(s[:2])


def musgo_de(V, N, extra=0.):
    P = V.reshape(-1, 3).astype(f4); n = N.reshape(-1, 3); a = ruido3(P * .16, 4); b = ruido3(P * .7 + 9, 3); m = ss(.12, .62, n[:, 1] * .95 + a * .42 + b * .14 - n[:, 2] * .16 + extra); l = ss(.12, .5, ruido3(P * .11 + 40, 4) + b * .15) * (1 - m); return m.reshape(V.shape[:2]).astype(f4), l.reshape(V.shape[:2]).astype(f4), a.reshape(V.shape[:2])


def casca_tubo(M, o, S, eu, k, ns, passo, amp, tile=9., corta=True, seed=0):
    C, R, s = curva(o['pts'], o['r'], passo); L, U, T = quadros(C); th = np.linspace(0, TAU, ns + 1); TH, SS = np.meshgrid(th, s); d = L[:, None] * np.cos(TH)[..., None] + U[:, None] * np.sin(TH)[..., None]; r = np.random.default_rng(seed)
    f = r.uniform(0, 7, 4); lob = (np.cos(2 * TH + f[0] + SS * .07) * .5 + np.cos(3 * TH + f[1] - SS * .09) * .35 + np.cos(5 * TH + f[2] + SS * .11) * .2) * np.minimum(.055 * R[:, None], .28); V = C[:, None] + d * (R[:, None] + lob)[..., None]; V, N, dv = funde(V, d, S, eu, k)
    nt = max(1, round(TAU * R[0] * .8 / tile)); uv = np.stack([TH / TAU * nt + seed * .37, SS / tile + seed * .13], -1); h = textura('casca', uv[..., 0], uv[..., 1]); V = V + N * ((h - .72) * amp * np.minimum(1, R[:, None] / 2.2))[..., None]
    m, l, a = musgo_de(V, N, .10); dh = V[..., 1] - alt(V[..., 0], V[..., 2]); ao = np.clip(.45 + .55 * ss(-.5, 3.2, dh + .6 * N[..., 1]), 0, 1) * (.55 + .45 * ss(0, k, np.abs(dv))); I = faixas(len(C), ns + 1)
    fora = (dv < -1.2) | (dh < -1.6); I = I[~fora.ravel()[I].all(1)]; M.junta(V, N, uv, I, C=np.stack([ao, m, l, np.clip(a * .5 + .5, 0, 1)], -1).reshape(-1, 4))


def chao_baixo(c, raio, folga):
    """O chão mais baixo em volta do pé, até raio, com folga: é até ali que a base tem de descer (em ladeira o lado de baixo ficava no ar)."""
    q, a = np.meshgrid(np.linspace(0, raio, 9), np.linspace(0, TAU, 73)); return float(alt(c[0] + np.cos(a) * q, c[2] + np.sin(a) * q).min()) - folga


def tronco(o, raizes, mae=False):
    M = Malha(); lista = [o] + raizes; S = segs(lista); P = np.array(o['pts']); r0, r1, r2 = o['r']; y0 = P[0, 1]; H1 = P[1, 1] - y0; H2 = P[2, 1] - y0; k = 7. if mae else float(np.clip(r1 * .42, 1.6, 4.)); ns = 420 if mae else int(np.clip(TAU * r1 / .34, 110, 200)); tile = 15. if mae else 9.; amp = .78 if mae else .62
    pa = .95 if mae else .75; base = np.arange(2., H1 + 5, pa); nd = max(0, int(np.ceil((2. - (chao_baixo(P[0], r0 + k * .5 + .5, 1.6) - y0)) / pa))); base = np.concatenate([2. - pa * np.arange(nd, 0, -1), base]); topo = base[-1] + (H2 - base[-1]) * (np.linspace(0, 1, 16)[1:] ** 1.35); y = np.concatenate([base, topo]); t1 = np.clip(y / H1, 0, 1)[:, None]; t2 = np.clip((y - H1) / (H2 - H1), 0, 1)[:, None]; C = P[0] + (P[1] - P[0]) * t1 + (P[2] - P[1]) * t2; C[:, 1] += np.minimum(y, 0); R = (r0 + (r1 - r0) * t1 + (r2 - r1) * t2)[:, 0]
    th = np.linspace(0, TAU, ns + 1); TH, Y = np.meshgrid(th, y); r = np.random.default_rng(o['id']); f = r.uniform(0, 7, 4); d = np.stack([np.cos(TH), 0 * TH, np.sin(TH)], -1); lob = (np.cos(5 * TH + f[0] + Y * .02) * .5 + np.cos(8 * TH + f[1] - Y * .03) * .35 + np.cos(3 * TH + f[2]) * .4) * min(.045 * r1, .33); V = C[:, None] + d * (R[:, None] + lob)[..., None]; N = d + np.array([0, 1, 0]) * ((r0 - r1) / H1 * (Y < H1))[..., None]; V, N, dv = funde(V, nrm(N), S, 0, k)
    nt = round(TAU * r1 / tile); uv = np.stack([TH / TAU * nt, Y / tile + o['id'] * .31], -1); h = textura('casca', uv[..., 0], uv[..., 1]); V = V + N * ((h - .70) * amp)[..., None]; dh = V[..., 1] - alt(V[..., 0], V[..., 2]); m, l, a = musgo_de(V, N, 0); baixo = ss(26 if mae else 15, 1, dh + a * 9); nor = ss(-.3, .9, -N[..., 2] + a * .5); m = np.clip(np.maximum(m, ss(.35, .75, baixo * .72 + nor * .34 + a * .30)), 0, 1); l = np.maximum(l, ss(.25, .6, a + .15)) * (1 - m)
    ao = np.clip(.42 + .58 * ss(-.5, 4, dh), 0, 1) * (.5 + .5 * ss(0, k, np.abs(dv))); I = faixas(len(y), ns + 1); fora = (dv < -1.2) | (dh < -1.6); I = I[~fora.ravel()[I].all(1)]; M.junta(V, N, uv, I, C=np.stack([ao, m, l, np.clip(a * .5 + .5, 0, 1)], -1).reshape(-1, 4))
    if mae: return M, S, k
    for i, q in enumerate(raizes): casca_tubo(M, q, S, i + 1, k, int(np.clip(q['r'][0] * TAU / .34, 22, 44)), .5, .5, seed=q['id'])
    return M


def tora(o):
    """Tora oca: casca por fora, podre por dentro, bocas lascadas, buracos no teto. UV2 = (distância ao buraco, 0 fora / 1 dentro)."""
    M = Malha(); r = np.random.default_rng(o['id']); C, R, s = curva(o['pts'], o['r'], .55); L, U, T = quadros(C); ns = 150; th = np.linspace(0, TAU, ns + 1); Ls = s[-1]; ext = lambda t, f: (np.abs(np.sin(t * 3 + f)) * .8 + np.abs(np.sin(t * 7.3 + f * 2)) * .7 + np.abs(np.sin(t * 17 + f)) * .5 + r.random(len(t)) * .5) - .9
    e0 = ext(th, 1.); e1 = ext(th, 2.); e0[-1] = e0[0]; e1[-1] = e1[0]; furos = [(np.pi / 2 + r.uniform(-.8, .8), Ls * (.2 + .6 * (i + r.uniform(.2, .8)) / 3), r.uniform(1.1, 2.0), r.uniform(1.6, 3.4)) for i in range(3)]; TH, SS = np.meshgrid(th, s); X = TH; Sv = -e0[None] + (Ls + e0 + e1)[None] * (SS / Ls)
    cx = np.stack([np.interp(Sv, s, C[:, i]) for i in range(3)], -1) + np.where(Sv < 0, Sv, np.where(Sv > Ls, Sv - Ls, 0))[..., None] * T[0]; sd = np.full(TH.shape, 9.)
    for a, b, ra, rb in furos: w = np.hypot((TH - a) * R[0] / ra, (Sv - b) / rb); sd = np.minimum(sd, (w - 1) * min(ra, rb))
    boca = np.minimum(Sv + e0, Ls + e1 - Sv); fino = np.clip(np.minimum(sd * 1.3, boca / 2.2), 0, 1) ** .6; d = L[0] * np.cos(TH)[..., None] + U[0] * np.sin(TH)[..., None]; Ro = R[:, None]; oco = o['oco']; meio = (Ro + oco) / 2; n1 = ruido3((d * 3 + Sv[..., None] * T[0] * .12).reshape(-1, 3).astype(f4), 3).reshape(TH.shape); nt = round(TAU * o['r'][0] / 9)
    for lado in (0, 1):
        uv = np.stack([TH / TAU * (nt if not lado else 6), Sv / (9. if not lado else 6.) + o['id'] * .3], -1); h = textura('podre' if lado else 'casca', uv[..., 0], uv[..., 1])
        rr = (Ro + n1 * .22 + (h - .72) * .58) if not lado else (oco + n1 * .25 - (h - .45) * .5); rr = meio + (rr - meio) * np.maximum(fino, .04); V = cx + d * rr[..., None]; N = d * (1 if not lado else -1); dh = V[..., 1] - alt(V[..., 0], V[..., 2]); m, l, a = musgo_de(V, N, .06 if not lado else -.25); ao = (.45 + .55 * ss(-.4, 3, dh)) if not lado else (.42 + .4 * ss(9, 0, boca) + .25 * ss(3, 0, sd)); 
        if lado: m = m * ss(14, 3, boca)
        I = faixas(len(s), ns + 1); I = I[~((sd < -.55) | (dh < -1.5)).ravel()[I].all(1)]; M.junta(V, N, uv, I, C=np.stack([np.clip(ao, 0, 1), m, l, np.clip(a * .5 + .5, 0, 1)], -1).reshape(-1, 4), UV2=np.stack([sd, np.full_like(sd, lado)], -1).reshape(-1, 2))
    return M, dict(id=o['id'], eixo=T[0].tolist(), C=C.tolist(), R=float(o['r'][0]), oco=o['oco'], furos=[[*(cx[int(np.argmin(np.abs(s - b)))][0].tolist()), float(a), float(ra)] for a, b, ra, rb in furos])


def cogumelo(o):
    """COR: r = oclusão, g = parte (0 chapéu, .5 lamela, 1 haste), b = raio relativo, a = finura. UV polar; UV2 = (borda do lamelar 0 fundo..1 fio, família)."""
    M = Malha(); r = np.random.default_rng(o['id']); c = np.array(o['c']); rx, ry, fam = o['rx'], o['ry'], o['fam']; rh = o['r'][1]; f = r.uniform(0, 7, 6); lim = .38 / max(rx, ry); am = min([.05, .035, .075][fam], lim); nk = [0, 0, 3][fam]
    onda = lambda t: np.cos(2 * t + f[0]) * .4 + np.cos(3 * t + f[1]) * .35 + np.cos(5 * t + f[2]) * .25 + np.cos(9 * t + f[3]) * .12
    ns = int(np.clip(rx * 13, 56, 132)); nl = int(np.clip(rx * 2.6, 13, 24)); al = np.linspace(0.0, 1.70, nl); al = al * (1 + .0 * al); th = np.linspace(0, TAU, ns + 1); TH, AL = np.meshgrid(th, al); W = onda(TH); 
    def sup(TH, ro, y0, W): q = 1 + am * W * ro ** 3; return np.stack([np.cos(TH) * ro * rx * q, y0 + am * 1.2 * W * ro ** 3 * ry * .5 / max(ry / rx, .3), np.sin(TH) * ro * rx * q], -1)
    ro = np.sin(np.minimum(AL, 1.5708)) - .05 * np.clip(AL - 1.5708, 0, 1); yy = ry * np.cos(AL) + ry * .10 * np.exp(-(ro / .16) ** 2) * (fam == 0) - ry * .07 * np.exp(-(ro / .2) ** 2) * (fam == 2); V = sup(TH, ro, yy, W); est = (np.cos(TH * int(np.clip(rx * 14, 36, 90)) / 1.) * .5 - .5) * ss(.45, 1, ro) * (.02 if fam == 0 else 0) * min(rx, 4); V[..., 1] += est
    N = np.stack([np.cos(TH) * np.sin(AL) / rx, np.cos(AL) / ry, np.sin(TH) * np.sin(AL) / rx], -1); M.junta(V + c, N, np.stack([TH / TAU * 3, AL / 1.6], -1), faixas(nl, ns + 1), C=np.stack([1 + 0 * ro, 0 * ro, ro, ss(.35, 1., ro)], -1).reshape(-1, 4), UV2=np.stack([0 * ro, 0 * ro + fam], -1).reshape(-1, 2))
    ng = int(np.clip(rx * 13, 30, 104)); fundo = rx > 2.2; ns2 = ng * 4 if fundo else 72; nr = 9 if fundo else 6; th = np.linspace(0, TAU, ns2 + 1); q = np.linspace(0, 1, nr); rs = min(.5, rh * 1.25 / rx); ro1 = .988 + (rs - .988) * q; TH, RO = np.meshgrid(th, ro1); onda_g = np.tile([1., .0, .0, 1.], ng)[:ns2]; onda_g = np.append(onda_g, onda_g[0]) if fundo else np.full(ns2 + 1, .5); G = np.broadcast_to(onda_g, TH.shape)
    teto = ry * np.sqrt(np.clip(1 - RO ** 2, 0, 1)) * .86 - .10 * ry; pend = -.13 * ry + ry * (.10 + .32 * (fam != 1)) * (1 - RO) ** 1.3; prof = np.clip(teto - pend, 0, .34 * ry + .1 * rx) * ss(1., .90, RO); y = pend + prof * (1 - G); V = sup(TH, RO, y, onda(TH)); alt_g = G; Nn = np.stack([0 * TH, -1 + 0 * TH, 0 * TH], -1).astype(float)
    if fundo: tg = np.stack([-np.sin(TH), 0 * TH, np.cos(TH)], -1); sg = np.tile([-1., -1., 1., 1.], ng)[:ns2]; sg = np.append(sg, sg[0]); Nn = nrm(Nn * .55 + tg * sg[None, :, None] * .8)
    M.junta(V + c, Nn, np.stack([TH / TAU * ng, 1 - RO], -1), faixas(nr, ns2 + 1), C=np.stack([.30 + .7 * alt_g, .5 + 0 * RO, RO, .5 + .5 * alt_g], -1).reshape(-1, 4), UV2=np.stack([alt_g, 0 * RO + fam], -1).reshape(-1, 2))
    p0 = np.array(o['pts'][0]); topo = c + np.array([0, float(np.interp(rs, [0, 1], [ry * .8, 0])) * .55, 0]); nb = int(np.clip((o['pts'][1][1] - p0[1]) * 1.5, 12, 34)); t = np.linspace(0, 1, nb)[:, None]; b = np.array([np.cos(f[4]), 0, np.sin(f[4])]) * .3 * min(1, rh * 2); C = p0 + (topo - p0) * t + b * np.sin(t * np.pi); t = t[:, 0]; R = o['r'][0] + (rh - o['r'][0]) * np.minimum(1, t * 1.02); R = R * (1 + .30 * np.exp(-(t / .07) ** 2) + .35 * ss(.86, 1, t)); desce = p0[1] - chao_baixo(p0, R[0] * 1.15, .5)
    if desce > .05: q = np.linspace(desce, 0, int(np.ceil(desce / .7)) + 1)[:-1]; C = np.vstack([p0 - q[:, None] * [0, 1, 0], C]); R = np.concatenate([np.full(len(q), R[0]), R])  # o pé entra no chão do lado de baixo da ladeira
    sl = lambda T, S, R: (np.cos(T * 9 + f[5]) * .03 + np.cos(T * 4 + S * .4) * .03) * R; torno(M, C, R, 44 if rh > .5 else 26, 2, 4., sl, cor=lambda T, S: np.stack([(.5 + .5 * ss(0, .1, S)) * (1 - .5 * ss(.84, .98, S)), 1 + 0 * S, S, .4 + 0 * S], -1).reshape(-1, 4), uv2=(0, fam))
    if fam == 1 and rx > 2:  # anel
        y = .74; ca = p0 + (topo - p0) * y; th = np.linspace(0, TAU, 49); k = np.linspace(0, 1, 5); TH, K = np.meshgrid(th, k); w = rh * (1.02 + K * .9) + K * K * .12 * np.cos(TH * 7 + f[1]) * rh; V = np.stack([np.cos(TH) * w, -K ** 1.6 * rh * 1.1 + .06 * rh * np.cos(TH * 9) * K, np.sin(TH) * w], -1) + ca; M.junta(V, np.stack([np.cos(TH) * .5, 1 + 0 * K, np.sin(TH) * .5], -1), np.stack([TH / TAU * 4, K], -1), faixas(5, 49), C=np.stack([1 - .3 * K, 1 + 0 * K, K, .9 + 0 * K], -1).reshape(-1, 4), UV2=np.broadcast_to([0., fam], (5 * 49, 2)))
    return M


def ico(n):
    t = (1 + 5 ** .5) / 2; V = nrm(np.array([[-1, t, 0], [1, t, 0], [-1, -t, 0], [1, -t, 0], [0, -1, t], [0, 1, t], [0, -1, -t], [0, 1, -t], [t, 0, -1], [t, 0, 1], [-t, 0, -1], [-t, 0, 1]], float)); F = np.array([[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]])
    for _ in range(n):
        E = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1); u, inv = np.unique(E, axis=0, return_inverse=True); inv = inv.ravel(); m = len(V) + inv.reshape(3, -1); V = np.vstack([V, nrm(V[u].sum(1))]); a, b, c = F.T; ab, bc, ca = m; F = np.concatenate([np.stack(x, 1) for x in ((a, ab, ca), (ab, b, bc), (ca, bc, c), (ab, bc, ca))])
    return V, F


def pedra(o):
    r = np.random.default_rng(o['id']); D, F = ico(5 if o['r'][0] > 3 else 4); R = o['r'][0]; c = (np.array(o['pts'][0]) + np.array(o['pts'][1])) / 2; k = R * (1.0 + .09 * np.clip(D[:, 1], 0, 1)); pl = nrm(r.normal(size=(11, 3))); lim = min(.40, .16 * R)
    q = np.full(len(D), 9.)
    for p in pl: x = D @ p; q = np.minimum(q, np.where(x > .2, r.uniform(.90, 1.02) / np.maximum(x, .2), 9))
    corte = np.clip((np.minimum(q, 1.03) - 1) * R, -lim, lim * .4); n = ruido3((D * R * .55 + o['id']).astype(f4), 5) * .16 * min(1, R / 3); P = D * (k + corte + n)[:, None]; g = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); N = np.zeros_like(P); [np.add.at(N, F[:, i], g) for i in range(3)]; N = nrm(N); N *= np.sign((N * D).sum(1, keepdims=True)); V = P + c; dh = V[:, 1] - alt(V[:, 0], V[:, 2]); m, l, a = musgo_de(V[None], N[None], -.05); I = F[~(dh < -1.2)[F].all(1)]
    return Malha().junta(V, N, V[:, [0, 2]] / 6, I, C=np.stack([.4 + .6 * ss(-.4, 2.2, dh), m[0], l[0], np.clip(a[0] * .5 + .5, 0, 1)], -1))


if __name__ == '__main__':
    G = {}; info = []; i = 1; mae = OBS[0]; ra = OBS[1:12]; M, S, k = tronco(mae, ra, True); G['mae'] = [M.fecha()]
    for j, q in enumerate(ra): m = Malha(); casca_tubo(m, q, S, j + 1, k, 84, .7, .7, 12., seed=q['id']); G[f'raiz_{q["id"]}'] = [m.fecha()]
    i = 12
    while i < len(OBS):
        o = OBS[i]; i += 1
        if o['t'] == TRONCO:
            rs = []
            while OBS[i]['t'] == RAIZ_: rs.append(OBS[i]); i += 1
            G[f'tronco_{o["id"]}'] = [tronco(o, rs).fecha()]
        elif o['t'] == TORA: m, inf = tora(o); G[f'tora_{o["id"]}'] = [m.fecha()]; info.append(inf)
        elif o['t'] == COGUMELO: G[f'cogumelo_{o["id"]}'] = [cogumelo(o).fecha()]
        elif o['t'] == PEDRA: G[f'pedra_{o["id"]}'] = [pedra(o).fecha()]
    json.dump(info, open(f'{CON}/toras.json', 'w')); grava('formas', G)
    import pickle; pickle.dump({k: v for k, v in G.items() if not k.startswith('cogumelo')}, open(f'{CON}/formas.pkl', 'wb'))
