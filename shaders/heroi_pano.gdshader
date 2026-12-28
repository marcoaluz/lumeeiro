shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// ponta da echarpe: grade fixa dobrada por duas cordas simuladas (beira esquerda e direita)
uniform float branco = 0.0; uniform sampler2D trama : filter_linear_mipmap_anisotropic, repeat_disable; uniform float luz = 1.0; uniform vec3 cor_a : source_color = vec3(0.80, 0.75, 0.62); uniform vec3 cor_b : source_color = vec3(0.36, 0.085, 0.036);
uniform vec3 pts[20]; uniform float agito = 1.0; uniform float semente = 0.0;
vec3 cr(vec3 a, vec3 b, vec3 c, vec3 d, float t) { return 0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t); }
vec3 corda(int o, float v) { float x = clamp(v, 0.0, 0.9999) * 9.0; int i = int(x); return cr(pts[o + max(i - 1, 0)], pts[o + i], pts[o + i + 1], pts[o + min(i + 2, 9)], x - float(i)); }
vec3 pano(vec2 u) { vec3 a = corda(0, u.y), b = corda(10, u.y); vec3 lar = b - a; vec3 t = corda(0, min(u.y + 0.02, 1.0)) - corda(0, u.y - 0.02); vec3 n = nrm(cross(lar, t) + vec3(0.0, 0.0001, 0.0)); float on = sin(u.x * 8.5 + semente + u.y * 5.0 - TIME * 7.0 * agito) * 0.014 * smoothstep(0.0, 0.3, u.y) + sin(u.x * 13.0 + semente * 2.0) * 0.011 * (1.0 - 0.6 * u.y) - (u.x - 0.5) * (u.x - 0.5) * 0.09; return mix(a, b, u.x) + n * on; }
void vertex() { vec2 u = UV; vec3 p = pano(u); vec3 dx = pano(u + vec2(0.02, 0.0)) - pano(u - vec2(0.02, 0.0)), dy = pano(u + vec2(0.0, 0.015)) - pano(u - vec2(0.0, 0.015)); VERTEX = p; NORMAL = nrm(cross(dx, dy) + vec3(0.0, 0.00001, 0.0)); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec4 t = texture(trama, UV); vec3 n = FRONT_FACING ? NORMAL : -NORMAL; vec2 d = vec2(dFdx(t.r), dFdy(t.r)); NORMAL = nrm(n - vec3(d.x, -d.y, 0.0) * 0.9); float barra = smoothstep(0.60, 0.72, UV.y + (t.g - 0.5) * 0.12); float fx = smoothstep(0.012, 0.0, abs(UV.y - 0.55)) + smoothstep(0.006, 0.0, abs(UV.y - 0.575));
	vec3 c = mix(cor_a, cor_b, clamp(barra + fx, 0.0, 1.0)) * (0.40 + 0.75 * t.r) * (0.82 + 0.36 * t.g); float c0 = clamp(dot(NORMAL, VIEW), 0.0, 1.0); ALBEDO = c; ROUGHNESS = 0.88; SPECULAR = 0.25; BACKLIGHT = c * 0.75; RIM = 0.35; RIM_TINT = 0.7;
	EMISSION = c * vec3(0.05, 0.085, 0.095) * (0.5 + potz(1.0 - c0, 2.0)) + c * vec3(1.0, 0.55, 0.22) * luz * 0.05; ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = 0.45; ALPHA_ANTIALIASING_EDGE = 0.25; ALPHA_TEXTURE_COORDINATE = UV * vec2(512.0, 1024.0);
	EMISSION = mix(EMISSION, vec3(3.3, 2.9, 2.25), smoothstep(0.45, 1.0, branco));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
