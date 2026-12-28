shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled; // sem névoa: com alfa já multiplicado ela pintaria o quadrado inteiro
#include "chefe_aranha_comum.gdshaderinc"
// Tudo o que se solta do Breu. Instância: origem = nascimento, base.x = velocidade; CUSTOM = (hora, vida, tamanho, sorteio); COLOR.r = tipo / 8:
// 0 breu (fumaça que come a luz), 1 cinza, 2 faísca ciano, 3 veneno, 4 poeira do chão, 5 fagulha de ouro que corre para `boca`
uniform sampler2D velho : filter_linear_mipmap, repeat_enable; uniform float relogio = 0.0; uniform float chao = 0.0; uniform vec3 boca = vec3(0.0); uniform vec3 clima : source_color = vec3(0.10, 0.12, 0.17);
varying vec2 v_q; varying float v_x; varying float v_t; varying float v_s; varying float v_a;
void vertex() {
	vec4 c = INSTANCE_CUSTOM; float ti = floor(COLOR.r * 8.0 + 0.5); float id = relogio - c.x; float x = id / max(c.y, 0.01); v_x = x; v_t = ti; v_s = c.w; v_q = VERTEX.xy * 2.0; v_a = 1.0;
	if (x < 0.0 || x > 1.0) { POSITION = vec4(0.0, 0.0, -10.0, 1.0); }
	else {
		vec3 o = MODEL_MATRIX[3].xyz, v = MODEL_MATRIX[0].xyz; float dr = ti < 0.5 ? 1.6 : (ti < 1.5 ? 1.9 : (ti < 2.5 ? 1.3 : (ti < 3.5 ? 0.12 : 2.6))); float gr = ti < 0.5 ? 0.35 : (ti < 1.5 ? -2.6 : (ti < 2.5 ? 2.4 : (ti < 3.5 ? -26.0 : 0.25))); vec3 p = o + v * (1.0 - exp(-dr * id)) / dr; p.y += ti > 2.5 && ti < 3.5 ? 0.5 * gr * id * id : gr * (id - (1.0 - exp(-dr * id)) / dr) / max(dr * 0.5, 0.2);
		vec3 on = vec3(sin(id * 2.3 + c.w * 40.0), sin(id * 1.9 + c.w * 71.0) * 0.4, cos(id * 2.1 + c.w * 53.0)); p += on * (ti < 0.5 ? 0.35 : (ti < 2.5 ? 0.55 : 0.0)) * min(id, 1.5); if (ti > 4.5) { float y = potz(x, 1.7); p = mix(p + on * 0.3, boca, y); } if (ti > 0.5) p.y = max(p.y, chao + 0.06);
		vec3 vn = v * exp(-dr * id) + vec3(0.0, ti > 2.5 && ti < 3.5 ? gr * id : (ti < 2.5 && ti > 1.5 ? 2.0 : 0.0), 0.0); if (ti > 4.5) vn = (boca - o) * 1.7 * potz(x, 0.7) / max(c.y, 0.1); vec4 cs = VIEW_MATRIX * vec4(p, 1.0); float d = max(length(cs.xyz), 0.01); float s = c.z;
		if (ti < 0.5) s *= 0.55 + 1.5 * sqrt(x); else if (ti > 3.5 && ti < 4.5) s *= 0.4 + 1.6 * sqrt(x); else s = max(s, d * 0.0022); vec2 q = VERTEX.xy;
		if (ti < 0.5 || (ti > 3.5 && ti < 4.5) || (ti > 0.5 && ti < 1.5)) { float a = c.w * 6.28 + id * (ti < 1.5 && ti > 0.5 ? 3.0 : 0.25) * (c.w > 0.5 ? 1.0 : -1.0); q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * q; if (ti > 0.5 && ti < 1.5) q.y *= 0.25 + 0.75 * abs(sin(id * 4.0 + c.w * 20.0)); cs.xy += q * s * 2.0; }
		else { vec3 vv = (VIEW_MATRIX * vec4(vn, 0.0)).xyz; float ve = length(vv.xy); vec2 e = ve > 0.01 ? vv.xy / ve : vec2(0.0, 1.0); float al = 1.0 + min(ve * 0.10 / max(s, 0.03) * 0.25, 7.0); cs.xy += (e * q.y * al + vec2(-e.y, e.x) * q.x) * s * 2.0; }
		v_a = smoothstep(ti < 0.5 ? 2.5 : 0.8, ti < 0.5 ? 9.0 : 2.5, d); POSITION = PROJECTION_MATRIX * cs; }
}
void fragment() {
	float r = length(v_q), ma = max(1.0 - r, 0.0); vec3 c = vec3(0.0); float a = 0.0;
	if (v_t < 0.5) { float n = textureLod(velho, v_q * 0.10 + v_s * 7.0 + v_x * 0.04, 1.5).r * 0.65 + textureLod(velho, v_q * 0.22 + v_s * 3.0 - v_x * 0.06, 1.5).r * 0.35; float d = smoothstep(0.05, 0.95, n + ma * 0.75 - 0.35 - 0.25 * v_x) * smoothstep(0.0, 0.75, ma); a = d * smoothstep(0.0, 0.18, v_x) * smoothstep(1.0, 0.45, v_x) * 0.80 * v_a; c = clima * 0.10 * a * (1.0 - n); }
	else if (v_t < 1.5) { a = smoothstep(0.02, 0.12, ma - 0.75 * texture(velho, v_q * 0.11 + v_s * 3.0).r + 0.12) * smoothstep(1.0, 0.7, v_x) * v_a; float br = exp(-v_x * 9.0); c = (vec3(0.040, 0.044, 0.050) * (0.5 + v_s) + vec3(0.05, 0.60, 0.70) * br * 0.8) * a; }
	else if (v_t < 2.5) { float n = exp(-r * r * 14.0) + ma * ma * 0.25; float b = smoothstep(0.0, 0.05, v_x) * smoothstep(1.0, 0.35, v_x) * (0.55 + 0.45 * sin(v_x * 60.0 * (0.5 + v_s) + v_s * 30.0)); c = mix(vec3(0.05, 0.72, 0.90), vec3(0.75, 1.0, 1.0), exp(-r * r * 22.0)) * n * b * 3.4 * v_a; }
	else if (v_t < 3.5) { float m = smoothstep(0.0, 0.3, ma); a = m * 0.75 * smoothstep(1.0, 0.85, v_x); c = (vec3(0.03, 0.30, 0.20) + vec3(0.30, 1.0, 0.70) * exp(-potz(length(v_q - vec2(0.25, 0.3)) * 2.6, 2.0))) * a * 1.2; }
	else if (v_t < 4.5) { float n = textureLod(velho, v_q * 0.12 + v_s * 5.0, 1.5).r; a = smoothstep(0.10, 0.95, n + ma * 0.7 - 0.3) * smoothstep(0.0, 0.8, ma) * smoothstep(0.0, 0.06, v_x) * smoothstep(1.0, 0.2, v_x) * 0.42 * v_a; c = clima * 1.0 * a; }
	else { float n = exp(-r * r * 14.0) + ma * ma * 0.25; c = mix(vec3(1.0, 0.45, 0.07), vec3(1.0, 0.92, 0.66), exp(-r * r * 20.0)) * n * smoothstep(0.0, 0.1, v_x) * 3.0 * v_a; }
	ALBEDO = clamp(c, vec3(0.0), vec3(60.0)); ALPHA = clamp(a, 0.0, 1.0); PREMUL_ALPHA_FACTOR = 1.0; // LIMPA: cor já multiplicada, sempre positiva e limitada
}
