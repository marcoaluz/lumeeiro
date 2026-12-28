"""Mariposa Imperatriz. Origem = centro do corpo; cabeça para -Z, dorso para +Y, asas no plano XZ (o shader bate e curva). Envergadura 46, corpo 14.
Uso: python3 mariposa.py saida.bin   (as texturas das asas saem de mariposa_asas.py)
Superfícies: pele, pelo, pelo_l, olho (com ossos); asa_a, asa_t (só o lado direito, UV = textura, K = (x, z, raiz..margem, frente..trás)); antena (K = andamento, farpa, sorteio, lado); coroa; tromba."""
import sys, numpy as np
from malha import *
from pelo import *
import pelo, mariposa_asas as asas
rng = np.random.default_rng(23); M = Malha(); OS = []; IX = {}; pelo.RALO = 1.0
def osso(nome, pai, pos): IX[nome] = len(OS); OS.append([nome, IX.get(pai, -1), [float(x) for x in pos]])
TOR = np.array([0, 0, -2.6]); CAB = np.array([0, .15, -5.0]); osso("raiz", "", (0, 0, 0)); osso("torax", "raiz", TOR); osso("cabeca", "torax", CAB)
ABZ = [-.4, 1.4, 3.1, 4.7, 6.2]; ABY = [-.05, -.10, -.18, -.28, -.40]
for i in range(5): osso("abd%d" % i, "torax" if i == 0 else "abd%d" % (i - 1), (0, ABY[i], ABZ[i]))
CREME = np.array([.80, .705, .575]); PRATA = np.array([.60, .60, .63]); SEPIA = np.array([.235, .135, .080]); CAFE = np.array([.050, .030, .024]); OURO_ = np.array([.66, .44, .22])
def bw(nome, n): return np.tile([IX[nome], 0, 0, 0], (n, 1)), np.tile([1., 0, 0, 0], (n, 1))
def pele(P, N, I, cor, B, W, tipo=0., and_=0., ao=1., uv=None):
	n = len(P); v = lambda x: np.broadcast_to(np.asarray(x, float), (n,)); M.junta("pele", P, N, I, C=np.c_[np.broadcast_to(cor, (n, 3)), v(ao)], UV=uv, K=np.stack([v(tipo), v(and_), rng.random(n), v(0.)], -1), B=B, W=W); return np.asarray(P, float), n3(np.asarray(N, float)), I, B, W
def elips(c, r, nome, cor, nt=26, nu=36, tipo=0., fn=None):
	th, ps = np.meshgrid(np.linspace(.03, np.pi - .03, nt), np.arange(nu) / nu * 2 * np.pi, indexing="ij"); d = np.stack([np.sin(th) * np.cos(ps), np.sin(th) * np.sin(ps), -np.cos(th)], -1); P = d * np.asarray(r)
	if fn is not None: P = fn(P)
	P = P + np.asarray(c); N = normais_grade(P, True, fora=np.asarray(c)); e = P.reshape(-1, 3); B, W = bw(nome, len(e)); return pele(e, N.reshape(-1, 3), grade(nt, nu, True), cor, B, W, tipo, np.repeat(np.linspace(0, 1, nt), nu), 1., np.stack([ps.ravel() / 6.283, th.ravel() / 3.1416], -1))
