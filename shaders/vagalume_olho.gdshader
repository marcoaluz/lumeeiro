shader_type spatial;
// olho grande e molhado: facetas finas do herói, pupila larga que segue quem olha e dois brilhos de vida
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform float luz = 1.0; uniform float pupila = 0.5; uniform float velho = 0.0; uniform float facetas = 24.0; uniform vec3 cor : source_color = vec3(0.90, 0.62, 0.10); uniform vec3 cor_borda : source_color = vec3(0.26, 0.11, 0.03);
uniform vec3 olha = vec3(0.0, 0.0, 0.0); // para onde olha, no mundo; nulo = para quem vê
void fragment() {
	vec3 h = hexa(UV * facetas); float aa = clamp(1.6 - fwidth(UV.x * facetas) * 2.6, 0.0, 1.0); float borda = smoothstep(0.0, 0.10, h.z); vec3 n = nrm(NORMAL); vec3 t = nrm(cross(vec3(0.0, 1.0, 0.0), n)), b = cross(n, t); vec3 nf = nrm(n + (t * h.x + b * h.y) * 0.30 * aa); float c = clamp(dot(n, VIEW), 0.0, 1.0); float r = length(UV);
	vec3 mira = nrm(mix(VIEW, nrm(mat3(VIEW_MATRIX) * nrm(olha)), 0.55 * step(0.01, length(olha)))); vec3 eixo = nrm(mix(nrm(mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * vec3(0.0, 0.0, -1.0)), mira, 0.62)); float g = dot(n, eixo); float abre = mix(0.90, 0.70, pupila); float pup = smoothstep(abre, abre + 0.035, g);
	vec3 iris = mix(cor, cor_borda, smoothstep(abre - 0.02, abre - 0.42, g)); iris *= 0.75 + 0.5 * potz(0.5 + 0.5 * sin(atan(dot(n - eixo * g, b), dot(n - eixo * g, t)) * 22.0 + r * 3.0), 2.0) * smoothstep(0.2, 0.9, g); iris = mix(iris, vec3(0.42, 0.44, 0.40), velho * 0.30); iris *= mix(1.0, 0.55 + 0.45 * borda, aa * 0.7); vec3 col = mix(iris, vec3(0.010, 0.006, 0.004), pup * 0.96);
	NORMAL = nf; ALBEDO = col * 0.8; ROUGHNESS = 0.10; SPECULAR = 0.45; CLEARCOAT = 0.9; CLEARCOAT_ROUGHNESS = 0.03; vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, nrm(mix(n, nf, 0.2))); float fr = 0.035 + 0.55 * potz(1.0 - c, 4.0);
	vec3 rv = reflect(-VIEW, n); float b1 = smoothstep(0.940, 0.962, dot(rv, nrm(vec3(-0.50, 0.72, 0.52)))), b2 = smoothstep(0.982, 0.990, dot(rv, nrm(vec3(0.58, -0.10, 0.80))));
	EMISSION = col * (0.12 + 0.75 * luz * potz(c, 1.6)) + mata_em_volta(rw, 0.10) * fr * 1.2 + vec3(0.92, 1.0, 0.90) * (b1 * 0.95 + b2 * 0.45) + vec3(0.30, 0.55, 0.06) * luz * potz(1.0 - c, 3.0) * 0.18; AO = 1.0;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
