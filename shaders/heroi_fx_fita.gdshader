shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// fita de luz por pontos: rastro da ponta das asas
uniform vec3 pts[24]; uniform vec3 cor : source_color = vec3(1.0, 0.42, 0.08); uniform float forca = 1.0; uniform float largura = 0.02;
void vertex() { float x = UV.y * 22.99; int i = int(x); vec3 p = mix(pts[i], pts[i + 1], fract(x)); vec3 t = pts[i + 1] - pts[i] + vec3(0.0, 0.0, 0.00001); vec3 w = (MODEL_MATRIX * vec4(p, 1.0)).xyz; vec3 s = nrm(cross(t, w - CAMERA_POSITION_WORLD) + vec3(0.000001)); VERTEX = p + s * (UV.x - 0.5) * largura * (1.0 - UV.y * 0.7); }
void fragment() { float a = 1.0 - abs(UV.x - 0.5) * 2.0; ALBEDO = cor * a * a * potz(1.0 - UV.y, 1.6) * smoothstep(0.0, 0.03, UV.y) * forca;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
