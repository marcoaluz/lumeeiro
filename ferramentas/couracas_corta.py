"""Transforma os GLB do Meshy (ferramentas/couracas_meshy.py) nas peças que o besouro veste: peito, élitro (metade direita; a esquerda é espelho) e chifre.
Uso: python ferramentas/couracas_corta.py PASTA_DOS_GLB SAIDA.bin   e depois   godot --headless -s res://ferramentas/couracas_forja.gd -- SAIDA.bin
No Meshy a frente é +Y e o dorso é +Z; aqui a frente é -Z e o dorso +Y. O fundo do casco é tirado: por dentro é oco, para o élitro abrir.
Grava também assets/texturas/couraca_<estilo>_<peça>_{cor,rel,sup}.jpg (sup: R onde acende, G aspereza, B metal)."""
import io, json, struct, sys, numpy as np
from PIL import Image
E = sys.argv[1]; SAI = sys.argv[2]; TEX = "assets/texturas/"
# corte: linha entre peito e élitro no Meshy, y = c0 + c1*|x|. peito e elitro: caixa de destino [meia largura, y de baixo, y de cima, z da frente, z de trás], no referencial do corpo
C = {
 "ariete":   {"corte": (0.42, -0.30), "peito": (0.395, -0.03, 0.350, -0.450, 0.120), "elitro": (0.270, -0.120, 0.215, 0.000, 0.620)},
 "muralha":  {"corte": (0.46, -0.10), "peito": (0.420, -0.06, 0.370, -0.430, 0.120), "elitro": (0.345, -0.150, 0.270, -0.010, 0.640)},
 "vendaval": {"corte": (0.60, -0.06), "peito": (0.345, -0.02, 0.325, -0.440, 0.090), "elitro": (0.275, -0.100, 0.185, -0.020, 0.800)},
 "farol":    {"corte": (0.50, 0.00),  "peito": (0.375, -0.03, 0.340, -0.440, 0.105), "elitro": (0.280, -0.120, 0.225, 0.000, 0.640)}}
# chifre: altura final, ângulo para a frente (graus), giro no próprio eixo, onde a raiz encosta na testa, quanto da raiz some dentro da cabeça
H = {"ariete": (0.80, 42, 0, (0, 0.075, -0.255), 0.03), "muralha": (0.66, -56, 180, (0, 0.215, -0.320), 0.0), "vendaval": (0.74, 20, 0, (0, 0.085, -0.250), 0.03), "farol": (0.78, 26, 90, (0, 0.085, -0.265), 0.04)}
def glb(f):
    b = open(f, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); d = b[28 + n:]; p = j["meshes"][0]["primitives"][0]
    def ac(i):
        a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; o = v.get("byteOffset", 0) + a.get("byteOffset", 0); q = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]]; t = {5126: "<f4", 5125: "<u4", 5123: "<u2"}[a["componentType"]]
        assert v.get("byteStride", 0) in (0, q * int(t[2])); return np.frombuffer(d, t, a["count"] * q, o).reshape(-1, q)
    def im(i): v = j["bufferViews"][j["images"][j["textures"][i]["source"]]["bufferView"]]; o = v.get("byteOffset", 0); return Image.open(io.BytesIO(d[o:o + v["byteLength"]])).convert("RGB")
    m = j["materials"][p["material"]]; r = m["pbrMetallicRoughness"]; A = p["attributes"]
    return np.hstack([ac(A["POSITION"]), ac(A["NORMAL"]), ac(A["TEXCOORD_0"])]).astype(np.float64), ac(p["indices"]).reshape(-1, 3).astype(np.int64), im(r["baseColorTexture"]["index"]), im(m["normalTexture"]["index"]), im(r["metallicRoughnessTexture"]["index"])
def corta(v, t, f):
    """fica com o lado em que f(v) > 0; as arestas são cortadas no lugar exato"""
    s = f(v); novos = [v]; fim = []; n = len(v); d = s[t] > 0; q = d.sum(1); fim.append(t[q == 3])
    for k in (1, 2):
        for tr, dd in zip(t[q == k], d[q == k]):
            i = int(np.argmax(dd == (k == 1))); a, b, c = tr[i], tr[(i + 1) % 3], tr[(i + 2) % 3]
            ab = v[a] + (v[b] - v[a]) * (s[a] / (s[a] - s[b])); ac = v[a] + (v[c] - v[a]) * (s[a] / (s[a] - s[c])); novos.append(np.stack([ab, ac]))
            if k == 1: fim.append(np.array([[a, n, n + 1]]))
            else: fim.append(np.array([[n, b, c], [n, c, n + 1]]))
            n += 2
    return np.vstack(novos), np.vstack(fim)
def enxuga(v, t): u, r = np.unique(t, return_inverse=True); return v[u], r.reshape(-1, 3)
def oco(v, t):
    p = v[t][:, :, :3]; n = np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0]); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-12; m = np.stack([v[t][:, :, 3:6].mean(1)[:, 2], n[:, 2]]).min(0); z = p[:, :, 2].mean(1); fundo = z.min() + 0.30 * (z.max() - z.min()) # só o fundo chato: tirar mais que isso fura as saliências
    return t[~((m < -0.62) & (z < fundo))]