def fio_cor(a, b, v=.16): return lambda p, n: mix(np.asarray(a), np.asarray(b), rng.random((n, 1))) * rng.uniform(1 - v, 1 + v, (n, 1))
# ---------- tórax: manto de pelo comprido com colar escuro e duas ombreiras
tx = elips(TOR + (0, .05, .1), (2.05, 1.95, 2.75), "torax", CAFE, 28, 40)
def cor_tx(p, n):
	q = p - TOR; z = q[:, 2]; ax = np.abs(q[:, 0]); r = ruido3(p, 1.1, 5, 3); c = mix(CREME, PRATA, sm(-.4, .4, r)[:, None]); c = mix(c, SEPIA, (np.exp(-((ax - .95 - .15 * np.sin(z * 2)) / .22) ** 2) * sm(-.2, .5, q[:, 1]) * .9)[:, None]); c = mix(c, CAFE, (np.exp(-((z + 1.55 + .18 * np.cos(ax * 4)) / .26) ** 2) * .92)[:, None]); c = mix(c, CREME * 1.1, (np.exp(-((z + 2.05) / .22) ** 2) * .9)[:, None]); vt = sm(.0, -.9, q[:, 1]); c = mix(c, mix(SEPIA * 1.5, OURO_, .35), (vt * .72)[:, None]); return c * rng.uniform(.78, 1.16, (n, 1)) * mix(1, .72, sm(.2, .5, ruido3(p, 3., 9, 2)))[:, None]
rum = lambda p, n: np.stack([(p - TOR)[:, 0] * .25, -.05 + 0 * p[:, 0], np.full(len(p), 1.)], -1)
veste(M, "pelo", tx, 105., lambda p: mix(1.0, 1.9, sm(-2.4, 1.2, (p - TOR)[:, 2])) * mix(1, 1.25, sm(0, -1.5, (p - TOR)[:, 1])), .036, rum, cor_tx, rng, deita=.58, curva_=.55, tufo=.50, tufo_f=1.5, longe="pelo_l", ao=lambda p: mix(.55, 1, sm(-1.8, .4, (p - TOR)[:, 1])))
for s in (1, -1):  # ombreiras (tégulas): leques que cobrem a raiz da asa
	k = 620; a = rng.uniform(-.9, .9, k); r0 = rng.uniform(0, 1, k); p = TOR + np.stack([s * (1.35 + .35 * r0), 1.15 - .35 * r0, -.9 + a * .75], -1); nn = n3(np.stack([np.full(k, s * .65), np.full(k, .75), 0 * a], -1)); B, W = bw("torax", k); fios(M, "pelo", p, nn, n3(np.stack([np.full(k, s * .55), np.full(k, .10), .95 + a * .5], -1)) + rng.normal(0, .10, (k, 3)), rng.uniform(1.5, 2.5, k), .062, mix(CREME * 1.05, SEPIA, (np.abs(a) > .62)[:, None] * .8) * rng.uniform(.8, 1.15, (k, 1)), .95, B, W, .45, rng)
	fios(M, "pelo_l", p[::4], nn[::4], n3(np.stack([np.full(k, s * .55), np.full(k, .10), .95 + a * .5], -1))[::4], 2.0, .13, CREME, .95, B[::4], W[::4], .45, rng)
