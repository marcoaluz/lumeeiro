shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, diffuse_lambert_wrap, specular_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
uniform sampler2D puf : filter_linear_mipmap, repeat_disable; uniform sampler2D prof : hint_depth_texture, filter_nearest; varying flat vec2 v_o; varying float v_z;
void vertex() { int i = INSTANCE_ID % 4; v_o = vec2(float(i % 2), float(i / 2)) * 0.5; float a = float(INSTANCE_ID) * 2.4 + INSTANCE_CUSTOM.y * 0.8; float s = length(MODEL_MATRIX[0].xyz); vec2 q = vec2(VERTEX.x * cos(a) - VERTEX.y * sin(a), VERTEX.x * sin(a) + VERTEX.y * cos(a)) * s; MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz, 0.0), vec4(INV_VIEW_MATRIX[1].xyz, 0.0), vec4(INV_VIEW_MATRIX[2].xyz, 0.0), MODEL_MATRIX[3]); VERTEX = vec3(q, 0.0); NORMAL = vec3(0.0, 0.0, 1.0); v_z = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z; }
void fragment() { float d = texture(puf, UV * 0.5 + v_o).r; vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(prof, SCREEN_UV).r, 1.0); float s = smoothstep(0.0, 0.7, v_z - q.z / q.w) * smoothstep(0.2, 1.2, -v_z); NORMAL = nrm(vec3((UV.x - 0.5) * 1.2, (0.5 - UV.y) * 1.2, 0.8)); ALBEDO = COLOR.rgb; BACKLIGHT = COLOR.rgb * 0.6; EMISSION = COLOR.rgb * vec3(0.05, 0.08, 0.09); ALPHA = clamp(d * COLOR.a * s, 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
