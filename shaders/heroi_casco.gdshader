shader_type spatial;
render_mode cull_disabled;
// a casca velha estourando na troca: a própria malha do herói quebrada em cacos (células), sem malha nova
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform float voo = 0.0; uniform float celula = 0.085; uniform vec3 origem = vec3(0.0); // voo: segundos desde o estouro; origem: centro do corpo no referencial da peça
varying vec3 v_p; varying vec3 v_n; varying flat float v_id; varying float v_is; varying float v_s;
vec3 hv(vec3 p) { p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6))); return fract(sin(p) * 43758.5453); }
void vertex() {
	v_p = VERTEX; v_n = NORMAL; vec3 q = VERTEX / celula, i = floor(q); float m = 9.0; vec3 cen = q; vec3 r = vec3(0.5);
	for (int x = -1; x <= 1; x++) { for (int y = -1; y <= 1; y++) { for (int z = -1; z <= 1; z++) { vec3 g = i + vec3(float(x), float(y), float(z)); vec3 h = hv(g); vec3 c = g + 0.15 + 0.7 * h; float d = dot(q - c, q - c); if (d < m) { m = d; cen = c; r = h; } } } }
	v_id = fract(r.x * 7.31 + r.y * 3.17 + r.z * 5.77); v_is = v_id; v_s = r.x; vec3 c = cen * celula; vec3 dir = nrm(c - origem + (r - 0.5) * 0.10); float vel = 1.3 + 2.4 * r.y; float an = voo * (3.0 + 9.0 * r.z) * (r.x > 0.5 ? 1.0 : -1.0); vec3 ex = nrm(r - 0.5 + 0.001);
	vec3 l = VERTEX - c; float s = sin(an), k = cos(an); l = l * k + cross(ex, l) * s + ex * dot(ex, l) * (1.0 - k); vec3 n = NORMAL * k + cross(ex, NORMAL) * s + ex * dot(ex, NORMAL) * (1.0 - k);
	vec3 baixo = nrm((inverse(MODEL_MATRIX) * vec4(0.0, -1.0, 0.0, 0.0)).xyz); VERTEX = c + l * (1.0 - 0.25 * smoothstep(0.6, 1.6, voo)) + dir * (vel * voo / (1.0 + 0.9 * voo) + 0.012) + baixo * voo * voo * 1.4; NORMAL = n;
}
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (abs(v_is - v_id) > 0.0008 || fwidth(v_is) > 0.00002) discard; // triângulo entre dois cacos: é a fenda
	vec3 n = nrm(v_n); vec3 w = pesos(n); vec4 a = tri(racha_tex, v_p * 1.05, w); float gasta = smoothstep(0.55 + 0.5 * v_s, 1.05 + 0.6 * v_s, voo) * 1.1; if (a.g * 0.9 + a.r * 0.15 < gasta) discard; float beira = 1.0 - smoothstep(0.0, 0.14, a.g * 0.9 + a.r * 0.15 - gasta); beira *= step(0.001, gasta);
	float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); if (!FRONT_FACING) { NORMAL = -NORMAL; c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); } vec3 f = cor_pelicula(c, COLOR.r + 0.09); f = mix(f * 0.75, vec3(0.16, 0.075, 0.026), FRONT_FACING ? 0.25 : 0.95); float quente = exp(-voo * 2.6);
	ALBEDO = f; METALLIC = FRONT_FACING ? 0.85 : 0.0; ROUGHNESS = FRONT_FACING ? 0.34 : 0.62; vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL);
	EMISSION = mata_em_volta(rw, 0.3) * f * 0.8 + (FRONT_FACING ? vec3(1.0, 0.45, 0.10) * (1.0 - a.r) * 2.2 : vec3(1.0, 0.36, 0.06) * (0.10 + 0.9 * potz(1.0 - a.r, 1.5))) * quente + vec3(1.0, 0.46, 0.10) * beira * 2.4;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
