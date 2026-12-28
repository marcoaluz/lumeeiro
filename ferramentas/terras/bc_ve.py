"""Prévia rápida de malhas sem abrir o Godot: um rasterizador simples (z-buffer, luz e contraluz) para conferir forma e cor.
Uso em Python: from bc_ve import ve; ve(lista de (dict da malha, cor ou None), olho, alvo, fov, 'saida.png')"""
import numpy as np
from numba import njit
from PIL import Image
@njit(cache=True, fastmath=True)
def _ras(X, Y, Z, I, C, N, W, H, img, zb, L):
    for t in range(I.shape[0]):
        a, b, c = I[t, 0], I[t, 1], I[t, 2]
        if Z[a] < .05 or Z[b] < .05 or Z[c] < .05: continue
        x0, y0, x1, y1, x2, y2 = X[a], Y[a], X[b], Y[b], X[c], Y[c]; ar = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
        if abs(ar) < 1e-9: continue
        for y in range(max(0, int(min(y0, y1, y2))), min(H - 1, int(max(y0, y1, y2)) + 1) + 1):
            for x in range(max(0, int(min(x0, x1, x2))), min(W - 1, int(max(x0, x1, x2)) + 1) + 1):
                px, py = x + .5, y + .5; w1 = ((px - x0) * (y2 - y0) - (x2 - x0) * (py - y0)) / ar; w2 = ((x1 - x0) * (py - y0) - (px - x0) * (y1 - y0)) / ar; w0 = 1 - w1 - w2
                if w0 < 0 or w1 < 0 or w2 < 0: continue
                z = 1 / (w0 / Z[a] + w1 / Z[b] + w2 / Z[c])
                if z >= zb[y, x]: continue
                zb[y, x] = z; n0 = w0 * N[a, 0] + w1 * N[b, 0] + w2 * N[c, 0]; n1 = w0 * N[a, 1] + w1 * N[b, 1] + w2 * N[c, 1]; n2 = w0 * N[a, 2] + w1 * N[b, 2] + w2 * N[c, 2]; l = n0 * L[0] + n1 * L[1] + n2 * L[2]; l = .30 + .70 * abs(l) if l > 0 else .30 + .30 * abs(l)
                for k in range(3): img[y, x, k] = (w0 * C[a, k] + w1 * C[b, k] + w2 * C[c, k]) * l
def ve(pecas, olho, alvo, fov, saida, W=640, H=480, luz=(.4, .8, .45), fundo=(.10, .14, .17)):
    o = np.array(olho, float); f = np.array(alvo, float) - o; f /= np.linalg.norm(f); s = np.cross(f, [0, 1, 0]); s /= np.linalg.norm(s); u = np.cross(s, f); k = H / 2 / np.tan(np.radians(fov) / 2); img = np.zeros((H, W, 3), np.float32) + np.array(fundo, np.float32); zb = np.full((H, W), 1e9, np.float32); L = np.array(luz, np.float32); L /= np.linalg.norm(L)
    for d, cor in pecas: P = d['V'] - o; z = P @ f; x = P @ s; y = P @ u; zz = np.maximum(z, .01); C = d['C'][:, :3] if cor is None else np.broadcast_to(np.array(cor, np.float32), (len(z), 3)).copy(); _ras((W / 2 + x / zz * k).astype(np.float32), (H / 2 - y / zz * k).astype(np.float32), z.astype(np.float32), d['I'], np.ascontiguousarray(C).astype(np.float32), d['N'], W, H, img, zb, L)
    im = Image.fromarray((np.clip(img, 0, 1) ** .8 * 255).astype(np.uint8)); im.save(saida) if saida else None; return im
