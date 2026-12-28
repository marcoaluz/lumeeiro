shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
// Teia velha do teto: lençol de fios e poeira. UV = (través, queda); custom.x = acaso.
#include "res://shaders/gruta_comum.gdshaderinc"
uniform sampler2D teia_t : repeat_enable, filter_linear_mipmap_anisotropic; uniform float some = 120.0;
varying vec3 wp; varying float ac;
void vertex() { ac = INSTANCE_CUSTOM.x; VERTEX *= smoothstep(some, some * 0.75, distance(MODEL_MATRIX[3].xyz, olho)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 d = vec3(sin(relogio * 0.5 + ac * 9.0 + UV.x * 3.0), 0.0, cos(relogio * 0.43 + ac * 7.0)) * UV.y * 0.30 + foge(wp, UV.y * 1.2); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz; }
void fragment() {
	vec4 q = texture(ruido_t, UV * vec2(0.7, 0.45) + ac * 3.0); float f1 = texture(ruido_t, vec2(UV.x * 2.6 + UV.y * 0.6, UV.y * 0.16) + ac).a, f2 = texture(ruido_t, vec2(UV.x * 0.5 - UV.y * 0.3, UV.y * 2.2) + ac * 5.0).a; float fios = max(smoothstep(0.55, 0.85, f1), smoothstep(0.62, 0.9, f2) * 0.8); float te = texture(teia_t, UV * 0.8 + ac).a; float bor = smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x) * smoothstep(1.0, 0.55 + 0.4 * q.b, UV.y); float al = (0.05 + 0.34 * fios + 0.30 * te) * smoothstep(0.25, 0.60, q.r + 0.12) * bor;
	float d = distance(wp, olho); ALBEDO = vec3(0.46, 0.46, 0.50); ALPHA = clamp(al * smoothstep(0.6, 3.5, d), 0.0, 0.85); ROUGHNESS = 0.8; SPECULAR = 0.2; vec2 a = acorda(wp); float hd = distance(wp, heroi); EMISSION = vec3(0.012, 0.016, 0.028) + vec3(1.0, 0.7, 0.4) * 0.10 / (1.0 + hd * hd * 0.02) * fios + OURO * a.y * fios;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
void light() { DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * (0.45 + 0.8 * potz(max(dot(-VIEW, LIGHT), 0.0), 3.0)) / PI; }
