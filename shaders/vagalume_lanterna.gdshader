shader_type spatial;
// a luz do Pisco: vidro verde-dourado com miolo de ouro, células acesas e veias por onde a luz corre. A profundidade é de verdade (camadas marchadas), então ela muda quando se olha de lado
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float luz = 1.0; uniform float pulso = 0.0; uniform float clarao = 0.0; uniform float velho = 0.0; uniform float comeca = 2.6; // em que anel o vidro começa
varying vec3 v_p; varying vec3 v_n;
void vertex() { v_p = VERTEX; v_n = NORMAL; VERTEX += NORMAL * (0.0035 * sin(pulso) * luz + 0.010 * clarao) * smoothstep(0.35, 0.7, UV.x); }
void fragment() {
	float seg = UV.x * 7.0, s = fract(seg); float topo = cos(UV.y * TAU); vec3 n = nrm(v_n); vec3 w = pesos(n); float cav, rg; vec3 nr = relevo(v_p * 4.0, n, w, 0.35, cav, rg); mat3 m = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX); NORMAL = nrm(m * nr); vec3 nl = nrm(m * n); float c = clamp(dot(nrm(mix(NORMAL, nl, 0.6)), VIEW), 0.0, 1.0);
	float vidro = clamp(smoothstep(comeca, comeca + 0.5, seg) + smoothstep(0.10, -0.35, topo) * smoothstep(1.0, 2.0, seg), 0.0, 1.0); float junta = 1.0 - smoothstep(0.02, 0.12, min(s, 1.0 - s)); junta *= step(UV.x, 0.965);
	vec3 vd = nrm(transpose(m) * VIEW); float an = pulso - UV.x * 6.0; float acesa = luz * (0.84 + 0.16 * sin(an)) + clarao;
	// camadas: da pele para o miolo
	float ve = 0.0, cel = 0.0, neb = 0.0; float raso = 1.0;
	for (int i = 0; i < 4; i++) {
		float fi = float(i); vec3 p = v_p - vd * (0.010 + 0.022 * fi) / max(c, 0.38); vec4 r = tri(racha_tex, p * (2.1 + 0.55 * fi) + vec3(0.0, 0.0, -TIME * 0.010 * (1.0 + fi)), w);
		float corre = 0.45 + 0.55 * potz(0.5 + 0.5 * sin(pulso * 1.1 + r.g * 9.0 - p.z * 26.0 + fi * 1.7), 2.0); ve += potz(1.0 - r.r, 2.4) * corre * raso; cel += potz(r.b, 0.8) * (0.5 + 0.5 * sin(TIME * 1.3 + r.g * 31.0 + fi * 2.0)) * raso * 0.5; neb += texture(ruido, p.xz * 3.4 + p.y * 2.0 + vec2(TIME * 0.02, fi * 0.3)).r * raso; raso *= 0.72; }
	ve *= 0.60; cel *= 0.45; neb *= 0.42; float corpo = potz(c, 1.05); float miolo = smoothstep(0.50, 1.10, corpo * (0.72 + 0.5 * neb) + 0.10 * ve);
	vec3 fundo = mix(vec3(0.012, 0.20, 0.030), vec3(0.20, 0.72, 0.035), smoothstep(0.05, 0.55, corpo)); fundo = mix(fundo, vec3(0.80, 0.72, 0.055), miolo * 0.9); vec3 ouro = vec3(1.0, 0.84, 0.22);
	float dens = mix(0.45, 1.0, smoothstep(0.0, 0.4, s)) * (0.72 + 0.55 * neb) * mix(1.0, 0.30, junta);
	vec3 e = fundo * dens * (0.72 + 0.72 * miolo) + ouro * ve * (0.80 + 1.9 * miolo) * mix(1.0, 0.5, junta) + vec3(0.55, 1.0, 0.16) * cel * dens * 0.75; e = mix(e, vec3(1.0, 0.95, 0.55) * 3.2, clamp(clarao * 0.45 * miolo, 0.0, 0.8)); e = mix(e, e * vec3(1.15, 0.90, 0.55), velho * 0.6);
	e *= acesa * vidro; e += vec3(0.35, 0.85, 0.06) * (1.0 - vidro) * junta * acesa * 0.7 * smoothstep(0.03, 0.2, UV.x); e += vec3(0.04, 0.10, 0.03) * vidro * (1.0 - min(luz, 1.0)) * (0.25 + 0.6 * ve); // apagada ainda guarda um resto de verde
	vec3 placa = mix(vec3(0.115, 0.050, 0.020), vec3(0.26, 0.12, 0.045), s) * (0.8 + 0.4 * rg); vec3 cera = mix(vec3(0.10, 0.14, 0.030), vec3(0.24, 0.27, 0.07), neb); vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); float fr = potz(1.0 - c, 4.0);
	ALBEDO = mix(placa, cera, vidro); METALLIC = 0.15 * (1.0 - vidro); ROUGHNESS = mix(0.38, 0.17, vidro); AO = COLOR.g; AO_LIGHT_AFFECT = 0.7; CLEARCOAT = 0.8; CLEARCOAT_ROUGHNESS = 0.07;
	EMISSION = e + mata_em_volta(rw, mix(0.4, 0.12, vidro)) * (mix(placa, vec3(0.03), vidro) + 0.42 * fr) * COLOR.g;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