# ---------- abdome: gomos com faixas
def abdp(z): return np.interp(z, [-1.2, -.4, 1.4, 3.1, 4.7, 6.2, 7.4, 8.0], [1.20, 1.55, 1.72, 1.62, 1.36, 1.0, .55, .08]), np.interp(z, ABZ, ABY)
zz = np.linspace(-1.2, 8.0, 52); u = np.arange(30) / 30 * 2 * np.pi; Z, U = np.meshgrid(zz, u, indexing="ij"); R, Y = abdp(Z); R = R * (1 + .030 * np.sin((Z + .2) * 5.6)); P = np.stack([R * np.cos(U), Y + R * .95 * np.sin(U), Z], -1); N = normais_grade(P, True, fora=np.stack([0 * Z, Y, Z], -1)); e = P.reshape(-1, 3); n = len(e)
j = np.clip(np.searchsorted(ABZ, e[:, 2]) - 1, 0, 4); B = np.zeros((n, 4)); W = np.zeros((n, 4)); f = np.clip((e[:, 2] - np.array(ABZ)[j]) / 1.6, 0, 1); B[:, 0] = [IX["abd%d" % q] for q in j]; B[:, 1] = [IX["abd%d" % min(4, q + 1)] for q in j]; W[:, 1] = sm(.45, 1.0, f) * (j < 4) * .5; W[:, 0] = 1 - W[:, 1]
ab = pele(e, N.reshape(-1, 3), grade(52, 30, True), CAFE, B, W, 0., np.repeat(np.linspace(0, 1, 52), 30), 1., np.stack([U.ravel() / 6.283, np.repeat(np.linspace(0, 1, 52), 30)], -1))
def cor_ab(p, n): z = p[:, 2]; fa = np.abs(((z + .2) / 1.12) % 1 - .5) * 2; alt = p[:, 1] - np.interp(z, ABZ, ABY); c = mix(CREME * .96, PRATA, sm(-.3, .4, ruido3(p, 1.3, 7, 2))[:, None]); c = mix(c, SEPIA * .75, (sm(.42, .12, fa) * sm(-.9, .1, alt))[:, None]); c = mix(c, CAFE, (np.exp(-(p[:, 0] / .30) ** 2) * sm(.4, 1.0, alt) * .85)[:, None]); c = mix(c, mix(SEPIA * 1.35, OURO_, .30), (sm(-.1, -1.0, alt) * .66)[:, None]); return c * rng.uniform(.76, 1.15, (n, 1))
veste(M, "pelo", ab, 100., lambda p: np.interp(p[:, 2], [-1, 3, 6, 8], [1.0, .80, .90, 1.6]), .036, lambda p, n: np.tile([0, -.06, 1.], (len(p), 1)), cor_ab, rng, deita=.70, curva_=.45, tufo=.34, tufo_f=1.8, longe="pelo_l", ao=lambda p: mix(.6, 1, sm(-1.4, .3, p[:, 1])))
# ---------- cabeça
cb = elips(CAB + (0, 0, -.35), (1.12, 1.05, .98), "cabeca", CAFE, 20, 28); OL = (np.array([1.02, .10, -.62]), 1.02)
def fora_olho(p): q = p - CAB; return np.minimum(np.linalg.norm(q - OL[0], axis=1), np.linalg.norm(q - OL[0] * (-1, 1, 1), axis=1)) - OL[1]
veste(M, "pelo", cb, lambda p: 150. * sm(-.10, .06, fora_olho(p)), lambda p: mix(.32, .75, sm(-1.0, .3, (p - CAB)[:, 2])), .040, lambda p, n: np.stack([(p - CAB)[:, 0] * .4, .55 + 0 * p[:, 0], np.full(len(p), .8)], -1), fio_cor(CREME * 1.08, PRATA), rng, deita=.52, tufo=.32, longe="pelo_l")
for s in (1, -1):
	c = CAB + OL[0] * (s, 1, 1); r = OL[1]; ez = n3(np.array([s * .80, .10, -.60])); ex = n3(np.cross([0, 1., 0], ez)); ey = np.cross(ez, ex); BO = np.stack([ex, ey, ez], 1); Rr, A = np.meshgrid(np.linspace(0, 1, 20) * 2.0, np.arange(40) / 40 * 2 * np.pi, indexing="ij"); dn = np.stack([np.sin(Rr) * np.cos(A), np.sin(Rr) * np.sin(A), np.cos(Rr)], -1).reshape(-1, 3); B, W = bw("cabeca", len(dn)); M.junta("olho", c + dn @ BO.T * r * (1, 1.08, 1), dn @ BO.T, grade(20, 40, True), T=np.c_[np.tile(ex, (len(dn), 1)), np.ones(len(dn))], UV=dn[:, :2] * .5 + .5, UV2=np.c_[Rr.ravel(), A.ravel()], K=np.tile([.75, r, s, 9], (len(dn), 1)), B=B, W=W)
	k = 330; a = rng.uniform(0, 2 * np.pi, k); rr = 1.05 * r; p = c + (np.stack([np.cos(a) * .98, np.sin(a) * .98, np.full(k, -.12)], -1) @ BO.T) * rr; nn = n3(p - c); B, W = bw("cabeca", k); fios(M, "pelo", p, nn, nn * .7 + ez * .35 + rng.normal(0, .12, (k, 3)), rng.uniform(.28, .55, k), .036, CREME * rng.uniform(.8, 1.2, (k, 1)), 1., B, W, .2, rng)  # cílios de prata
	# palpo labial, em foice, coberto de escamas
	C = curva([CAB + (s * .30, -.70, -.75), CAB + (s * .52, -.95, -1.55), CAB + (s * .58, -.35, -2.15), CAB + (s * .46, .45, -2.25)], 22); q = np.linspace(0, 1, 22); P, N, _ = tubo(C, np.interp(q, [0, .3, .7, 1], [.26, .34, .24, .04]), 14); e = P.reshape(-1, 3); B, W = bw("cabeca", len(e)); pl = pele(e, N.reshape(-1, 3), grade(22, 14, True), CAFE, B, W, 0., np.repeat(q, 14)); Tg = n3(np.gradient(C, axis=0)); veste(M, "pelo", pl, 190., .34, .040, lambda p, n: Tg[np.linalg.norm(p[:, None] - C[None], axis=2).argmin(1)], lambda p, n: mix(CREME, SEPIA * .8, (rng.random((n, 1)) < .35) * 1.) * rng.uniform(.8, 1.15, (n, 1)), rng, deita=.6, longe="pelo_l")
