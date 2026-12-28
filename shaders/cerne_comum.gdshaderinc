// Partes comuns do Cerne: tudo de mata_comum, a seiva que sobe, a resina do Breu que recua e o véu escuro do alto.
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "res://shaders/mata_comum.gdshaderinc"
uniform float medo = 0.0;          // ameaça: a luz da colônia treme e o micélio se recolhe
uniform float seiva = 0.0;         // 0 nada .. 1 a árvore inteira acesa
uniform float breu = 0.0;          // apagão
uniform float heroi_e = 1.0;       // luz do herói
const vec3 OURO = vec3(1.0, 0.60, 0.20); const vec3 BRASA = vec3(1.0, 0.40, 0.08); const vec3 FOGO_FATUO = vec3(0.10, 0.85, 0.50); const vec3 CIANO = vec3(0.05, 0.62, 1.0);
// quanto a luz de uma lanterna acesa está perto (só ouro nas fibras em volta dela)
float lume_perto(vec3 p) { float r = 0.0; for (int i = 0; i < 3; i++) { float d = distance(p, flores[i].xyz); r = max(r, exp(-d / 17.0) * smoothstep(0.0, 10.0, flores[i].w - d) * forca[i]); } return r; }
// frente da seiva: nasce no centro da arena, corre pelo chão e depois sobe. x = já passou, y = crista
vec2 seiva_em(vec3 p) {
	if (seiva <= 0.001) return vec2(0.0);
	float c = 0.20 * clamp(length(p.xz) / 150.0, 0.0, 1.1) + 0.72 * clamp((p.y + 4.0) / 185.0, 0.0, 1.2); float f = seiva * 1.02 - c; return vec2(smoothstep(0.0, 0.07, f) * smoothstep(0.0, 0.12, seiva), exp(-quad((f - 0.012) / 0.020)) * smoothstep(0.02, 0.10, seiva) * (1.0 - smoothstep(0.90, 1.0, seiva)));
}
float pulsa(float f) { return (0.84 + 0.16 * sin(relogio * (0.5 + f * 0.6) + f * 40.0)) * mix(1.0, 0.30, medo); }
float falha(float f) { return mix(1.0, 0.25 + 0.75 * step(0.45, fract(sin(floor(relogio * 8.0 + f * 9.0)) * 91.7)), medo); }
// a resina preta: brilho molhado com um fio de ciano, que acende de leve quando a luz do herói bate (é sangue de escorpião)
vec3 breu_brilho(vec3 N, vec3 V, vec3 p, float ac) { vec3 rf = reflect(-V, N); float ci = smoothstep(0.66, 0.90, texture(ruido_t, rf.xy * 0.55 + p.xz * 0.013).r) * (0.25 + 0.75 * potz(1.0 - clamp(dot(N, V), 0.0, 1.0), 2.0)); float nv = clamp(dot(N, V), 0.0, 1.0); float hd = distance(p, heroi); return ci * (vec3(0.30, 0.44, 0.54) * 0.055 + vec3(1.0, 0.62, 0.30) * heroi_e * 0.20 * exp(-hd / 5.0)) + CIANO * (potz(1.0 - nv, 4.0) * 0.022 + heroi_e * 0.050 * exp(-hd / 5.5) * (0.12 + 0.88 * potz(1.0 - nv, 2.0)) * smoothstep(0.30, 0.75, ac)); }
