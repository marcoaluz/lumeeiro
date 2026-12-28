shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, diffuse_lambert_wrap, specular_disabled;
#include "terras_fx.gdshaderinc"
// Pó de asa: tufos macios com escamas que piscam. INSTANCE_CUSTOM = (qual tufo, semente, força, giro)
uniform sampler2D puf : filter_linear_mipmap, repeat_disable; uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D prof : hint_depth_texture, filter_nearest; varying flat vec4 v_c; varying float v_z;
void vertex() { v_c = INSTANCE_CUSTOM; float a = v_c.w + TIME * 0.35 * (v_c.y - 0.5); float s = length(MODEL_MATRIX[0].xyz); vec2 q = vec2(VERTEX.x * cos(a) - VERTEX.y * sin(a), VERTEX.x * sin(a) + VERTEX.y * cos(a)) * s; MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz, 0.0), vec4(INV_VIEW_MATRIX[1].xyz, 0.0), vec4(INV_VIEW_MATRIX[2].xyz, 0.0), MODEL_MATRIX[3]); VERTEX = vec3(q, 0.0); NORMAL = vec3(0.0, 0.0, 1.0); v_z = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z; }
void fragment() {
	int i = int(v_c.x) % 4; float d = texture(puf, UV * 0.5 + vec2(float(i % 2), float(i / 2)) * 0.5).r; vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(prof, SCREEN_UV).r, 1.0); float s = smoothstep(0.0, 1.0, v_z - q.z / q.w) * smoothstep(0.3, 2.4, -v_z); vec2 g = UV * 13.0 + v_c.y * 17.0; vec2 id = floor(g); float r = sorte(id.x * 17.0 + id.y * 131.0); vec2 o = vec2(sorte(r * 91.0), sorte(r * 57.0)) * 0.7 + 0.15; float br = smoothstep(0.17, 0.0, length(fract(g) - o)) * step(0.72, r) * smoothstep(0.2, 1.0, sin(TIME * (3.0 + 6.0 * r) + r * 90.0));
	NORMAL = nrm(vec3((UV.x - 0.5) * 1.4, (0.5 - UV.y) * 1.4, 0.8)); ALBEDO = COLOR.rgb; BACKLIGHT = COLOR.rgb * 0.7; EMISSION = COLOR.rgb * (0.10 + 0.20 * d) + vec3(0.95, 0.90, 1.0) * br * 2.6 * d; ALPHA = clamp(d * COLOR.a * s * v_c.z + br * d * s * 0.8, 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