# ---------- patas: seis, com calça de pelo
QUA = [np.array(x) for x in ((.95, -1.35, -4.0), (1.15, -1.45, -2.6), (1.10, -1.35, -1.2))]; SEG = [("femur", 2.7), ("tibia", 3.0), ("tarso", 2.6)]
for i in range(3):
	for l, s in (("D", 1), ("E", -1)):
		y0 = QUA[i] * (s, 1, 1); pai = "torax"
		for nm_, comp in SEG:
			nm = "%s%d%s" % (nm_, i, l); osso(nm, pai, y0); pai = nm; q = np.linspace(-.03, 1.0 if nm_ == "tarso" else 1.03, 12); C = y0 + np.stack([0 * q, -comp * q, 0 * q], -1); R = np.interp(np.clip(q, 0, 1), *{"femur": ([0, .4, 1], [.24, .30, .18]), "tibia": ([0, .5, 1], [.18, .20, .13]), "tarso": ([0, .5, .92, 1], [.11, .09, .05, .01])}[nm_]); P, N, _ = tubo(C, R, 10, (1, 0, 0)); e = P.reshape(-1, 3); B, W = bw(nm, len(e)); cn = pele(e, N.reshape(-1, 3), grade(12, 10, True), CAFE * 1.2, B, W, 1., np.repeat(np.clip(q, 0, 1), 10)); de = {"femur": 120, "tibia": 120, "tarso": 70}[nm_]; cp = {"femur": .62, "tibia": .55, "tarso": .20}[nm_]
			fx = lambda p, n, y0=y0, comp=comp: mix(CREME, SEPIA * .7, (np.abs((((y0[1] - p[:, 1]) / comp) * 2.4) % 1 - .5) < .22)[:, None] * 1.) * rng.uniform(.8, 1.15, (n, 1)); veste(M, "pelo", cn, de, cp, .040, lambda p, n: np.tile([0, -1., 0], (len(p), 1)), fx, rng, deita=.62, tufo=.28, longe="pelo_l"); y0 = y0 + (0, -comp, 0)
		for z in (-.12, .12): q = np.linspace(0, 1, 7); C = y0 + np.stack([s * z * (1 + q), .06 - .30 * q + .22 * q ** 2, -.42 * np.sin(q * 1.9)], -1); P, N, _ = tubo(C, .055 * (1 - q) + .004, 6); e = P.reshape(-1, 3); B, W = bw(pai, len(e)); pele(e, N.reshape(-1, 3), grade(7, 6, True), CAFE * .5, B, W, 1.)
