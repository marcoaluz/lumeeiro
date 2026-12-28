shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D teia_t : repeat_disable, filter_linear_mipmap_anisotropic;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float m = (1.0 - UV.x * UV.x) ; vec2 q = UV * 2.0 - 1.0; float k = max(0.0, 1.0 - dot(q, q)); vec3 n = nrm(mat3(MODEL_MATRIX) * NORMAL); wp += n * k * (sin(relogio * 0.9 + wp.x) * 0.12 + 0.35) + foge(wp, k * 1.4); VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; }
void fragment() { float a = texture(teia_t, UV).a; vec3 q = texture(ruido_t, UV * 0.8 + wp.xz * 0.02).rgb; float d = distance(wp, olho); a *= smoothstep(0.12, 0.45, q.r) * smoothstep(110.0, 60.0, d) * smoothstep(0.8, 3.0, d); vec2 ac = acorda(wp); ALBEDO = vec3(0.62, 0.64, 0.62); ALPHA = a * 0.75; ROUGHNESS = 0.4; SPECULAR = 0.7; BACKLIGHT = vec3(0.7); EMISSION = vec3(0.02, 0.10, 0.07) * ac.x + vec3(1.0, 0.6, 0.2) * ac.y;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
