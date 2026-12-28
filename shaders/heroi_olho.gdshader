shader_type spatial;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform float branco = 0.0; uniform float luz = 1.0; uniform vec3 cor : source_color = vec3(1.0, 0.42, 0.03); uniform vec3 cor_borda : source_color = vec3(0.42, 0.10, 0.015); uniform float facetas = 21.0; uniform vec3 olha = vec3(0.0, 0.0, -1.0);
varying vec3 v_n;
void vertex() { v_n = NORMAL; }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 h = hexa(UV * facetas); float aa = clamp(1.6 - fwidth(UV.x * facetas) * 2.6, 0.0, 1.0); float borda = smoothstep(0.0, 0.085, h.z); vec3 n = nrm(NORMAL); vec3 t = nrm(cross(vec3(0.0, 1.0, 0.0), n)), b = cross(n, t); vec3 nf = nrm(n + (t * h.x + b * h.y) * 0.75 * aa); float c = clamp(dot(n, VIEW), 0.0, 1.0);
	vec2 cel = (UV * facetas - h.xy) / facetas; float r = length(cel); float pup = smoothstep(0.86, 0.925, dot(n, nrm(VIEW + vec3(0.0, 0.04, 0.0)))); // a pseudopupila segue quem olha
	float an = 0.5 + 0.5 * sin(cel.y * 9.0 + 1.0); vec3 iris = mix(cor, cor_borda, smoothstep(0.35, 1.9, r) * 0.9); iris *= 0.8 + 0.4 * an; iris = mix(iris, vec3(0.02, 0.006, 0.002), pup * 0.93); iris *= mix(1.0, 0.30 + 0.70 * borda, aa);
	NORMAL = nf; ALBEDO = iris * 0.7; ROUGHNESS = 0.12; SPECULAR = mix(0.6, 0.12, pup); CLEARCOAT = 1.0 - 0.75 * pup; CLEARCOAT_ROUGHNESS = 0.03;
	vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, nrm(mix(n, nf, 0.35))); float fr = 0.04 + 0.7 * potz(1.0 - c, 4.0); float fundo = potz(clamp(dot(nf, VIEW), 0.0, 1.0), 2.5);
	EMISSION = iris * (0.08 + 0.80 * luz * fundo) + mata_em_volta(rw, 0.12) * fr * 1.3 * (1.0 - 0.6 * pup); AO = 1.0;
	EMISSION = mix(EMISSION, vec3(3.3, 2.9, 2.25), smoothstep(0.70, 1.0, branco));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