# ---------- asas
for k, nome, nr, nv in (("a", "asa_a", 64, 40), ("t", "asa_t", 52, 44)):
	q, v = np.meshgrid(np.linspace(0, 1, nr) ** .9, np.linspace(0, 1, nv), indexing="ij"); x, z = asas.ponto(k, q, v); x0, z0, x1, z1 = asas.ASA[k]["ret"]; P = np.stack([x, 0 * x, z], -1).reshape(-1, 3); m = len(P); M.junta(nome, P, np.tile([0, 1., 0], (m, 1)), grade(nr, nv), T=np.tile([1., 0, 0, -1], (m, 1)), UV=np.stack([(x - x0) / (x1 - x0), (z - z0) / (z1 - z0)], -1).reshape(-1, 2), K=np.stack([x, z, q, v], -1).reshape(-1, 4))
# ---------- antena de pluma (lado direito, raiz na origem, aponta para -Z e abre para +X); o shader curva e espelha
nq = 76; t = np.linspace(0, 1, nq); C = curva([(0, 0, 0), (.9, .55, -2.0), (2.6, 1.05, -4.6), (5.2, 1.0, -6.6), (7.6, .5, -7.4)], nq); Tg = n3(np.gradient(C, axis=0)); L_ = np.linalg.norm(np.diff(C, axis=0), axis=1).sum(); P, N, _ = tubo(C, np.interp(t, [0, .05, .8, 1], [.10, .085, .035, .008]), 7); e = P.reshape(-1, 3); M.junta("antena", e, N.reshape(-1, 3), grade(nq, 7, True), C=np.tile([*(SEPIA * .8), 1], (len(e), 1)), K=np.stack([np.repeat(t, 7), 0 * e[:, 0], 0 * e[:, 0], 0 * e[:, 0]], -1), UV=np.zeros((len(e), 2)))
for lado in (1, -1):
	nb = 150; tb = np.linspace(.05, .985, nb); ib = np.interp(tb, t, np.arange(nq)); p0 = np.stack([np.interp(tb, t, C[:, i]) for i in range(3)], -1); tg = n3(np.stack([np.interp(tb, t, Tg[:, i]) for i in range(3)], -1)); lat = n3(np.cross(tg, [0, 1., 0])) * lado; comp = 1.35 * np.sin(np.clip(tb * 1.02, 0, 1) ** .62 * np.pi) ** .75 * rng.uniform(.93, 1.05, nb) + .06; qs = np.linspace(0, 1, 6); d = n3(lat * .88 + tg * .42 + np.array([0, -.22, 0])); w = n3(np.cross(d, [0, 1., 0]))
	for face in (0,):
		Q = p0[:, None] + d[:, None] * (comp[:, None] * qs)[..., None] + tg[:, None] * (comp[:, None] * .30 * qs ** 2)[..., None] + np.array([0, -.16, 0]) * (comp[:, None] * qs ** 2)[..., None]; la = .040 * (1 - .75 * qs); V = np.stack([Q + w[:, None] * la[None, :, None], Q - w[:, None] * la[None, :, None]], 2).reshape(-1, 3); m = nb * 12; I = np.concatenate([np.array([[a * 2, a * 2 + 1, a * 2 + 2], [a * 2 + 1, a * 2 + 3, a * 2 + 2]]) for a in range(5)])[None] + (np.arange(nb) * 12)[:, None, None]; M.junta("antena", V, np.tile([0, 1., 0], (m, 1)), I.reshape(-1, 3), C=np.tile([*(CREME * .85), 1], (m, 1)), K=np.stack([np.repeat(tb, 12), np.tile(np.repeat(qs, 2), nb), np.repeat(rng.random(nb), 12), np.full(m, lado)], -1), UV=np.stack([np.tile(np.repeat(qs, 2), nb), np.tile([1., -1.], nb * 6)], -1))
