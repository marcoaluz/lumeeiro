shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "chefe_aranha_comum.gdshaderinc"
// Os vaga-lumes presos escapam: estouram para fora, param um instante sem acreditar, e sobem em espiral. INSTANCE_CUSTOM = quatro sorteios. `solto` = tempo de cena desde que o vidro abriu.
uniform float solto = 0.0; uniform vec3 alvo = vec3(0.0); uniform float forca = 1.0; uniform vec3 cor : source_color = vec3(1.0, 0.60, 0.16);
varying float v_b; varying vec2 v_q; varying float v_s;
vec3 rota(vec4 c, float t) {
	vec3 s0 = nrm(c.yzw * 2.0 - 1.0) * (0.35 + 0.65 * fract(c.x * 17.0)) * vec3(3.3, 3.1, 4.0); float sai = 1.0 - exp(-t * 2.6); vec3 p = s0 * (1.0 + sai * (0.6 + 1.6 * c.z)); float ang = c.z * 6.2831 + t * (0.7 + 0.8 * c.w); float raio = (2.0 + 6.5 * c.y) * mix(1.0, 0.5, smoothstep(2.0, 5.0, t)); float y = potz(max(t - 0.75, 0.0), 1.7) * (1.6 + 2.6 * c.w);
	p = mix(p, vec3(cos(ang) * raio, p.y, sin(ang) * raio), smoothstep(0.7, 2.4, t)); p.y += y; if (c.x > 0.90) { vec3 a = alvo + vec3(cos(ang * 1.9), sin(ang * 1.3) * 0.5, sin(ang * 1.9)) * (1.4 + 1.4 * c.y); p = mix(p, a, smoothstep(0.9, 2.3, t) * (1.0 - smoothstep(3.6, 5.0, t))); } // alguns vão agradecer ao herói
	return p + vec3(sin(t * 3.1 + c.x * 40.0), sin(t * 2.7 + c.y * 50.0), cos(t * 3.7 + c.z * 60.0)) * 0.35 * smoothstep(0.1, 1.0, t); }
void vertex() {
	vec4 c = INSTANCE_CUSTOM; float t = max(solto - c.y * c.y * 1.1, 0.0); vec3 p = rota(c, t); vec3 w = (MODEL_MATRIX * vec4(p, 1.0)).xyz; vec4 cs = VIEW_MATRIX * vec4(w, 1.0); float d = length(cs.xyz); float tam = max(0.62 * (0.75 + 0.5 * c.z), d * 0.0078);
	v_q = VERTEX.xy * 2.0; float junto = 0.5 + 0.5 * sin(solto * 4.2 - 1.2); float so = 0.5 + 0.5 * sin(solto * (4.0 + 3.0 * c.w) + c.x * 30.0); v_b = mix(junto, so, smoothstep(0.8, 2.6, t)); v_b = (0.35 + 0.95 * v_b * v_b) * smoothstep(0.0, 0.08, solto) * (1.0 - smoothstep(4.5, 5.2, solto + c.x * 0.3)) * forca * smoothstep(0.8, 2.5, d); v_s = c.x;
	vec3 dir_ = nrm(cs.xyz); POSITION = PROJECTION_MATRIX * (cs + vec4(VERTEX.xy * tam * 2.0, 0.0, 0.0));
}
void fragment() { float r = length(v_q); float nuc = exp(-r * r * 42.0), ha = max(1.0 - r, 0.0); ha = ha * ha * ha; ALBEDO = clamp((mix(cor, vec3(1.0, 0.94, 0.74), nuc) * nuc * 5.5 + cor * ha * 0.75) * v_b, vec3(0.0), vec3(60.0)); ALPHA = 1.0; } // LIMPA: soma sempre positiva e limitada
