// Partes comuns do Campo de Sol: tudo de mata_comum e mais a brisa, o balanço dos talos, a cor que acorda e a luz que atravessa folha e pétala.
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "res://shaders/mata_comum.gdshaderinc"
const vec3 OURO = vec3(1.0, 0.60, 0.16);
// crista de vento que corre pelo campo, 0..1
float rajada(vec2 p) { vec2 v = vec2(relogio * 0.050, relogio * 0.022); return smoothstep(0.35, 0.85, textureLod(ruido_t, p / 210.0 - v, 2.0).r * 0.65 + textureLod(ruido_t, p / 71.0 - v * 2.1, 1.0).g * 0.35); }
// balanço do talo e de tudo o que mora nele (cabeça, folha, pelo): mesma conta, mesma fase, mesmo peso
vec3 balanco(float fase, float peso) { float f = fase * 6.283; float a = sin(relogio * 0.62 + f) + 0.42 * sin(relogio * 1.37 + f * 2.7); float b = sin(relogio * 0.81 + f * 1.9) * 0.6; return vec3(a * 0.62 + 0.25, -abs(a) * 0.05, b * 0.62) * peso; }
// apagada a terra é bonita e um pouco poeirenta; acordada, a cor enche
vec3 vico(vec3 c, float viva) { float l = dot(c, vec3(0.3, 0.55, 0.15)); return max(mix(mix(vec3(l) * vec3(1.05, 1.0, 0.92), c, 0.88) * 0.90, mix(vec3(l), c, 1.18) * vec3(1.10, 1.05, 0.96), viva), vec3(0.0)); }
float rend(vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))); }
