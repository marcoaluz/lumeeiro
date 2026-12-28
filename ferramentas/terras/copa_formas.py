"""Galhos da Copa: os quatro grossos da coroa, os que ligam ilhas, os ramos que sobem e as pontas de árvores vizinhas. Tudo por cima de Mapa.
Cor da casca: r = oclusão, g = musgo, b = líquen, a = acaso."""
import pickle
from bc_base import *
mapa = abre('copa'); OBS = mapa['obs']


def grupos():
    g = []
    for o in OBS:
        if o['t'] == RAIZ_ and o.get('familia') == 1 and g: g[-1].append(o)
        else: g.append([o])
    return g


def cipos(g, S):
    """Lianas que abraçam o galho e pendem em arco até as nuvens."""
    M = Malha(); r = R(g[0]['id'] + 300); o = g[0]; C, Rr, s = curva(o['pts'], o['r'], 1.); L, U, T = quadros(C); cor = lambda T_, S_: np.stack([.75 + 0 * S_, .5 * ss(-.2, 1, np.cos(T_)), .35 + 0 * S_, .5 + 0 * S_], -1).reshape(-1, 4)
    for j in range(2 if o['r'][0] > 3.5 else 1): a = r.uniform(0, TAU) + s * r.uniform(-.10, .10) + .3 * np.sin(s * .2); e = r.uniform(.12, .26); P = C + (L * np.cos(a)[:, None] + U * np.sin(a)[:, None]) * (Rr + e * .4)[:, None]; torno(M, P, np.full(len(P), e), 7, 1, 3., cor=cor)
    for j in range(max(2, int(s[-1] / 11))):
        i = r.integers(3, len(C) - 3); k = min(len(C) - 2, i + r.integers(5, 14)); a, b = C[i] - U[i] * Rr[i] * .9, C[k] - U[k] * Rr[k] * .9; t = np.linspace(0, 1, 16)[:, None]; q = r.uniform(3, 9)
        if r.random() < .55: P = a + (b - a) * t - np.array([0, 1, 0]) * q * 4 * t * (1 - t) + np.array([np.sin(j), 0, np.cos(j)]) * np.sin(t * np.pi) * .8
        else: H = r.uniform(4, 13); P = a - np.array([0, 1, 0]) * H * t + np.concatenate([np.sin(t * 5 + j) * .35 * t, 0 * t, np.cos(t * 4 + j) * .35 * t], 1)
        torno(M, P, np.full(16, r.uniform(.07, .16)), 6, 1, 3., cor=cor, cima=(1, 0, 0))
    return M


if __name__ == '__main__':
    G = {}; tot = grupos()
    for g in tot:
        S = mf.segs(g); o = g[0]; M = Malha(); r0 = max(o['r']); grosso = r0 > 3.8; k = float(np.clip(r0 * .45, .8, 2.2)); mf.casca_tubo(M, o, S, 0, k, int(np.clip(TAU * r0 / .36, 26, 88)), .55 if grosso else .7, .62 if grosso else .40, 9. if grosso else 6., seed=o['id'])
        for i, q in enumerate(g[1:]): mf.casca_tubo(M, q, S, i + 1, k, int(np.clip(TAU * q['r'][0] / .26, 9, 26)), .7, .26, 5., seed=q['id'])
        G[('ponta' if o['t'] == TRONCO else 'galho') + f'_{o["id"]}'] = [M.fecha()]
        if o['t'] == RAIZ_: G[f'cipo_{o["id"]}'] = [cipos(g, S).fecha()]
    grava('copa_formas', G); pickle.dump((G, [[o['id'] for o in g] for g in tot]), open(f'{CON}/copa_formas.pkl', 'wb'))
