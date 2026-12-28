shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "chefe_aranha_comum.gdshaderinc"
// Faísca entre dois pontos do mundo: linha quebrada que muda aos saltos.
uniform vec3 de = vec3(0.0); uniform vec3 para = vec3(0.0, 1.0, 0.0); uniform float forca = 0.0; uniform float tempo = 0.0; uniform float sorte = 0.0; uniform float largo = 0.34;
varying float v_x; varying float v_b;
float q1(float x, float s) { float i = floor(x), f = fract(x); return mix(h(vec2(i, s)), h(vec2(i + 1.0, s)), f) - 0.5; }
void vertex() {
	float y = UV.y; v_x = UV.x * 2.0 - 1.0; float s = floor(tempo * 17.0 + sorte * 5.0) + sorte * 31.0; vec3 d = para - de; float L = length(d); d = nrm(d); vec3 l1 = nrm(cross(d, vec3(0.31, 0.2, 0.93))), l2 = cross(d, l1); float env = sin(clamp(y, 0.0, 1.0) * 3.1415927); vec2 j = vec2(q1(y * 5.0, s), q1(y * 5.0, s + 3.0)) * 0.30 + vec2(q1(y * 13.0, s + 7.0), q1(y * 13.0, s + 9.0)) * 0.14 + vec2(q1(y * 31.0, s + 11.0), q1(y * 31.0, s + 13.0)) * 0.06; vec3 p = mix(de, para, y) + (l1 * j.x + l2 * j.y) * L * 0.42 * env - vec3(0.0, 0.0, 0.0); vec3 v = CAMERA_POSITION_WORLD - p; float dist = length(v); p += nrm(cross(d, v)) * v_x * max(largo, dist * 0.004);
	v_b = forca * step(0.30, h(vec2(s, 5.0))) * smoothstep(0.8, 3.0, dist); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() { float r = abs(v_x); ALBEDO = clamp((vec3(0.85, 0.93, 1.0) * exp(-r * r * 90.0) * 9.0 + vec3(0.30, 0.42, 1.0) * potz(max(1.0 - r, 0.0), 2.5) * 0.8) * v_b, vec3(0.0), vec3(60.0)); ALPHA = 1.0; } // LIMPA: soma sempre positiva e limitada
