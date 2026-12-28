shader_type spatial;
// corpo do Pisco: tinta no vértice, um véu de película, beiradas que deixam passar luz e o desgaste da velhice
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform float luz = 1.0; uniform float velho = 0.0; uniform vec3 cor_luz = vec3(0.62, 1.0, 0.14); uniform vec3 foco = vec3(0.0, -0.06, 0.30); uniform float elitro = 0.0;
varying vec3 v_p; varying vec3 v_n;
void vertex() { v_p = VERTEX; v_n = NORMAL; }
void fragment() {
	vec3 n = nrm(v_n); vec3 w = pesos(n); float cav, rg; vec3 nr = relevo(v_p * 3.6, n, w, mix(0.45, 0.80, velho), cav, rg); float ao = COLOR.a * mix(cav, 1.0, 0.35); vec3 tinta = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2)); float rug = UV.y + 0.16 * (rg - 0.5); float gasto = 0.0;
	if (velho > 0.01) { vec4 r = tri(racha_tex, v_p * 1.35, w); float risca = 1.0 - smoothstep(0.02, 0.10, r.b); float man = smoothstep(0.50, 0.72, r.g + 0.25 * rg); gasto = clamp(man * 0.75 + smoothstep(0.80, 0.99, UV2.y) * elitro * 0.8, 0.0, 1.0) * velho; vec3 cinza = vec3(dot(tinta, vec3(0.35, 0.5, 0.15))); tinta = mix(tinta, mix(cinza, vec3(0.42, 0.35, 0.27), 0.55), 0.38 * velho + 0.42 * gasto); tinta *= 1.0 - 0.55 * risca * velho; ao *= 1.0 - 0.4 * risca * velho; rug = mix(rug, 0.74, 0.35 * velho + 0.45 * gasto);
		if (elitro > 0.5 && UV2.y > 0.90 + 0.10 * r.g && r.r < 0.55) discard; } // beirada lascada
	mat3 m = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX); NORMAL = nrm(m * nr); float c = clamp(dot(nrm(mix(NORMAL, nrm(m * n), 0.7)), VIEW), 0.0, 1.0); vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); float fr = potz(1.0 - c, 4.0);
	vec3 f = cor_pelicula(c, 0.80 + 0.12 * rg); float fi = UV.x * (1.0 - 0.7 * velho); ALBEDO = mix(tinta, tinta * 0.6 + f * 0.35, fi); METALLIC = 0.10 + 0.45 * fi; ROUGHNESS = rug; SPECULAR = 0.55; AO = ao; AO_LIGHT_AFFECT = 0.6; CLEARCOAT = 0.55 * (1.0 - 0.8 * velho); CLEARCOAT_ROUGHNESS = 0.16; RIM = 0.25; RIM_TINT = 0.6;
	float tr = UV2.x; BACKLIGHT = tinta * tr * 0.9; float perto = exp(-dot(v_p - foco, v_p - foco) * 7.0); // a própria lanterna atravessa as beiradas claras
	EMISSION = mata_em_volta(rw, rug * 0.9) * (tinta * 0.75 + 0.035 + fr * 0.32) * ao + tinta * cor_luz * luz * tr * (0.06 + 0.60 * perto) + tinta * vec3(0.05, 0.08, 0.07) * tr * (0.4 + potz(1.0 - c, 2.0));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
