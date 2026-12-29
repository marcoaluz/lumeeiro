shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_schlick_ggx;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform sampler2D nervura : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 raiz = vec3(0.115, 0.095, 0.035); uniform vec3 raiz2 = vec3(0.1, 0.05, 0.2); uniform vec3 tom : source_color = vec3(0.70, 0.86, 0.85); uniform vec3 veia : source_color = vec3(0.16, 0.085, 0.04); uniform vec3 quente : source_color = vec3(1.0, 0.40, 0.06); uniform float freq = 41.0; uniform float copias = 18.0; uniform float espessura = 1.0; uniform bool cena = false; uniform float forma = 0.0; uniform float raio = 0.0; uniform float branco = 0.0; uniform vec3 raiz3 = vec3(0.108, 0.088, 0.085); // forma: asa evoluída (maior, nervura acesa, terceiro par com cauda)
instance uniform vec4 asa = vec4(0.8, 0.15, 0.0, 1.0); // amplitude, ângulo médio, fase, alfa
instance uniform vec4 asa2 = vec4(0.0, 0.3, 1.0, 0.0); // recolhe, torção, luz do dono, elevação da ponta
varying float v_c; varying float v_vel; varying vec3 v_t;
mat3 gz(float a) { float s = sin(a), c = cos(a); return mat3(vec3(c, s, 0), vec3(-s, c, 0), vec3(0, 0, 1)); }
mat3 gy(float a) { float s = sin(a), c = cos(a); return mat3(vec3(c, 0, -s), vec3(0, 1, 0), vec3(s, 0, c)); }
mat3 gx(float a) { float s = sin(a), c = cos(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }
void vertex() {
	float lado = sign(UV2.y), idx = abs(UV2.y) - 1.0; vec3 p = VERTEX, n = NORMAL; p.x *= lado; n.x *= lado; float ph = TIME * freq + asa.z + idx * 0.9 + UV2.x * 2.75; float mov = asa.x * (1.0 - asa2.x);
	float cauda = step(1.5, idx); float cr = mix(1.0, smoothstep(0.06, 0.75, forma) * (1.0 + 0.10 * sin(forma * PI)), cauda); p *= mix(vec3(1.0 + 0.34 * forma, 1.0, 1.0 + 0.20 * forma), vec3(cr), cauda); mov *= mix(1.0, 0.62, cauda);
	float a = asa.y * (1.0 - 0.8 * asa2.x) + mov * sin(ph) - 0.16 * mov * cos(ph) * UV.x; mat3 r = gz(a) * gy(-1.18 * asa2.x - 0.30 * cauda * (1.0 - asa2.x)) * gx(asa2.y * cos(ph) * step(0.05, mov)); p = r * p; n = r * n; vec3 o = cauda > 0.5 ? raiz3 : (idx > 0.5 ? raiz2 : raiz); p.x *= lado; n.x *= lado; o.x *= lado; VERTEX = p + o; NORMAL = n; v_c = UV2.x; v_vel = abs(cos(ph)) * clamp(mov * 2.2, 0.0, 1.0);
}
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!cena && colado(VERTEX, FRAGCOORD.xy)) discard; // cena: personagem de cutscene, não some rente à câmera
	vec4 x = texture(nervura, UV); vec3 n = FRONT_FACING ? NORMAL : -NORMAL; n = nrm(n + (x.b - 0.5) * 0.07 * vec3(1.0, 0.6, 0.0)); NORMAL = n; float c = clamp(dot(n, VIEW), 0.0, 1.0); float fr = potz(1.0 - c, 3.0);
	vec3 ir = texture(pelicula, vec2(mix(0.35, 1.0, c), fract(x.g * 1.3 + x.b * 0.35 + UV.x * 0.55))).rgb; vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, n); float ve = x.r; float borrao = v_vel;
	vec3 base = mix(tom * 0.35, veia, ve); ALBEDO = base; ROUGHNESS = 0.45; SPECULAR = 0.25; BACKLIGHT = tom * 0.35; vec3 refl = min(mata_em_volta(rw, 0.42), vec3(0.55));
	EMISSION = refl * mix(ir * 1.2, vec3(0.2), ve) * (0.25 + 0.9 * fr) + quente * asa2.z * (0.035 + 0.20 * exp(-UV.x * 3.2)) * (0.5 + ve + 0.4 * x.b) + ir * asa2.z * 0.035;
	float acesa_v = forma * potz(ve, 2.6) * (0.50 + 0.50 * sin(TIME * 3.0 - UV.x * 9.0)) * (1.0 - 0.55 * UV.x); EMISSION += vec3(1.0, 0.50, 0.11) * acesa_v * asa2.z * 3.4; EMISSION = mix(EMISSION, vec3(2.4, 2.1, 1.6), smoothstep(0.35, 1.0, branco));
	float choque = smoothstep(0.80, 1.0, sin(UV.x * 11.0 - TIME * 13.0 + UV.y * 5.0)) + 0.18; EMISSION += vec3(0.30, 0.52, 1.0) * raio * potz(ve, 1.6) * choque * (0.5 + 0.5 * asa2.z) * 3.2; // o golpe do trovão corre pela nervura
	float al = (0.13 + 0.62 * ve + 0.22 * fr + 0.16 * forma * potz(ve, 2.0) + 0.22 * branco) * espessura * x.a * asa.w * mix(1.0, smoothstep(0.0, 0.30, 1.0 - UV.x) * smoothstep(0.0, 0.28, 1.0 - UV.y) * 1.25, clamp(asa.x * (1.0 - asa2.x) * 3.0, 0.0, 1.0)); float n_ef = mix(1.0, copias * 0.34, clamp(asa.x * (1.0 - asa2.x) * 2.5, 0.0, 1.0)); ALPHA = clamp(al * mix(1.0, 0.72, borrao) / n_ef * (asa.x * (1.0 - asa2.x) < 0.03 && v_c > 0.001 ? 0.0 : 1.0), 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
