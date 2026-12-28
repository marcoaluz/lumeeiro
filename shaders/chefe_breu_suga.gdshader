shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "chefe_aranha_comum.gdshaderinc"
// `apaga`: a luz do lugar vira fio e corre em espiral para dentro dele. INSTANCE_CUSTOM = quatro sorteios; `puxa` 0..1 = andamento; `fim` = ponto que bebe (mundo)
uniform float puxa = 0.0; uniform vec3 fim = vec3(0.0); uniform float raio = 42.0; uniform float tempo = 0.0; uniform float forca = 1.0;
varying vec2 v_q; varying float v_b; varying float v_s;
vec3 onde(vec4 c, float t) { float a = c.x * 6.2831853 + t * t * (1.6 + 1.6 * c.y); float r = raio * (0.35 + 0.65 * c.z) * potz(1.0 - t, 1.6); float y = mix(1.0 + 26.0 * c.w * c.w, 0.0, smoothstep(0.0, 1.0, t)); return fim + vec3(cos(a) * r, (y - 6.0) * (1.0 - t) , sin(a) * r); }
void vertex() {
	vec4 c = INSTANCE_CUSTOM; float t = fract(c.x * 13.0) + puxa * 2.6; t = t < 2.6 ? fract(t) : 1.0; v_q = VERTEX.xy * 2.0; v_s = c.w; vec4 a = VIEW_MATRIX * vec4(onde(c, t), 1.0), b = VIEW_MATRIX * vec4(onde(c, max(t - 0.05 - 0.05 * t, 0.0)), 1.0); vec2 e = a.xy - b.xy; float l = length(e); e = l > 1e-4 ? e / l : vec2(1.0, 0.0); float s = max(0.10 * (0.6 + c.y), length(a.xyz) * 0.0018); vec4 cs = mix(b, a, VERTEX.x + 0.5); cs.xy += vec2(-e.y, e.x) * VERTEX.y * 2.0 * s + e * v_q.x * s;
	v_b = smoothstep(0.0, 0.12, t) * smoothstep(1.0, 0.92, t) * smoothstep(0.0, 0.15, puxa) * smoothstep(1.0, 0.90, puxa) * forca * smoothstep(1.0, 4.0, length(a.xyz)); POSITION = PROJECTION_MATRIX * cs; }
void fragment() { float y = exp(-v_q.y * v_q.y * 5.0) - 0.006; float x = smoothstep(-1.0, 0.7, v_q.x) * smoothstep(1.0, 0.85, v_q.x); ALBEDO = clamp(mix(vec3(1.0, 0.60, 0.20), vec3(0.45, 0.85, 1.0), step(0.55, v_s)) * max(y, 0.0) * x * v_b * 1.8, vec3(0.0), vec3(60.0)); ALPHA = 1.0; } // LIMPA: soma sempre positiva e limitada
