shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// projéteis e gotas (MultiMesh). cor = COLOR; INSTANCE_CUSTOM = (raio, comprimento, forma, semente). forma 0 risco com cabeça, 1 gota pulsante
varying flat vec4 v_c;
void vertex() { v_c = INSTANCE_CUSTOM; vec3 o = MODEL_MATRIX[3].xyz, d = nrm(MODEL_MATRIX[2].xyz); vec3 v = o - CAMERA_POSITION_WORLD; float dist = length(v); float r = max(v_c.x, dist * 0.0016); vec3 s = nrm(cross(d, v) + vec3(0.00001)); vec3 cima = nrm(cross(s, v)); float fr = abs(dot(d, v / dist)); float comp = v_c.y * (1.0 - 0.6 * fr); vec3 ax = nrm(mix(d, cima * sign(dot(d, cima) + 0.0001), fr * fr)); vec3 p = o + s * VERTEX.x * r * 2.0 + ax * (VERTEX.y * (comp + 2.0 * r) + comp * 0.5); if (v_c.z > 0.5) { p = o + INV_VIEW_MATRIX[0].xyz * VERTEX.x * r * 2.0 + INV_VIEW_MATRIX[1].xyz * VERTEX.y * r * 2.0; } POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0); }
void fragment() {
	float f; vec3 c = COLOR.rgb; if (v_c.z > 0.5) { vec2 p = UV * 2.0 - 1.0; float r = length(p); float pu = 0.8 + 0.2 * sin(TIME * 7.0 + v_c.w * 30.0); f = exp(-r * r * 34.0) * 5.0 + potz(max(1.0 - r, 0.0), 2.4) * 0.75; f += exp(-abs(p.x) * 26.0) * potz(max(1.0 - abs(p.y), 0.0), 3.0) * 0.5 + exp(-abs(p.y) * 26.0) * potz(max(1.0 - abs(p.x), 0.0), 3.0) * 0.5; f *= pu; c = mix(c, vec3(1.0, 0.93, 0.75), exp(-r * r * 40.0)); }
	else { float x = abs(UV.x - 0.5) * 2.0, y = UV.y; float cab = v_c.x * 2.0 / (v_c.y + 2.0 * v_c.x); vec2 q = vec2(x, (y - cab * 0.5) / max(cab * 0.5, 0.001)); float cauda = potz(max(1.0 - x, 0.0), 2.0) * potz(max(1.0 - y, 0.0), 2.2) * step(cab * 0.3, y); f = exp(-dot(q, q) * 3.0) * 4.5 + cauda * 2.2; c = mix(c, vec3(1.0, 0.95, 0.8), exp(-dot(q, q) * 5.0)); }
	ALBEDO = c * f * COLOR.a;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