def caixa(v, alvo, meia):
    """leva a peça para o corpo: x simétrico, dorso para cima, frente para -Z"""
    L, y0, y1, z0, z1 = alvo; x, y, z = v[:, 0], v[:, 1], v[:, 2]; mx = np.percentile(np.abs(x), 99.8); a = np.percentile(z, 0.5), z.max(); b = y.max(), y.min(); e = np.array([L / mx, (y1 - y0) / (a[1] - a[0]), (z1 - z0) / (b[0] - b[1])])
    p = np.stack([x * e[0], y0 + (z - a[0]) * e[1], z0 + (b[0] - y) * e[2]], 1); n = np.stack([v[:, 3] / e[0], v[:, 5] / e[1], -v[:, 4] / e[2]], 1); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
    return np.hstack([p, n, v[:, 6:8], ((b[0] - y) / (b[0] - b[1]))[:, None]]), e
def chifre(v, h):
    alt, ang, giro, raiz, enterra = h; p, n = v[:, :3].copy(), v[:, 3:6].copy(); y0, y1 = p[:, 1].min(), p[:, 1].max(); k = (p[:, 1] - y0) / (y1 - y0); pe = p[p[:, 1] < y0 + 0.12 * (y1 - y0)]
    if raiz[1] < 0.12: p[:, 0] -= pe[:, 0].mean(); p[:, 2] -= pe[:, 2].mean(); p[:, 1] -= y0 # em pé, apoiado na raiz
    e = alt / (y1 - y0); p *= e; p[:, 1] -= enterra
    def gira(a, i, j): c, s = np.cos(np.radians(a)), np.sin(np.radians(a)); return lambda q: np.stack([q[:, w] if w not in (i, j) else (c * q[:, i] - s * q[:, j] if w == i else s * q[:, i] + c * q[:, j]) for w in range(3)], 1)
    g = gira(giro, 0, 2); r = gira(-ang, 1, 2) # deita para a frente (-Z)
    p = r(g(p * [1, 1, 1])); n = r(g(n)); return np.hstack([p + raiz, n, v[:, 6:8], (k if ang > 0 else 1 - k)[:, None]])
def luz(nome, c):
    """onde a peça acende: as janelas do Farol, os veios de prata do Vendaval, as quinas de bronze da Muralha, o vermelho vivo do Aríete"""
    a = np.asarray(c, np.float32) / 255; r, g, b = a[..., 0], a[..., 1], a[..., 2]; s = lambda x, i, f: np.clip((x - i) / (f - i), 0, 1) ** 2
    return {"farol": s(r, 0.72, 0.95) * s(g, 0.42, 0.72), "vendaval": s(np.minimum(r, g), 0.42, 0.72), "muralha": s(r - b, 0.16, 0.36), "ariete": s(r - g, 0.42, 0.72)}[nome]
cab = []; corpo = b""
for n in C:
    for peca in ("casco", "chifre"):
        v, t, cor, rel, mr = glb(f"{E}/{n}_{peca}.glb"); partes = {}
        if peca == "casco":
            c0, c1 = C[n]["corte"]; f = lambda q: q[:, 1] - (c0 + c1 * np.abs(q[:, 0])); t = oco(v, t); a = enxuga(*corta(v, t, lambda q: f(q) + 0.012)); b = enxuga(*corta(*enxuga(*corta(v, t, lambda q: -f(q))), lambda q: q[:, 0] - 0.002))
            partes["peito"] = (caixa(a[0], C[n]["peito"], False)[0], a[1]); partes["elitro"] = (caixa(b[0], C[n]["elitro"], True)[0], b[1])
        else: partes["chifre"] = (chifre(v, H[n]), t)
        for q, (w, i) in partes.items():
            i = i[:, ::-1] # o Godot conta a frente do triângulo ao contrário do glTF
            cab.append({"nome": f"{n}_{q}", "v": len(w), "i": int(i.size), "of": len(corpo)}); corpo += w.astype("<f4").tobytes() + i.astype("<u4").tobytes(); print(f"{n}_{q}", len(w), "pontos", len(i), "faces", w[:, :3].min(0).round(3), w[:, :3].max(0).round(3))
        T = 2048 if peca == "casco" else 1024; m = np.asarray(mr.resize((1024, 1024), Image.LANCZOS)).copy(); m[..., 0] = (luz(n, cor.resize((1024, 1024), Image.LANCZOS)) * 255).astype(np.uint8)
        for q, (im, l) in {"cor": (cor, T), "rel": (rel, T), "sup": (Image.fromarray(m), 1024 if peca == "casco" else 512)}.items(): im.resize((l, l), Image.LANCZOS).save(f"{TEX}couraca_{n}_{peca}_{q}.jpg", quality=93, subsampling=0)
j = json.dumps(cab).encode(); open(SAI, "wb").write(struct.pack("<I", len(j)) + j + corpo)
