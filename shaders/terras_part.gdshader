shader_type spatial;
render_mode blend_mix, cull_disabled, specular_schlick_ggx, diffuse_lambert_wrap, shadows_disabled;
#include "terras_fx.gdshaderinc"
// forma: 0 gota d'água, 1 torrão, 2 pétala, 3 caco de asa, 4 fiapo de seda ou pelo, 5 grão de pólen (disco sempre de frente)
uniform int forma = 0; uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D nervura : filter_linear_mipmap, repeat_enable; varying float v_s; varying vec3 v_l;
void vertex() {
	v_s = fract(float(INSTANCE_ID) * 0.61803 + 0.13); v_l = VERTEX;
	if (forma == 2) { float o = sin(TIME * (5.0 + 5.0 * v_s) + v_s * 40.0); VERTEX.z += o * 0.35 * VERTEX.y * VERTEX.y * 4.0; }
	if (forma == 4) { float o = TIME * 7.0 + v_s * 40.0; VERTEX.x += sin(VERTEX.y * 9.0 + o) * 0.07 * (0.5 + abs(VERTEX.y)); VERTEX.z += cos(VERTEX.y * 7.0 + o * 0.8) * 0.07; }
	if (forma >= 1 && forma <= 4) { vec3 e = nrm(vec3(sin(v_s * 40.0), cos(v_s * 71.0), sin(v_s * 97.0 + 1.0))); float a = TIME * (forma == 1 ? 9.0 : 3.5) * (0.4 + v_s) + v_s * 60.0; float si = sin(a), co = cos(a); VERTEX = VERTEX * co + cross(e, VERTEX) * si + e * dot(e, VERTEX) * (1.0 - co); NORMAL = NORMAL * co + cross(e, NORMAL) * si + e * dot(e, NORMAL) * (1.0 - co); }
	if (forma == 5) { float e = length(MODEL_MATRIX[0].xyz); float d = distance(MODEL_MATRIX[3].xyz, CAMERA_POSITION_WORLD); MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); VERTEX *= max(e, d * 0.012); }
}
void fragment() {
	vec3 n = nrm(FRONT_FACING ? NORMAL : -NORMAL); vec3 co = COLOR.rgb; float al = COLOR.a; float c = clamp(abs(dot(n, VIEW)), 0.0, 1.0), fr = potz(1.0 - c, 2.5); SPECULAR = 0.3;
	if (forma == 0) { ALBEDO = co * 0.35; ROUGHNESS = 0.05; SPECULAR = 0.8; EMISSION = co * (0.10 + 0.95 * fr) + vec3(0.8, 0.95, 1.0) * smoothstep(0.93, 0.98, dot(n, nrm(VIEW + vec3(-0.4, 0.7, 0.3)))) * 0.8; al *= 0.45 + 0.5 * fr; }
	else if (forma == 1) { float g = texture(ruido, v_l.xy * 2.0 + v_l.z + v_s).b; n = nrm(n + (g - 0.5) * vec3(0.8, 0.5, 0.0)); ALBEDO = co * (0.45 + 1.0 * g); ROUGHNESS = 0.95; EMISSION = co * vec3(0.05, 0.08, 0.09) * (0.3 + fr); }
	else if (forma == 2) { float y = UV.y; vec3 b = co * (0.75 + 0.35 * y) * (1.0 - 0.18 * smoothstep(0.4, 0.9, abs(sin(UV.x * 18.0)))); ALBEDO = b; ROUGHNESS = 0.7; BACKLIGHT = b * 0.8; EMISSION = b * (vec3(0.07, 0.10, 0.11) + 0.35 * fr); al *= smoothstep(1.0, 0.9, length((UV - 0.5) * vec2(2.0, 2.0))); }
	else if (forma == 3) { vec4 x = texture(nervura, fract(UV * vec2(0.22, 0.42) + vec2(v_s, 0.03 + 0.5 * step(0.5, v_s)) * vec2(0.7, 1.0))); float bo = smoothstep(0.0, 0.12, 0.92 - length((UV - 0.5) * vec2(1.9, 2.0)) - 0.16 * sin(atan(UV.y - 0.5, UV.x - 0.5) * 5.0 + v_s * 30.0)); vec3 ir = 0.6 + 0.4 * cos(vec3(0.0, 2.1, 4.2) + (c * 3.0 + v_s) * 6.28318); ALBEDO = mix(co, co * 0.12, x.r); ROUGHNESS = 0.2; SPECULAR = 0.7; BACKLIGHT = co * 0.5; EMISSION = co * ir * (0.18 + 0.9 * fr); al *= bo * (0.42 + 0.5 * x.r + 0.35 * fr); }
	else if (forma == 4) { ALBEDO = co; ROUGHNESS = 0.6; BACKLIGHT = co * 0.6; EMISSION = co * 0.30; al *= smoothstep(1.0, 0.6, abs(UV.y * 2.0 - 1.0)); }
	else { float r = length(UV * 2.0 - 1.0); n = nrm(vec3((UV.x - 0.5) * 1.8, (0.5 - UV.y) * 1.8, 0.8)); ALBEDO = min(co, vec3(1.0)); ROUGHNESS = 0.8; BACKLIGHT = min(co, vec3(1.0)) * 0.6; EMISSION = co * 0.55 * smoothstep(0.9, 0.0, r); al *= smoothstep(1.0, 0.62, r); }
	NORMAL = n; ALPHA = clamp(al, 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.05, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
