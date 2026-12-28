shader_type spatial;
// Coluna de luz e poeira de ouro sobre o girassol aceso: cilindro que se dissolve para cima e nas bordas. Faz a flor aparecer de longe mesmo ao sol.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "res://shaders/campo_comum.gdshaderinc"
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float acesa = 0.0;
varying vec3 vp; varying float y; varying float dist;
void vertex() { y = UV.y; vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; dist = distance(MODEL_MATRIX[3].xz, olho.xz); vp = (VIEW_MATRIX * vec4(w, 1.0)).xyz; }
void fragment() {
	float bei = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0); float n = texture(ruido_t, vec2(UV.x * 3.0 + relogio * 0.012, UV.y * 0.55 + relogio * 0.035)).r * 0.6 + texture(ruido_t, vec2(UV.x * 7.0 - relogio * 0.02, UV.y * 1.3 + relogio * 0.06)).b * 0.4; float sobe = 1.0 - y; float z = texture(depth_tex, SCREEN_UV).r; vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); float dz = -q.z / max(abs(q.w), 1e-6) * sign(q.w) + vp.z;
	ALBEDO = vec3(1.0, 0.66, 0.22) * acesa * 1.3; ALPHA = clamp(potz(bei, 2.4) * smoothstep(0.25, 0.85, n) * potz(1.0 - sobe, 1.4) * smoothstep(0.0, 0.10, sobe) * smoothstep(0.0, 5.0, dz) * smoothstep(7.0, 26.0, dist) * 0.42, 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
