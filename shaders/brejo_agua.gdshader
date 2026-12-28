shader_type spatial;
// Água do Brejo: preta e opaca. O reflexo é marchado na própria tela (o plano é y = 0, então a conta é barata e limpa); onde a tela não alcança, vale o céu.
// Por cima dela: arrepio de vento em manchas, anéis, lentilha-d'água folha por folha, lodo raso na margem e a trilha da lua.
render_mode depth_draw_always, cull_back, ambient_light_disabled, shadows_disabled, specular_schlick_ggx;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
#include "res://shaders/mata_comum.gdshaderinc"
#include "res://shaders/brejo_onda.gdshaderinc"
#include "res://shaders/brejo_ceu.gdshaderinc"
uniform sampler2D tela_t : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D fundo_t : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D agua_t : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nuvem_t : repeat_enable, filter_linear_mipmap;
uniform sampler2D splat_t : repeat_disable, filter_linear_mipmap;
uniform sampler2D lentilha_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lentilha_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lodo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lodo_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform int passos = 28;
uniform vec3 heroi_vel = vec3(0.0);
uniform vec4 fatuos[14];                    // fogos-fátuos: xyz e tamanho
uniform vec3 fatuo_cor : source_color = vec3(0.45, 1.0, 0.38);
uniform vec3 agua_cor : source_color = vec3(0.012, 0.050, 0.044);
uniform float vento_f = 1.0;                // 0 espelho parado .. 1 noite normal .. 2 ameaça
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float fundo_z(sampler2D t, vec2 uv, mat4 ip) { float d = textureLod(t, uv, 0.0).r; float w = ip[2][3] * d + ip[3][3]; return -(ip[2][2] * d + ip[3][2]) / (abs(w) > 1e-7 ? w : 1e-7); }
void fragment() {
	vec2 p = wp.xz; vec3 V = nrm(CAMERA_POSITION_WORLD - wp); float d = distance(CAMERA_POSITION_WORLD, wp); vec4 s = texture(splat_t, (p * 2.0 + 544.5) / 1088.0); vec4 q = texture(ruido_t, p / 61.0); float prof = max(-altura_chao(p), 0.0);
	// superfície: marola mole por toda parte, arrepio fino em manchas que andam com o vento
	float t = relogio; vec2 a1 = texture(agua_t, p / 23.0 + vec2(t * 0.010, t * 0.006)).rg * 2.0 - 1.0, a2 = texture(agua_t, p / 14.0 - vec2(t * 0.012, -t * 0.009)).rg * 2.0 - 1.0; float sopra = smoothstep(0.46, 0.80, texture(ruido_t, p / 118.0 + vec2(t * 0.0032, t * 0.0011)).r + (q.g - 0.5) * 0.25) * vento_f;
	vec2 b1 = texture(agua_t, p / 5.1 + vec2(t * 0.050, t * 0.021)).ba * 2.0 - 1.0, b2 = texture(agua_t, p / 3.3 + vec2(-t * 0.031, t * 0.047)).ba * 2.0 - 1.0; float raso = smoothstep(0.0, 0.7, prof); vec2 inc = (a1 + a2) * 0.011 * (0.5 + 0.5 * vento_f) + (b1 + b2) * mix(0.0035, 0.036, sopra) * raso;
	vec3 an = aneis(p); inc += an.yz;
	// sopro das asas quando o herói passa rente
	vec2 dh = p - heroi.xz; float rh = length(dh); float baixo = smoothstep(3.6, 0.6, heroi.y) * step(-1.0, heroi.y); float so = baixo * exp(-rh * rh / 7.0) * sin(rh * 8.0 - t * 26.0) * 0.12; inc += dh / max(rh, 0.05) * so;
	// bichinhos que tocam a água: anéis miúdos sorteados por célula
	vec2 ce = floor(p / 9.0); vec2 cr = fract(sin(vec2(dot(ce, vec2(127.1, 311.7)), dot(ce, vec2(269.5, 183.3)))) * 43758.5); float ph = fract(t * 0.09 + cr.x * 7.0 + cr.y * 3.0) * 11.0; vec2 dc = p - (ce + 0.25 + 0.5 * cr) * 9.0; float rc = length(dc); float xc = rc - ph * 1.9; if (ph < 1.7 && d < 70.0) inc += dc / max(rc, 0.02) * exp(-xc * xc * 9.0) * sin(xc * 16.0) * 0.075 * (1.0 - ph / 1.7);
	vec3 n = nrm(vec3(-inc.x, 1.0, -inc.y)); vec3 R = reflect(-V, n); R.y = max(abs(R.y), 0.012); R = nrm(R);
	// lentilha-d'água
	float li = s.a * step(0.001, prof) + (q.a - 0.5) * 0.24 + (texture(ruido_t, p / 17.0).b - 0.5) * 0.5 - an.x * 1.5; vec2 ul = p / 6.0 + an.yz * 0.05; vec4 lc = texture(lentilha_c, ul); vec3 lr = texture(lentilha_r, ul).rgb; float lod = max(textureQueryLod(lentilha_c, ul).x, 0.0); float lar = 0.04 + 0.10 * lod; float cobre = smoothstep(1.0 - li - lar, 1.0 - li + lar, lc.a + 0.08) * step(0.02, lc.a) * smoothstep(0.02, 0.22, li); cobre = clamp(cobre, 0.0, 1.0);
	// lodo que se vê no raso
	vec2 pf = p - V.xz / max(V.y, 0.35) * min(prof, 1.5) * 0.7; float some_f = exp(-prof * 2.6); vec3 lama = texture(lodo_c, pf / 10.0).rgb * 0.55 * some_f;
	// reflexo marchado na tela
	vec3 ceu = ceu_base(R); vec3 rv = (VIEW_MATRIX * vec4(R, 0.0)).xyz; vec3 o = VERTEX; float conf = 0.0; vec3 rc3 = vec3(0.0); float L = rv.z > 0.0 ? min(200.0, (-o.z - 0.12) / rv.z * 0.98) : 200.0; vec4 h0 = PROJECTION_MATRIX * vec4(o, 1.0), h1 = PROJECTION_MATRIX * vec4(o + rv * L, 1.0);
	float k0 = 1.0 / max(h0.w, 1e-4), k1 = 1.0 / max(h1.w, 1e-4); vec2 s0 = h0.xy * k0, s1 = h1.xy * k1; vec2 ds = s1 - s0; vec2 lim = (mix(vec2(-1.0), vec2(1.0), step(vec2(0.0), ds)) - s0) / (abs(ds) + 1e-6) * sign(ds + 1e-9); float tm = clamp(min(lim.x, lim.y), 0.0, 1.0); float jit = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))); float ant = 0.0; float wa = h0.w; float achou = -1.0; float comp = length(ds * tm * VIEWPORT_SIZE) * 0.5; int np = min(passos, int(comp / 3.0) + 4);
	for (int i = 0; i < np; i++) {
		float e = tm * (float(i) + 0.4 + 0.6 * jit) / float(np); vec2 uv = (s0 + ds * e) * 0.5 + 0.5; float w = 1.0 / mix(k0, k1, e); float z = fundo_z(fundo_t, uv, INV_PROJECTION_MATRIX); float dif = w - z;
		if (dif > 0.02 && dif < 1.2 + abs(w - wa) * 1.6 + w * 0.012) { float a = ant, b = e; for (int k = 0; k < 5; k++) { float m = (a + b) * 0.5; vec2 um = (s0 + ds * m) * 0.5 + 0.5; if (1.0 / mix(k0, k1, m) > fundo_z(fundo_t, um, INV_PROJECTION_MATRIX)) b = m; else a = m; } achou = b; break; }
		ant = e; wa = w;
	}
	vec2 ur = vec2(-1.0); if (achou > 0.0) ur = (s0 + ds * achou) * 0.5 + 0.5; else if (rv.z < -0.001) { vec4 hi = PROJECTION_MATRIX * vec4(rv, 0.0); ur = hi.xy / max(hi.w, 1e-4) * 0.5 + 0.5; }
	if (min(ur.x, ur.y) > 0.0 && max(ur.x, ur.y) < 1.0) { vec2 u2 = ur; if (achou > 0.0 || textureLod(fundo_t, u2, 0.0).r < 1e-6) { rc3 = min(textureLod(tela_t, u2, 0.0).rgb, vec3(24.0)); float lr3 = dot(rc3, vec3(0.3, 0.55, 0.15)); rc3 /= 1.0 + max(lr3 - 0.45, 0.0) * 1.1; vec2 bo = smoothstep(vec2(0.0), vec2(0.10, 0.07), ur) * smoothstep(vec2(1.0), vec2(0.90, 0.88), ur); conf = bo.x * bo.y; } }
	vec3 refl = mix(ceu, rc3, conf);
	// trilha da lua: larga na vertical, estreita no lado, picotada pelo arrepio
	vec3 R0 = reflect(-V, nrm(vec3(-inc.x * 1.6, 1.0, -inc.y * 1.6))); R0.y = abs(R0.y); float az = atan(R0.x, -R0.z) - atan(lua_dir.x, -lua_dir.z); float el = asin(clamp(R0.y, -1.0, 1.0)) - asin(lua_dir.y); float visto = 1.0 - conf * step(0.0, achou) * 0.92; float risca = smoothstep(0.35, 0.8, texture(agua_t, p / 4.3 + vec2(t * 0.03)).b * 0.6 + texture(agua_t, p / 9.7 - vec2(t * 0.02)).a * 0.5); refl += lua_cor * lua_e * halo * (exp(-az * az / 0.0050 - el * el / 0.030) * (0.55 + 1.5 * risca) + exp(-az * az / 0.045 - el * el / 0.10) * 0.16) * visto * 0.24;
	// fogos-fátuos espelhados
	for (int i = 0; i < 14; i++) { vec4 f = fatuos[i]; if (f.w <= 0.0) continue; vec3 l = f.xyz + vec3(sin(t * 0.7 + float(i) * 2.0), sin(t * 1.1 + float(i)) * 0.5, cos(t * 0.6 + float(i) * 1.7)) * 1.2 - wp; float dl = length(l); l /= max(dl, 0.01); float azf = length(cross(nrm(vec3(l.x, 0.0, l.z)), nrm(vec3(R.x, 0.0, R.z)))); float me = step(0.0, dot(l.xz, R.xz)); float elf = l.y - R.y; float la = f.w * 0.9 / max(dl, 1.0); refl += fatuo_cor * me * exp(-azf * azf / (la * la + 0.00015) - elf * elf / (la * la * 7.0 + 0.004)) * 0.55 * (0.7 + 0.3 * sin(t * 2.3 + float(i) * 4.0)) * exp(-d * 0.006); }
	float c = clamp(dot(V, n), 0.0, 1.0); float F = mix(0.055, 1.0, pow(1.0 - c, 3.6)); vec2 ac = acorda(wp); float oc = mix(0.45, 1.0, s.b);
	vec3 corpo = agua_cor * (0.35 + 0.65 * smoothstep(0.0, 0.4, c)) * (1.0 + ac.x * 0.9) * 0.55; vec3 em = mix(corpo, refl, F) * mix(oc, 1.0, 0.5); em += vec3(1.0, 0.62, 0.22) * ac.y * (0.35 + 1.4 * risca) * 0.75 + vec3(0.10, 0.55, 0.30) * ac.x * pow(max(b1.x * b2.y, 0.0), 2.0) * 0.12 * raso;
	vec3 cl = lc.rgb * mix(vec3(0.72, 0.80, 0.55), vec3(1.05, 1.0, 0.62), q.b) * mix(0.55, 1.1, q.r); cl = desbota(cl, ac.x) * mix(0.5, 1.0, s.b); vec3 nl = nrm(vec3(-inc.x + lr.x * 2.0 - 1.0, 1.6, -inc.y + lr.y * 2.0 - 1.0));
	ALBEDO = mix(lama, cl * 0.85, cobre); EMISSION = mix(em, (ceu_base(vec3(0.0, 1.0, 0.0)) * 0.8 + ceu_base(nl) * 0.5) * cl * 1.1 + refl * F * 0.10 + vec3(0.12, 0.7, 0.35) * ac.x * smoothstep(0.80, 1.0, lr.b) * step(0.8, lc.a) * 0.10 + vec3(1.0, 0.62, 0.22) * ac.y * cl, cobre);
	NORMAL = nrm((VIEW_MATRIX * vec4(mix(n, nl, cobre), 0.0)).xyz); ROUGHNESS = mix(0.17 + 0.08 * smoothstep(20.0, 120.0, d), 0.55, cobre); SPECULAR = mix(0.07, 0.35, cobre); BACKLIGHT = cl * cobre * 0.25; AO = 1.0;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
