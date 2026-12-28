"""Texturas das penas do Urutau (tudo gerado). Atlas 2048x2048: 4 tiras de 256x2048 (primária, primária chanfrada, secundária, cauda) + 4 células de 512x1024 (contorno A, B, C, cabeça).
Uso: python3 penas.py <pasta assets/texturas>"""
import sys, numpy as np, cv2
rng = np.random.default_rng(7)
def ruido(h, w, fy, fx, oit=4, g=0.55, sem=0):
	r = np.random.default_rng(sem); o = np.zeros((h, w), np.float32); a = 1.0; s = 0
	for i in range(oit):
		ny, nx = max(2, int(fy * 2 ** i)) + 3, max(2, int(fx * 2 ** i)) + 3
		o += a * cv2.resize(r.standard_normal((ny, nx)).astype(np.float32), (w, h), interpolation=cv2.INTER_CUBIC); s += a; a *= g
	return o / s
def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): return a * (1 - t) + b * t
def cor(*c): return np.array(c, np.float32)
CINZA = cor(.50, .455, .40); PARDO = cor(.36, .295, .235); PRETO = cor(.075, .06, .052); CANELA = cor(.50, .315, .185); PALIDO = cor(.74, .68, .575)
def pena(w, h, tipo, sem):
	"""devolve rgb, alfa, altura; linha 0 = PONTA (t=1), última = base"""
	S = 2; W, H = w * S, h * S; r = np.random.default_rng(sem)
	t = 1 - (np.arange(H, dtype=np.float32) + .5)[:, None] / H; s = ((np.arange(W, dtype=np.float32) + .5) / W * 2 - 1)[None, :]; t = np.repeat(t, W, 1); s = np.repeat(s, H, 0)
	asp = h / w  # comprimento em larguras
	longa = tipo in ("prim", "chan", "sec", "cauda")
	eixo = {"prim": -.42, "chan": -.38, "sec": -.22, "cauda": -.1}.get(tipo, 0.0) * (1 - .55 * t) + .03 * np.sin(t * 5 + sem)  # a raque não fica no meio
	d = s - eixo; lado = np.sign(d); 
	# contorno
	if tipo == "prim": wl = .97 * sm(0, .1, t) * np.sqrt(np.clip(1 - ((t - .80) / .20).clip(0) ** 2.6, 0, 1))
	elif tipo == "chan": wl = .97 * sm(0, .1, t) * mix(1, .60, sm(.48, .66, t)) * np.sqrt(np.clip(1 - ((t - .80) / .2).clip(0) ** 2.4, 0, 1))
	elif tipo in ("sec", "cauda"): wl = .97 * sm(0, .1, t) * np.sqrt(np.clip(1 - ((t - .86) / .14).clip(0) ** 3.0, 0, 1))
	elif tipo == "cab": wl = .86 * sm(-.02, .3, t) * np.sqrt(np.clip(1 - ((t - .35) / .65).clip(0) ** 2.0, 0, 1))
	else: wl = .95 * sm(-.05, .32, t) * np.sqrt(np.clip(1 - ((t - .52) / .48).clip(0) ** 2.3, 0, 1))
	bd = np.where(d > 0, wl - eixo * .0, wl + eixo * .0); lim = np.where(d > 0, np.maximum(.02, bd - eixo), np.maximum(.02, bd + eixo)); q = np.abs(d) / lim  # 0 raque .. 1 borda
	# barbas: nascem na raque e correm para a ponta
	inc = {"prim": .62, "chan": .62, "sec": .8, "cauda": .8}.get(tipo, 1.0); b = t * asp * 2 - np.abs(d) * inc * (1 + .35 * np.abs(d)); lado_i = (lado > 0)
	fb = 46.0 if not longa else 30.0; ond = ruido(H, W, 22, 5, 3, sem=sem + 1) * .10
	fase = (b + ond * .6) * fb; barba = .5 + .5 * np.cos(fase * 2 * np.pi / 2.0)
	# fendas: grupos de barbas que se separam
	gap = np.zeros((H, W), np.float32); nf = {"prim": 15, "chan": 15, "sec": 13, "cauda": 14, "cab": 9}.get(tipo, 10)
	for k in range(nf):
		b0 = r.uniform(asp * .35, asp * 2.0); l = r.choice([-1, 1]); prof = r.uniform(.15, .75) if not longa else r.uniform(.45, .85); la = r.uniform(.012, .05) * (1.6 if not longa else 1.0)
		abre = la * np.clip((q - prof) / (1 - prof), 0, 1) ** 1.3; m = (lado == l) * sm(1.0, .55, np.abs(b + ond * .5 - b0) / np.maximum(abre, 1e-4)) * (q > prof); gap = np.maximum(gap, m)
	# borda desfiada barba a barba
	idb = np.floor(fase / 2.0 + .5); hsh = np.modf(np.abs(np.sin(idb * 12.9898 + lado * 4.1 + sem) * 43758.5453))[0].astype(np.float32); franja = (.045 if longa else .15) * hsh + (.0 if longa else .05) * ruido(H, W, 9, 4, 2, sem=sem + 3)
	borda = 1 - franja - (.0 if longa else .03); fino = mix(1.0, barba, sm(borda - (.10 if longa else .34), borda, q)); aa = 2.2 / W / np.maximum(lim, .03) * 2
	alfa = sm(borda + aa, borda - aa, q) * (1 - gap) * sm(.0, .32, fino)
	# base felpuda: barbas soltas
	if not longa:
		fel = sm(.34, .10, t + ruido(H, W, 6, 5, 2, sem=sem + 5) * .06); solta = sm(.45, .75, .5 + .5 * np.cos((b * 24 + ruido(H, W, 30, 14, 3, sem=sem + 6) * 1.5) * 2 * np.pi)); alfa = alfa * mix(1, .25 + .75 * solta, fel)
	raque = np.abs(d) * (W / 2); lr = (mix(7.5, 1.6, t) if longa else mix(4.5, 1.0, t)) * S * .5 * (1.35 if longa else 1); mr = sm(lr + 1.5, lr - .5, raque) * (t < (.985 if longa else .93)); alfa = np.maximum(alfa * (t > .015), mr * (t < .97))
	# desenho
	v = ruido(H, W, 60 if not longa else 110, 9, 4, .6, sem + 8); g = ruido(H, W, 7 if not longa else 16, 3, 3, sem=sem + 9); p = ruido(H, W, 160, 70, 3, .8, sem + 10)
	C = lambda c: c[None, None, :]
	verm = sm(.05, .55, np.sin(b * (13 if not longa else 9) * 2 * np.pi / 2 + v * 5.5 + g * 3) * .8 + p * .5)[..., None]  # vermiculado
	if longa:
		nb = {"prim": 13, "chan": 13, "sec": 9, "cauda": 11}[tipo]; faixa = np.sin((t * nb + g * .22 + np.abs(d) * -.55) * 2 * np.pi); faixa = sm(-.35, .35, faixa + v * .55 + p * .25)[..., None]
		clara = mix(mix(C(PARDO), C(CINZA), sm(-.5, .8, g + v * .4)[..., None]), C(PALIDO), (sm(.2, 1.1, v + .3 * p) * .55)[..., None]); esc = mix(C(PRETO), C(PARDO) * .62, sm(-.3, 1.2, v + p * .3)[..., None])
		interna = sm(.1, .75, d if tipo != "cauda" else np.abs(d))[..., None]; rgb = mix(esc, mix(clara, clara * .62, interna), faixa * mix(.92, .55, interna)); rgb = mix(rgb, C(CANELA) * .8, (sm(.35, 1.0, g) * .4)[..., None])
	else:
		base = mix(C(PARDO), C(CINZA), sm(-.6, .6, g)[..., None]); rgb = mix(base * .62, base * 1.12, verm); rgb = mix(rgb, C(PALIDO), (sm(.62, .98, q + .25 * v) * sm(.3, .7, t) * {"A": .55, "B": .75, "C": .15, "cab": .35}[tipo])[..., None]); rgb = mix(rgb, C(CANELA), ({"A": .15, "B": .1, "C": .6, "cab": .25}[tipo] * sm(-.2, .8, g + .5 * v) * sm(.25, .6, t))[..., None])
		if tipo == "B":
			for sx in (-1, 1): e = np.hypot((d - sx * .42) / .24, (t - .74 - .04 * sx) / .075) + v * .25; rgb = mix(rgb, C(PALIDO) * .9, (sm(1.25, .5, e) * .5)[..., None]); rgb = mix(rgb, C(PRETO), (sm(.35, .1, np.abs(e - 1.25)) * .4)[..., None])
	# risco preto da raque (a marca do bicho), que abre em ponta de lança
	if longa: rl = .05 + .03 * v
	else: rl = ({"A": .06, "B": .05, "C": .13, "cab": .07}[tipo] * (1 + 1.1 * sm(.55, .86, t) * sm(1.0, .88, t)) + .035 * v + .03 * p * sm(.3, .6, t))
	risco = sm(rl + .05, rl - .03, np.abs(d) + .05 * np.abs(p) * .5) * (1 if longa else sm(.12, .4, t)); rgb = mix(rgb, C(PRETO), (risco * .93)[..., None])
	rgb = mix(rgb, C(cor(.30, .285, .27)), (sm(.36, .08, t) * (0 if longa else .8))[..., None])
	rgb = rgb * (0.80 + .28 * barba * sm(0, .15, q) + .06 * p)[..., None]; rgb = mix(rgb, C(cor(.30, .23, .16) if not longa else cor(.17, .12, .09)), (mr * .75)[..., None]); rgb = rgb * mix(.8, 1, sm(1.0, .85, q))[..., None]
	alt = barba * .9 * sm(0, .1, q) * (1.0 if not longa else .8) + 5.0 * np.sqrt(np.clip(1 - (raque / (lr + 2)) ** 2, 0, 1)) * mix(1, .3, t) + 1.4 * np.cos(np.clip(q, 0, 1) * 1.7) * 3 - gap * 3 + v * .7
	f = lambda x: cv2.resize(x.astype(np.float32), (w, h), interpolation=cv2.INTER_AREA)
	am = f(alfa); rgbm = f(rgb * alfa[..., None]) / np.maximum(am, 1e-3)[..., None]; return rgbm, am, f(alt)