# ---------- coroa: cerdas em lança, num leque de rainha
for i in range(11):
	a = (i - 5) / 5.; al = 5.0 * (1 - .45 * abs(a) ** 1.3) * (1 if i % 2 else .62); b = np.array([a * .98, .78 - .20 * a * a, -.05 + .25 * abs(a)]) + CAB + (0, 0, -.25); d = n3(np.array([a * .80, 1., .30 + .10 * abs(a)])); q = np.linspace(0, 1, 26); C = b + d * (q * al)[:, None] + np.array([a * .55, 0, .55]) * (q ** 2 * al * .30)[:, None]; R = np.interp(q, [0, .10, .52, .70, .82, 1], [.13, .10, .07, .21, .18, .006]); P, N, _ = tubo(C, R, 10, (1, 0, 0), .55); e = P.reshape(-1, 3); M.junta("coroa", e - CAB, N.reshape(-1, 3), grade(26, 10, True), C=np.tile([.78, .76, .70, 1], (len(e), 1)), K=np.stack([np.repeat(q, 10), np.full(len(e), a), np.full(len(e), 0.), rng.random(len(e))], -1))
	T_ = n3(np.gradient(C, axis=0)); k = 46; j = rng.integers(3, 17, k); an = rng.uniform(0, 2 * np.pi, k); dr = np.stack([np.cos(an), 0 * an, np.sin(an)], -1); B, W = bw("cabeca", k); fios(M, "pelo", C[j], dr, dr * .4 + T_[j], rng.uniform(.25, .55, k), .028, mix(CREME * 1.2, PRATA, rng.random((k, 1))), 1., B, W, .2, rng)
# ---------- tromba: tubo reto de referência; K = (andamento, ângulo em volta)
nt = 150; q, a = np.meshgrid(np.linspace(0, 1, nt), np.arange(9) / 9 * 2 * np.pi, indexing="ij"); P = np.stack([np.cos(a) * .1, np.sin(a) * .1, -q * 10], -1).reshape(-1, 3); M.junta("tromba", P, n3(P * (1, 1, 0) + 1e-6), grade(nt, 9, True), K=np.stack([q.ravel(), a.ravel(), 0 * q.ravel(), 0 * q.ravel()], -1), UV=np.stack([a.ravel() / 6.283, q.ravel()], -1))
# ---------- grãos da morte: pontos sorteados dentro das asas, com a hora em que a borda os alcança (mesma conta de chefe_mariposa_asa.gdshader)
from PIL import Image
GR = []
for k, tr, qt in (("a", 0, 1500), ("t", 1, 1300)):
	im = np.asarray(Image.open("%s/chefe_mariposa_%s.webp" % (asas.TX, k)))[..., 3]; dd = np.asarray(Image.open("%s/chefe_mariposa_%sd.webp" % (asas.TX, k)))[..., 1]; ys, xs = np.nonzero(im[::2, ::2][:dd.shape[0], :dd.shape[1]] > 128); q = rng.integers(0, len(ys), qt); x0, z0, x1, z1 = asas.ASA[k]["ret"]; b = dd[ys[q], xs[q]] / 255.; hora = (b + rng.normal(0, .05, qt) + .22) / 1.42; GR += np.round(np.stack([x0 + (xs[q] + .5) / dd.shape[1] * (x1 - x0), z0 + (ys[q] + .5) / dd.shape[0] * (z1 - z0), hora, (1 + tr * 2 + rng.random(qt) * .98) * rng.choice([-1, 1], qt)], -1), 3).ravel().tolist()
M.grava(sys.argv[1], {"graos": GR, "com_osso": ["pele", "pelo", "pelo_l", "olho"], "sem_k": ["pelo", "pelo_l"], "ossos": OS, "cab": CAB.tolist(), "ocelo": list(asas.OCELO), "raiz_a": list(asas.ASA["a"]["raiz"]), "raiz_t": list(asas.ASA["t"]["raiz"]), "ret_a": list(asas.ASA["a"]["ret"]), "ret_t": list(asas.ASA["t"]["ret"])})
