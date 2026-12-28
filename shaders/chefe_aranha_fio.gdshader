shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never, shadows_disabled;
#include "chefe_aranha_comum.gdshaderinc"
// Fio de seda entre dois pontos do mundo, com gotas de luz que correm por ele.
uniform vec3 de = vec3(0.0); uniform vec3 para = vec3(0.0, 1.0, 0.0); uniform float largo = 0.07; uniform float tempo = 0.0; uniform float treme = 0.0; uniform float forca = 1.0; uniform float ate = 1.0;
varying float v_y; varying float v_x;
void vertex() {
	float y = UV.y * ate; v_y = y * length(para - de); v_x = UV.x * 2.0 - 1.0; vec3 p = mix(de, para, y); vec3 d = nrm(para - de); vec3 l1 = nrm(cross(d, vec3(0.31, 0.2, 0.93))); p += (l1 * sin(tempo * 31.0 + y * 14.0) + cross(d, l1) * sin(tempo * 27.0 + y * 11.0)) * treme * sin(clamp(y, 0.0, 1.0) * 3.1415927); vec3 v = CAMERA_POSITION_WORLD - p; float px = length(v) * 1.3 / max(abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y, 1.0);
	p += nrm(cross(d, v)) * v_x * max(largo, px); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() { float bo = 1.0 - v_x * v_x; float tr = 0.65 + 0.35 * sin(v_y * 9.0 + v_x * 3.0); float go = potz(0.5 + 0.5 * sin(v_y * 0.9 - tempo * 2.4), 18.0); ALBEDO = clamp((vec3(0.42, 0.47, 0.60) * tr + vec3(1.0, 0.72, 0.35) * go * 2.5) * forca, vec3(0.0), vec3(40.0)); ALPHA = clamp(bo * 0.95 * forca, 0.0, 1.0); }