def sangra(rgb, a, n=40):
	"""espalha a cor para fora do recorte: sem halo nos mips"""
	k = (a > .25).astype(np.float32); c = rgb * k[..., None]; w = k.copy(); 
	for r in (3, 9, 27, 81):
		cb = cv2.blur(c, (r, r)); wb = cv2.blur(w, (r, r)); vz = w < 1e-3; c[vz] = cb[vz]; w = np.where(vz, wb, w); m = w > 1e-6; c[vz & m] = c[vz & m] / w[vz & m][:, None]; w = (w > 1e-6).astype(np.float32)
	return np.where((a > .25)[..., None], rgb, c)
if __name__ == "__main__":
	sai = sys.argv[1]; N = 2048; rgb = np.zeros((N, N, 3), np.float32); a = np.zeros((N, N), np.float32); z = np.zeros((N, N), np.float32)
	cel = [(0, 0, 256, 2048, "prim"), (256, 0, 256, 2048, "chan"), (512, 0, 256, 2048, "sec"), (768, 0, 256, 2048, "cauda"), (1024, 0, 512, 1024, "A"), (1536, 0, 512, 1024, "B"), (1024, 1024, 512, 1024, "C"), (1536, 1024, 512, 1024, "cab")]
	nrm = np.zeros((N, N, 3), np.float32)
	for i, (x, y, w, h, tp) in enumerate(cel):
		m = 6; c, al, al2 = pena(w - 2 * m, h - 2 * m, tp, 30 + i * 11); cc = np.zeros((h, w, 3), np.float32); aa = np.zeros((h, w), np.float32); zz = np.zeros((h, w), np.float32); cc[m:-m, m:-m] = c; aa[m:-m, m:-m] = al; zz[m:-m, m:-m] = al2; cc = sangra(cc, aa)
		rgb[y:y + h, x:x + w] = cc; a[y:y + h, x:x + w] = aa; gx = cv2.Sobel(zz, cv2.CV_32F, 1, 0, ksize=3) / 8; gy = cv2.Sobel(zz, cv2.CV_32F, 0, 1, ksize=3) / 8; dentro = cv2.erode((aa > .3).astype(np.float32), np.ones((3, 3))); f = .9
		n = np.dstack([-gx * f * dentro, gy * f * dentro, np.ones_like(gx)]); n /= np.linalg.norm(n, axis=2, keepdims=True); hp = zz - cv2.GaussianBlur(zz, (0, 0), 6); nrm[y:y + h, x:x + w] = np.dstack([n[..., 0] * .5 + .5, n[..., 1] * .5 + .5, np.clip(.62 + hp * .22, 0, 1)])
	bgr = lambda x: (np.clip(x, 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8)
	cv2.imwrite(f"{sai}/chefe_pena.png", np.dstack([bgr(rgb), (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)]), [cv2.IMWRITE_PNG_COMPRESSION, 9]); cv2.imwrite(f"{sai}/chefe_pena_n.png", bgr(nrm), [cv2.IMWRITE_PNG_COMPRESSION, 9])
	fundo = np.full((N, N, 3), (.16, .22, .2), np.float32); cv2.imwrite(sys.argv[2] if len(sys.argv) > 2 else "/tmp/p.png", bgr(rgb * a[..., None] + fundo * (1 - a[..., None])))
