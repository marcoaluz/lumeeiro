// Contas divididas pelos efeitos das quatro terras
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
float sorte(float n) { return fract(sin(mod(n, 971.0) * 12.9898) * 43758.5453); }
float serra(float x, float s) { float i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(sorte(i + s * 57.0), sorte(i + 1.0 + s * 57.0), f) * 2.0 - 1.0; }
