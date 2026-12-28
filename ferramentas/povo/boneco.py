"""Lê as peças do heroi.glb e monta o herói de barro numa pose, para ver peça nova no lugar dela sem abrir o Godot."""
from forja import *
import struct
def le_glb(arq):
    b = open(arq, "rb").read(); n = struct.unpack_from("<I", b, 12)[0]; j = json.loads(b[20:20 + n]); o0 = 28 + n; T = {5126: '<f4', 5121: 'u1', 5125: '<u4', 5123: '<u2'}; C = {"VEC3": 3, "VEC4": 4, "VEC2": 2, "SCALAR": 1}
    def ac(i): a = j["accessors"][i]; bv = j["bufferViews"][a["bufferView"]]; q = np.frombuffer(b, T[a["componentType"]], a["count"] * C[a["type"]], o0 + bv["byteOffset"]); return q.reshape(-1, C[a["type"]]) if C[a["type"]] > 1 else q
    r = {}
    for no in j["nodes"]: p = j["meshes"][no["mesh"]]["primitives"][0]; a = p["attributes"]; r[no["name"]] = Peca(ac(a["POSITION"]), ac(p["indices"]).reshape(-1, 3), ac(a["NORMAL"]), ac(a["COLOR_0"]) / 255., ac(a["TEXCOORD_0"]), ac(a["TEXCOORD_1"]) if "TEXCOORD_1" in a else None)
    return r
def euler(r):
    """Basis.from_euler do Godot (YXZ)"""
    x, y, z = r; cx, sx, cy, sy, cz, sz = np.cos(x), np.sin(x), np.cos(y), np.sin(y), np.cos(z), np.sin(z); X = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]]); Y = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]); Z = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]]); return Y @ X @ Z
def M4(R=np.eye(3), t=(0, 0, 0), s=1.): m = np.eye(4); m[:3, :3] = np.asarray(R) * s; m[:3, 3] = t; return m
def leva(p, m): R = m[:3, :3]; q = Peca(p.v @ R.T + m[:3, 3], p.f if np.linalg.det(R) > 0 else p.f[:, ::-1], nz(p.n @ R.T), p.cor, p.uv, p.uv2); return q
PAIRA = [[(0.30, 0.1, 0.72), (1.25, 0, -0.45), (0.35, 0, 0)], [(0.10, 0.1, 1.18), (-0.35, 0, -0.95), (0.45, 0, -0.15)], [(-0.80, -0.2, 0.95), (0.10, 0, -0.75), (0.55, 0, 0)]]
MEM = [((0.135, -0.085, -0.245), 1.0, ("braco", "manopla", "mao"), (0.172, 0.170)), ((0.140, -0.110, -0.10), 0.92, ("femur", "tibia", "tarso"), (0.203, 0.222)), ((0.125, -0.105, 0.055), 1.08, ("femur", "tibia", "tarso"), (0.203, 0.222))]
def quadros(abre=1., pose=PAIRA, cab=(0, 0, 0), abd=(-.1, 0, 0)):
    """matriz de cada peça: {nome: [M4,...]}"""
    q = {"torax": [np.eye(4)], "gola": [np.eye(4)], "cabeca": [M4(euler(cab), H.CAB)], "abdome": [M4(euler(abd), H.ABD)], "elitro": [], "lado": []}
    for s in (1, -1):
        L = np.diag([s, 1., 1., 1.]); q["lado"].append(L); Ry = euler((0, 1.02 * abre, 0)); Rx = euler((-.30 * abre, 0, 0)); Rz = euler((0, 0, .46 * abre)); q["elitro"].append(L @ M4(Ry @ Rx @ Rz, H.ELI))
        for (o, e, ns, ls), r in zip(MEM, pose):
            a = L @ M4(euler(r[0]), o, e); b = a @ M4(euler(r[1]), (0, -ls[0], 0)); c = b @ M4(euler(r[2]), (0, -ls[1], 0))
            for n, m in zip(ns, (a, b, c)): q.setdefault(n, []).append(m)
        z = nz(V(-.70, -.06, .72)); x = nz(np.cross([0, 1, 0], z)); y = np.cross(z, x); q.setdefault("olho", []).append(M4(euler(cab), H.CAB) @ L @ M4(np.stack([x, y, z], 1) * .0665, H.OLHO - H.CAB)); q.setdefault("antena", []).append(M4(euler(cab), H.CAB) @ L @ M4(np.eye(3), (.062, .04, -.2)))
    return q
_g = {}
def heroi(q, sem=()):
    if not _g: _g.update(le_glb(os.path.join(RAIZ, "assets", "malhas", "heroi.glb")))
    return [leva(_g[n], m) for n in ("torax", "gola", "cabeca", "abdome", "elitro", "olho", "antena", "braco", "manopla", "mao", "femur", "tibia", "tarso") if n not in sem for m in q[n]]
