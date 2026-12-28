#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Comum aos chefes da expansão (Tecelã e Mariposa Imperatriz)
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float h3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
bool poeira(float some, vec2 px, float sorte) { return some > 0.0 && mix(sorte, fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))), 0.35) < some * 1.02; } // desfaz aos poucos
mat3 giro(vec3 e, float a) { float s = sin(a), c = cos(a), k = 1.0 - c; return mat3(vec3(e.x * e.x * k + c, e.y * e.x * k + e.z * s, e.z * e.x * k - e.y * s), vec3(e.x * e.y * k - e.z * s, e.y * e.y * k + c, e.z * e.y * k + e.x * s), vec3(e.x * e.z * k + e.y * s, e.y * e.z * k - e.x * s, e.z * e.z * k + c)); }
