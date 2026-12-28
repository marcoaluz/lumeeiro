shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "chefe_couraca.gdshaderinc"
// Casca de folha seca e pétala, olhos com pseudopupila que segue a câmera, camuflagem que some na mata.
uniform sampler2D casca : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform float tempo = 0.0; uniform float some = 0.0; uniform float fraco = 0.0; uniform float fio = 0.0; uniform float brilho = 1.0; uniform float olho = 1.0; varying vec4 k; varying vec3 wp;
varying vec3 rp; varying vec3 rn; varying mat3 giro; // posição e normal de repouso, e o giro que os ossos deram: o relevo é calculado parado e levado junto
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	k = CUSTOM0; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; rp = CUSTOM1.xyz; rn = nrm(CUSTOM2.xyz); vec3 a = abs(rn.y) > 0.9 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0); vec3 rt = nrm(cross(a, rn)); vec3 n = nrm(NORMAL); vec3 t = nrm(TANGENT - n * dot(TANGENT, n));
	giro = mat3(t, cross(n, t), n) * transpose(mat3(rt, cross(rn, rt), rn));
}
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float lado = FRONT_FACING ? 1.0 : -1.0; vec3 n0 = nrm(rn); float cav = 1.0, rg = 0.5; mat3 mv = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX); vec3 nl = NORMAL; vec3 c = COLOR.rgb; vec3 e = vec3(0.0); float ao = COLOR.a; ROUGHNESS = 0.62; SPECULAR = 0.35;
	if (k.w < 0.5) { float m = rd(UV * vec2(18.0, 26.0)); float gr = rd(UV * 90.0); vec3 nr = couraca(rp, n0, 1.15, 0.62, cav, rg); NORMAL = nrm(mv * (giro * nr)) * lado; float nv = clamp(dot(NORMAL, nrm(VIEW)), 0.0, 1.0);
		c *= (0.66 + 0.5 * m + 0.14 * gr) * mix(0.42, 1.06, cav); vec3 f = cor_pelicula(clamp(dot(nrm(mix(NORMAL, nl, 0.7)), nrm(VIEW)), 0.0, 1.0), 0.60 + 0.16 * m + 0.05 * rg); float lisa = smoothstep(0.25, 0.75, m) * cav; c = mix(c, c * 0.45 + f * 0.30, 0.42 * lisa); ROUGHNESS = 0.30 + 0.22 * rg + 0.12 * (1.0 - lisa); SPECULAR = 0.5; CLEARCOAT = 0.45 * lisa; CLEARCOAT_ROUGHNESS = 0.16; ao *= mix(0.35, 1.0, cav); BACKLIGHT = c * 0.12;
		vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); e = espelho(rw, mat3(INV_VIEW_MATRIX) * nl, c * 0.45 + f * 0.10 * lisa, ROUGHNESS, nv) * ao * (0.35 + 0.65 * lisa);
		float b = k.x; float ve = 0.5 + 0.5 * rd(vec2(UV.x * 16.0, UV.y * 9.0 - tempo * 0.8)); e += vec3(1.0, 0.42, 0.07) * b * b * fraco * ve * (0.75 + 0.25 * sin(tempo * 8.0)) * 2.6; e += vec3(1.0, 0.30, 0.10) * k.y * k.y * fio * 2.4; }
	else if (k.w < 1.5) { vec3 n = nrm(NORMAL); float nv = clamp(dot(n, nrm(VIEW)), 0.0, 1.0); float fw = fwidth(UV.y); vec3 hx = hexa(UV * vec2(2.0, 2.0)); float perto = 1.0 - smoothstep(0.12, 0.38, fw); float om = smoothstep(0.02, 0.16, hx.z) * perto; vec3 tx = nrm(dFdx(VERTEX) * dFdy(UV.y) - dFdy(VERTEX) * dFdx(UV.y) + 1e-6); vec3 ty = nrm(cross(n, tx)); NORMAL = nrm(n + (tx * hx.x + ty * hx.y) * 0.75 * perto); vec3 fo = cor_pelicula(nv, 0.62 + 0.10 * sin(UV.y * 0.35)); vec3 rwo = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); float pp = smoothstep(0.955, 0.985, nv) + 0.45 * smoothstep(0.03, 0.0, abs(nv - 0.86)) * 0.5; float fx = smoothstep(0.35, 0.65, sin(UV.y * 0.9 + 0.7 * sin(UV.x * 0.37)) * 0.5 + 0.5); c = mix(c * 0.40, c * 1.15, fx); c = mix(c, c * 0.5 + fo * 0.35, 0.45); c *= mix(1.0, 0.55 + 0.6 * om, perto); c = mix(c, vec3(0.012, 0.006, 0.008), clamp(pp, 0.0, 1.0)); ALBEDO = c; ROUGHNESS = 0.12 + 0.12 * om; SPECULAR = 0.6; CLEARCOAT = 0.8; CLEARCOAT_ROUGHNESS = 0.05; e = c * (0.22 + 0.5 * potz(nv, 3.0)) * vec3(1.0, 0.8, 0.45) * olho * (1.0 - clamp(pp, 0.0, 1.0)); e += mata_em_volta(rwo, 0.10) * (0.10 + 0.6 * potz(1.0 - nv, 4.0)) * olho; }
	else if (k.w < 2.5) { ROUGHNESS = 0.1; SPECULAR = 0.8; e = vec3(0.5, 0.2, 0.05) * 0.25; }
	else { float me = smoothstep(0.045, 0.0, abs(UV.x)); vec2 v = vec2(UV.x, UV.y * 5.0 - abs(UV.x) * 2.2); float ve = smoothstep(0.10, 0.0, abs(fract(v.y) - 0.5) - 0.01) * 0.6; float mic = smoothstep(0.55, 0.75, rd(vec2(UV.x * 30.0, UV.y * 60.0))); c = mix(c, c * vec3(0.55, 0.36, 0.33), max(me, ve * 0.8)); c *= 0.82 + 0.3 * mic; float bor = smoothstep(0.55, 0.75, rd(UV * vec2(5.0, 9.0) + 3.0)); c = mix(c, vec3(0.10, 0.05, 0.03), bor * 0.35 * smoothstep(0.4, 1.0, abs(UV.x))); vec3 nr = couraca(rp, n0, 1.7, 0.30, cav, rg); NORMAL = nrm(mv * (giro * nr)) * lado; float nv = clamp(abs(dot(NORMAL, nrm(VIEW))), 0.0, 1.0); vec3 f = cor_pelicula(nv, 0.70); c = mix(c, c * 0.6 + f * 0.22, 0.30 * potz(1.0 - nv, 1.5)); c *= mix(0.75, 1.0, cav); BACKLIGHT = c * vec3(0.85, 0.55, 0.42); ROUGHNESS = 0.52 + 0.2 * rg; e = c * vec3(0.55, 0.45, 0.6) * potz(1.0 - nv, 3.0) * 0.25; }
	if (some > 0.001) { vec3 f = texture(casca, wp.xz * 0.12 + wp.y * vec2(0.07, 0.11)).rgb; float r = rd(wp.xz * 0.9 + wp.y * 0.8) * 0.7 + rd(wp.zy * 3.0) * 0.3; float on = smoothstep(r - 0.12, r + 0.02, some * 1.15); float fr = smoothstep(0.10, 0.0, abs(some * 1.15 - r)); c = mix(c, f * vec3(0.55, 0.5, 0.36), on); e *= 1.0 - on; e += vec3(0.55, 0.42, 0.16) * fr * 0.35 * step(some, 0.985); float inv = smoothstep(0.55, 1.0, some) * 0.90; float a = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))); float bd = potz(1.0 - abs(dot(nrm(NORMAL), nrm(VIEW))), 2.0) * 0.10; if (a < inv - bd) discard; }
	ALBEDO = c; AO = ao; AO_LIGHT_AFFECT = 0.4; EMISSION = e * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
