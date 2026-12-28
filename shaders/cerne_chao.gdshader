shader_type spatial;
// Chão de lenho cortado: os anéis de crescimento da Árvore-Mãe em volta do centro. O fio da madeira (cerne_lenho) corre ao longo do anel; por cima, serragem dourada, resina endurecida, piche e micélio.
// Splat: R resina preta, G serragem, B oclusão, A micélio. Arena (raio 56): inclinação xy, altura, canais de seiva.
#include "res://shaders/cerne_comum.gdshaderinc"
uniform sampler2D splat_t : repeat_disable, filter_linear_mipmap;
uniform sampler2D arena_t : repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D lenho_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lenho_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D areia_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D areia_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D podre_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 centro = vec2(0.0);
varying vec3 wp;
vec2 uvs(vec2 p) { return (p * 2.0 + 544.5) / 1088.0; }
vec3 normal_de(vec2 p) { float e = 1.0; return nrm(vec3(altura_chao(p - vec2(e, 0.0)) - altura_chao(p + vec2(e, 0.0)), 2.0 * e, altura_chao(p - vec2(0.0, e)) - altura_chao(p + vec2(0.0, e)))); }
// serragem empilhada levanta o chão; o anel gravado o afunda
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float saia = VERTEX.y; float h = altura_chao(wp.xz); float d = distance(wp.xz, olho.xz); wp.y = h; float k = smoothstep(44.0, 22.0, d);
	if (k > 0.0) { float s = textureLod(splat_t, uvs(wp.xz), 0.0).g; float q = textureLod(ruido_t, wp.xz / 19.0, 2.0).r; float r = length(wp.xz); wp.y += k * (s * (q - 0.25) * 0.42 + 0.10 * sin(r * 2.1 + (q - 0.5) * 9.0) * smoothstep(52.0, 60.0, r)); }
	wp.y += saia; VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; NORMAL = vec3(0.0, 1.0, 0.0);
}
struct Fio { vec3 c; vec4 r; vec2 t; };
// lê o lenho com o fio ao longo do anel; a volta tem número inteiro de repetições, que dobra de faixa em faixa
void anel(float raio, float ang, float faixa, out vec3 c, out vec4 r) { float rf = 7.0 * exp2(faixa); float voltas = max(1.0, floor(TAU * rf * 1.35 / 8.0 + 0.5)); vec2 uv = vec2(raio / 8.0 + faixa * 0.37, ang / TAU * voltas); vec2 dx = vec2(dFdx(raio) / 8.0, dFdx(wp.x) * -wp.z / max(dot(wp.xz, wp.xz), 1.0) + dFdx(wp.z) * wp.x / max(dot(wp.xz, wp.xz), 1.0)); vec2 dy = vec2(dFdy(raio) / 8.0, dFdy(wp.x) * -wp.z / max(dot(wp.xz, wp.xz), 1.0) + dFdy(wp.z) * wp.x / max(dot(wp.xz, wp.xz), 1.0)); dx.y *= voltas / TAU; dy.y *= voltas / TAU; c = textureGrad(lenho_c, uv, dx, dy).rgb; r = textureGrad(lenho_r, uv, dx, dy); }
void fragment() {
	vec2 p = wp.xz; if (length(p) > 132.4 + 1.6 * texture(ruido_t, p / 9.0).r) discard;  // daí para fora é a parede
	vec4 s = texture(splat_t, uvs(p)); s.a = clamp((s.a - 0.1) / 0.9, 0.0, 1.0); vec4 q = texture(ruido_t, p / 97.0), q2 = texture(ruido_t, p / 23.0), q3 = texture(ruido_t, p / 7.3); float d = distance(wp, olho); vec2 pc = p - centro; float r0 = length(pc); float ang = atan(pc.y, pc.x); vec3 n0 = normal_de(p);
	float raio = r0 + (q.r - 0.5) * 11.0 * smoothstep(20.0, 70.0, r0) + (q2.b - 0.5) * 1.6; float fx = log2(max(raio, 4.0) / 7.0); float f0 = floor(fx), fk = smoothstep(0.35, 0.65, fract(fx)); vec3 c1, c2; vec4 r1, r2; anel(raio, ang, f0, c1, r1); anel(raio, ang, f0 + 1.0, c2, r2); vec3 c = mix(c1, c2, fk); vec4 r = mix(r1, r2, fk); float veia = clamp((r.a - 0.1) / 0.9, 0.0, 1.0);
	// eixos do anel: a inclinação do mapa (x através, y ao longo do fio) vira normal do mundo
	vec2 er = r0 > 0.01 ? pc / r0 : vec2(1.0, 0.0); vec2 et = vec2(-er.y, er.x); vec2 xy = (r.xy * 2.0 - 1.0); vec2 inc = (er * xy.x + et * xy.y) * mix(0.80, 0.30, smoothstep(12.0, 60.0, d));
	// anéis largos: claro e escuro, com degrau de lenho tardio
	float an = raio * 0.42 + sin(raio * 0.19) * 1.1 + q.g * 1.2; float ka = fract(an); float fa = fwidth(an); float tard = smoothstep(0.58, 0.95, ka) * (1.0 - smoothstep(0.96, 1.0, ka)); tard = mix(tard, 0.22, smoothstep(0.25, 0.8, fa)); c *= mix(vec3(1.10, 1.04, 0.94), vec3(0.42, 0.32, 0.27), tard * 0.85) * mix(0.72, 1.12, fract(sin(floor(an) * 12.98) * 43.7) * (1.0 - smoothstep(0.3, 0.9, fa)) + 0.5 * smoothstep(0.3, 0.9, fa));
	inc += er * (smoothstep(0.95, 0.985, ka) - smoothstep(0.55, 0.75, ka) * (1.0 - smoothstep(0.75, 0.95, ka)) * 0.35) * 0.55 * (1.0 - smoothstep(0.10, 0.4, fa));
	// raios medulares fora da arena
	float rm = potz(1.0 - abs(texture(ruido_t, vec2(ang / TAU * 14.0, raio * 0.006)).a - 0.5) * 2.0, 40.0) * smoothstep(46.0, 60.0, r0); c *= 1.0 - 0.55 * rm; veia = max(veia * 0.8, rm * 0.7);
	float fundo = 0.0; float arv = 0.0;
	if (r0 < 56.0) { vec4 ar = texture(arena_t, pc / 112.0 + 0.5); float k = smoothstep(55.0, 49.5, r0); vec2 ix = (ar.xy * 2.0 - 1.0); inc += ix * 1.25 * k * mix(1.0, 0.65, smoothstep(30.0, 90.0, d)); fundo = smoothstep(0.62, 0.30, ar.b) * k; arv = clamp((ar.a - 0.1) / 0.9, 0.0, 1.0) * k; c *= mix(1.0, 0.62 + 0.55 * ar.b, k) * (1.0 - 0.60 * fundo); veia = mix(veia * (1.0 - 0.65 * k), 1.0, 0.0) + arv; c = mix(c, c * vec3(0.55, 0.42, 0.36), arv * 0.55 * k); }
	vec3 rp = texture(podre_r, vec2(raio, ang * 40.0) / 1.7).rgb; float perto = smoothstep(14.0, 4.0, d); c *= mix(1.0, 0.72 + 0.46 * rp.b, perto * 0.5); c *= mix(vec3(0.70, 0.66, 0.66), vec3(1.14, 1.04, 0.92), q.b) * mix(0.75, 1.1, q2.r);
	// serragem dourada, em montinhos e nos sulcos
	vec3 sc = texture(areia_c, p / 3.1).rgb, sr = texture(areia_r, p / 3.1).rgb; float ws = smoothstep(-0.22, 0.22, s.g - 0.56 + (sr.b - r.b) * 0.35 + (q2.a - 0.5) * 0.55 + fundo * 0.22 + (q3.r - 0.5) * 0.25); c = mix(c, (vec3(dot(sc, vec3(0.33))) * vec3(0.88, 0.66, 0.38) + sc * 0.18) * mix(0.55, 1.12, q3.b) * mix(0.7, 1.05, q2.b), ws * 0.92); inc = mix(inc, (sr.xy * 2.0 - 1.0) * 0.75, ws);
	vec2 a = acorda(wp); float lp = lume_perto(wp); vec2 sv = seiva_em(wp); float viva = max(a.x, sv.x);
	// resina dourada endurecida (some sob a serragem) e piche
	float wa = smoothstep(0.78, 0.86, q2.g * 0.75 + q.a * 0.35 + (q3.b - 0.5) * 0.10) * (1.0 - ws) * smoothstep(20.0, 34.0, r0); float rz = s.r * 1.1 + (q3.g - 0.5) * 0.42 + (q2.r - 0.5) * 0.35 + (0.5 - r.b) * 0.12 - 0.62 - 1.2 * clamp(viva * 0.75 + lp, 0.0, 1.0); float wr = smoothstep(0.0, 0.05, rz); float bo = smoothstep(0.0, 0.05, rz) * smoothstep(0.18, 0.05, rz); wa *= 1.0 - wr;
	float fio = potz(1.0 - abs(texture(ruido_t, p / 13.0 + q2.rg * 0.16).r - 0.5) * 2.0, 26.0) + 0.7 * potz(1.0 - abs(texture(ruido_t, p / 5.1 + q2.ba * 0.20).b - 0.5) * 2.0, 30.0); float mic = fio * smoothstep(0.35, 0.80, s.a + (q2.b - 0.5) * 0.5) * (1.0 - wr); c = mix(c, vec3(0.62, 0.66, 0.54), clamp(mic * 0.7, 0.0, 0.6));
	float mo = smoothstep(0.44, 0.66, q.a * 0.6 + q2.b * 0.45 + (0.5 - r.b) * 0.25) * (1.0 - ws); c *= mix(1.0, 0.68, mo); c = desbota(c, clamp(0.30 + 0.45 * viva, 0.0, 1.0)) * mix(0.35, 1.0, s.b) * mix(vec3(0.82, 0.89, 1.02), vec3(1.03, 1.0, 0.93), viva); c = mix(c, vec3(0.23, 0.080, 0.012) * (0.25 + 1.3 * q3.b * q3.b + 0.5 * smoothstep(0.62, 0.68, q3.a)), wa * 0.72); c = mix(c, vec3(0.010, 0.011, 0.014), wr);
	inc *= 1.0 - 0.80 * max(wr, wa * 0.85); vec2 gq = vec2(q3.r - q3.g, q3.b - q3.a) * 0.16; inc += gq * max(wr, wa); vec3 n = nrm(n0 + vec3(inc.x, 0.0, inc.y));
	float corre = smoothstep(0.30, 0.85, texture(ruido_t, vec2(raio * 0.021 - relogio * 0.020, ang * 0.9)).g); float cav = smoothstep(0.05, 0.60, r.b); vec3 V = VIEW; vec3 nv = nrm((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec3 em = FOGO_FATUO * mic * (0.12 + 0.10 * viva) * pulsa(q.g) * (1.0 + 1.6 * smoothstep(9.0, 2.0, distance(wp, heroi))); float bg = 1.0 - ws * 0.8;
	em += OURO * veia * (0.8 + 0.8 * corre) * lp * 2.0 * bg * falha(0.3) + OURO * (veia * 1.2 + 0.05 + ws * 0.05) * a.y * 1.5 * bg + OURO * veia * a.x * 0.08 * bg; em += (mix(vec3(1.0, 0.44, 0.08), vec3(1.0, 0.66, 0.22), corre) * (veia * veia + veia * 0.25) * (0.7 + 1.5 * corre) * mix(0.18, 1.5, smoothstep(0.40, 0.66, q2.a)) + vec3(1.0, 0.56, 0.15) * arv * 1.9) * sv.x * bg + vec3(1.0, 0.78, 0.44) * (veia * 2.6 + 0.25) * sv.y * 1.6; em += vec3(1.0, 0.42, 0.05) * wa * (0.015 + 0.25 * heroi_e * exp(-distance(wp, heroi) / 3.5) + 0.10 * lp + 0.10 * sv.x); em += breu_brilho(nv, V, wp, q2.r) * wr; em *= 1.0 - 0.75 * breu;
	float rug = mix(mix(mix(0.82, 0.62, mo), 0.94, ws), 0.36, max(wr, wa)); { vec3 nx = dFdx(n), ny = dFdy(n); rug = sqrt(clamp(rug * rug + clamp((dot(nx, nx) + dot(ny, ny)) * 0.8, 0.0, 0.25), 0.0, 1.0)); }
	EMISSION = em; ALBEDO = c; NORMAL = nv; ROUGHNESS = rug; SPECULAR = mix(mix(0.24, 0.32, mo), 0.34, wa) * (1.0 - wr) * (1.0 - ws * 0.6); AO = s.b * mix(0.45, 1.0, cav) * (1.0 - fundo * 0.5); AO_LIGHT_AFFECT = 0.35;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
