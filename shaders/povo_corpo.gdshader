shader_type spatial;
// besouros da colônia: uma malha só, com a pose feita aqui (pivôs em CUSTOM0/1) e quatro matérias escolhidas por UV2.y: casca, olho, lanterna, pano
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D trama : filter_linear_mipmap_anisotropic, repeat_disable;
instance uniform vec4 pose = vec4(0.0); // fase do passo, tamanho do passo, voo, caído
instance uniform vec4 cabeca = vec4(0.0); // x, y, z da cabeça; élitros abertos
instance uniform vec4 cara = vec4(1.0, 0.0, 0.0, 0.0); // luz da lanterna, muda a película, pálpebra, sorriso
instance uniform vec4 jeito = vec4(0.0, 0.0, 0.0, 0.0); // antena (0 caída 1 erguida), empina o abdome, clarão, acaso
uniform float alma = 0.0; // 1: só luz dourada (a família, no fim do jogo)
uniform float presenca = 1.0; // a alma se junta e se desfaz em grãos de luz
varying vec3 v_p; varying vec3 v_n;
mat3 gx(float a) { float s = sin(a), c = cos(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }
mat3 gy(float a) { float s = sin(a), c = cos(a); return mat3(vec3(c, 0, -s), vec3(0, 1, 0), vec3(s, 0, c)); }
mat3 gz(float a) { float s = sin(a), c = cos(a); return mat3(vec3(c, s, 0), vec3(-s, c, 0), vec3(0, 0, 1)); }
void vertex() {
	v_p = VERTEX; v_n = NORMAL; int id = int(CUSTOM0.w + 0.5); vec3 a = CUSTOM0.xyz, b = CUSTOM1.xyz, p = VERTEX, n = NORMAL; float w2 = CUSTOM1.w; float s = a.x >= 0.0 ? 1.0 : -1.0; float voo = pose.z, cai = pose.w; mat3 mc = gy(cabeca.y) * gx(cabeca.x) * gz(cabeca.z);
	if (id == 1) { p = mc * (p - a) + a; n = mc * n; }
	else if (id == 2) { float t = TIME * 2.3 + jeito.w * 20.0 + s; mat3 m = gx(mix(-1.15, 0.0, jeito.x) + 0.10 * sin(t)) * gz(-s * (mix(0.5, 0.0, jeito.x) + 0.07 * sin(t * 0.7))); p = m * (p - a) + a; n = m * n; p = mc * (p - b) + b; n = mc * n; }
	else if (id >= 3 && id <= 5) {
		float f = pose.x + (id == 4 ? PI : 0.0) + (s > 0.0 ? PI : 0.0); float an = pose.y * (1.0 - voo); float ergue = max(cos(f), 0.0) * an; float tr = sin(TIME * 5.0 + f * 2.0 + jeito.w * 9.0);
		mat3 m2 = gz(s * (-0.45 * ergue - 1.15 * cai - 0.45 * voo)) * gx(0.25 * voo); p = mix(p, m2 * (p - b) + b, w2); n = mix(n, m2 * n, w2);
		mat3 m1 = gx(sin(f) * 0.42 * an + voo * (id == 3 ? 0.55 : (id == 4 ? -0.35 : -0.75)) + 0.10 * tr * voo) * gz(s * (0.30 * ergue - 0.35 * cai + 0.10 * voo)); p = m1 * (p - a) + a; n = m1 * n; }
	else if (id == 6) { float q = cabeca.w; mat3 m = gy(s * 1.0 * q) * gx(-0.32 * q) * gz(s * 0.50 * q); p = m * (p - a) + a; n = m * n; }
	else if (id == 8) { mat3 m = gx(-jeito.y); p = m * (p - a) + a; n = m * n; }
	VERTEX = p; NORMAL = nrm(n);
}
void fragment() {
	int mat = int(UV2.y + 0.5); vec3 n = nrm(v_n), w = pesos(n); mat3 m = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX); float luz = cara.x; vec3 em = vec3(0.0); vec3 rw; float c = clamp(dot(nrm(NORMAL), VIEW), 0.0, 1.0); AO_LIGHT_AFFECT = 0.6; RIM = 0.0;
	if (mat == 1) { // olho: facetas, pupila que segue quem vê, brilho de vida e a pálpebra que desce por dentro da conta
		vec3 h = hexa(UV * 17.0); float aa = clamp(1.6 - fwidth(UV.x * 17.0) * 2.6, 0.0, 1.0); float bo = mix(1.0, 0.45 + 0.55 * smoothstep(0.0, 0.09, h.z), aa); vec3 nn = nrm(NORMAL); float g = dot(nn, nrm(VIEW + vec3(0.0, 0.05, 0.0))); float pup = smoothstep(0.83, 0.875, g); vec3 iris = mix(vec3(1.0, 0.33, 0.018), vec3(0.20, 0.035, 0.004), smoothstep(0.80, 0.25, g)) * bo; vec3 col = mix(iris, vec3(0.010, 0.004, 0.002), pup * 0.95);
		vec3 rv = reflect(-VIEW, nn); float b1 = smoothstep(0.935, 0.96, dot(rv, nrm(vec3(-0.50, 0.72, 0.52)))), b2 = smoothstep(0.980, 0.990, dot(rv, nrm(vec3(0.58, -0.10, 0.80)))); float lim = mix(1.75, -1.35, cara.z), baixo = mix(-1.9, -0.45, cara.w); float cp = max(smoothstep(lim, lim + 0.06, UV.y + 0.12 * abs(UV.x)), smoothstep(baixo, baixo - 0.06, UV.y - 0.15 * UV.x * UV.x)); vec3 fp = cor_pelicula(c, 0.62 + cara.y) * 0.6;
		ALBEDO = mix(col * 0.7, fp, cp); METALLIC = 0.8 * cp; ROUGHNESS = mix(0.12, 0.34, cp); CLEARCOAT = 0.8; CLEARCOAT_ROUGHNESS = 0.05; AO = COLOR.g; rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, nn); em = mix(col * (0.12 + 0.55 * potz(c, 1.5)) + vec3(1.0, 0.95, 0.85) * (b1 * 0.9 + b2 * 0.4) + mata_em_volta(rw, 0.12) * (0.04 + 0.5 * potz(1.0 - c, 4.0)), mata_em_volta(rw, 0.3) * fp, cp); }
	else if (mat == 2) { // lanterna âmbar, da mesma família da do herói
		float seg = UV.x * 7.0, sg = fract(seg); float junta = 1.0 - smoothstep(0.02, 0.13, min(sg, 1.0 - sg)); float vidro = smoothstep(1.6, 2.4, seg); vec2 q = vec2(UV.x * 2.2, UV.y * 3.0); float n1 = texture(ruido, q + vec2(TIME * 0.018, jeito.w)).r, n2 = texture(ruido, q * 2.3).g; float corpo = potz(c, 1.15); float nuc = smoothstep(0.34, 1.0, corpo * (0.75 + 0.5 * n1) + 0.18 * n2); vec3 amb = mix(vec3(0.70, 0.065, 0.0), vec3(1.0, 0.30, 0.012), smoothstep(0.05, 0.6, corpo)); amb = mix(amb, vec3(1.0, 0.56, 0.085), nuc * 0.8);
		float ac = luz * (0.88 + 0.12 * sin(TIME * 2.4 + jeito.w * 30.0 - UV.x * 7.0)) + jeito.z; em = amb * ac * vidro * (0.95 + 2.5 * nuc) * mix(1.0, 0.42, junta) * mix(0.35, 1.0, smoothstep(0.0, 0.45, sg)) + vec3(1.0, 0.26, 0.01) * junta * (1.0 - vidro) * ac * 0.7; vec3 f = cor_pelicula(c, 0.5 + cara.y); rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); ALBEDO = mix(f * 0.5, mix(vec3(0.13, 0.04, 0.004), vec3(0.27, 0.105, 0.012), n2), vidro); METALLIC = 0.85 * (1.0 - vidro); ROUGHNESS = 0.24; CLEARCOAT = 0.7; CLEARCOAT_ROUGHNESS = 0.09; AO = COLOR.g; em += mata_em_volta(rw, 0.25) * mix(f * 0.7, vec3(0.03 + 0.35 * potz(1.0 - c, 4.0)), vidro) * COLOR.g; }
	else if (mat == 3) { vec4 t = texture(trama, UV); vec3 col = mix(vec3(0.60, 0.52, 0.35), vec3(0.106, 0.008, 0.002) * 1.6, smoothstep(0.30, 0.36, UV.y + (t.g - 0.5) * 0.06)) * (0.40 + 0.75 * t.r); ALBEDO = col; METALLIC = 0.0; ROUGHNESS = 0.88; AO = COLOR.g; BACKLIGHT = col * 0.6; em = col * vec3(0.06, 0.10, 0.11) + col * vec3(1.0, 0.55, 0.22) * luz * 0.05; }
	else {
		float cav, rg; vec3 nr = relevo(v_p * 2.5, n, w, mix(0.55, 0.30, COLOR.b), cav, rg); vec3 gi = nrm(NORMAL) - nrm(m * n); NORMAL = nrm(m * nr + gi); c = clamp(dot(nrm(mix(NORMAL, nrm(m * n + gi), 0.8)), VIEW), 0.0, 1.0); float ao = COLOR.g * mix(cav, 1.0, 0.3), co = COLOR.b; vec3 f = cor_pelicula(c, COLOR.r + cara.y + 0.08 + (rg - 0.5) * 0.03); f = mix(f, vec3(0.95, 0.60, 0.30), smoothstep(0.58, 0.85, COLOR.a) * 0.35 * (1.0 - co)); float rug = mix(0.18 + 0.16 * rg + 0.10 * (1.0 - cav), 0.52, co); rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); float fr = potz(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
		ALBEDO = mix(f * 0.80, vec3(0.020, 0.014, 0.011), co); METALLIC = mix(0.96, 0.0, co); ROUGHNESS = rug; AO = ao; CLEARCOAT = 0.55 * (1.0 - co); CLEARCOAT_ROUGHNESS = 0.12; em = (mata_em_volta(rw, rug * 0.85) * mix(f, vec3(0.03), co) + mata_em_volta(rw, 0.10) * (0.035 + 0.55 * fr) * (1.0 - 0.7 * co)) * ao; em += vec3(1.0, 0.40, 0.06) * luz * f * 0.35 * smoothstep(0.10, -0.12, v_p.y - 0.27) * smoothstep(-0.1, 0.2, v_p.z); }
	EMISSION = em * (1.0 - 0.55 * pose.w);
	if (alma > 0.0) { float gr = texture(ruido, v_p.xy * 2.1 + v_p.z * 1.3).r; float q = presenca * 1.25 - gr; if (q < 0.0) discard; float bo = potz(1.0 - clamp(dot(nrm(NORMAL), VIEW), 0.0, 1.0), 1.7); ALBEDO *= 0.25; METALLIC *= 0.3; EMISSION = em * vec3(0.50, 0.34, 0.16) + vec3(1.0, 0.56, 0.17) * (0.07 + 1.25 * bo) + vec3(1.0, 0.72, 0.34) * 3.0 * smoothstep(0.10, 0.0, q) * float(presenca < 0.995); }
	ALBEDO = clamp(ALBEDO * (1.0 - 0.45 * pose.w), vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
