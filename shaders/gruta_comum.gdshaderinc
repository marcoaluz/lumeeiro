// Partes comuns da Gruta das Teias: tudo de mata_comum, o teto, as três cores de cristal e a pedra molhada em três planos.
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D teto_t : repeat_disable, filter_linear;
uniform float medo = 0.0;          // ameaça: os cristais minguam e tremem
const vec3 OURO = vec3(1.0, 0.66, 0.26);
float altura_teto(vec2 p) { return textureLod(teto_t, (p * 2.0 + 544.5) / 1088.0, 0.0).r; }
vec3 cor_cristal(float k) { float f = floor(clamp(k, 0.0, 0.99) * 3.0); return f < 0.5 ? vec3(0.46, 0.13, 1.0) : (f < 1.5 ? vec3(0.05, 0.72, 0.95) : vec3(1.0, 0.44, 0.06)); }
float pulsa(float f) { return (0.86 + 0.14 * sin(relogio * (0.5 + f * 0.6) + f * 40.0)) * mix(1.0, 0.22 + 0.25 * step(0.5, fract(sin(floor(relogio * 7.0 + f * 9.0)) * 91.7)), medo); }
