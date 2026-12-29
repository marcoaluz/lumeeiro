shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN
// tipo 0: o pequeno sol do enxame. tipo 1: o casulo do abalo, placas de casca feitas de luz. par = (tipo, força, clarão, semente)
instance uniform vec4 par = vec4(0.0, 1.0, 0.0, 0.0); uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; varying vec3 v_n;
vec3 hexa(vec2 p) { const vec2 s = vec2(1.0, 1.7320508); vec4 c = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5; vec4 h = vec4(p - c.xy * s, p - (c.zw + 0.5) * s); vec2 q = dot(h.xy, h.xy) < dot(h.zw, h.zw) ? h.xy : h.zw; vec2 a = abs(q); return vec3(q, 0.5 - max(a.x, dot(a, s * 0.5))); }
void vertex() { v_n = NORMAL; if (par.x < 0.5) { float t = TIME * 2.2; VERTEX += NORMAL * 0.006 * (sin(t + VERTEX.x * 7.0) + sin(t * 1.4 + VERTEX.y * 9.0)); } }
void fragment() {
	float c = clamp(dot(nrm(NORMAL), VIEW), 0.0, 1.0); vec3 n = nrm(v_n); vec2 q = vec2(atan(n.x, n.z) * 0.95, asin(clamp(n.y, -1.0, 1.0)) * 1.1); vec3 o;
	float nucleo = 0.0;
	if (par.x < 0.5) { // o miolo ocupa 0,6 do raio; dali para fora são só as chamas
		float r = sqrt(max(0.0, 1.0 - c * c)) / 0.60; vec3 lado = nrm(NORMAL - VIEW * c); nucleo = smoothstep(1.02, 0.96, r); float cc = sqrt(max(0.0, 1.0 - r * r)); vec3 w = mat3(INV_VIEW_MATRIX) * (lado * min(r, 1.0) + VIEW * cc);
		float a = texture(ruido, w.xy * 0.45 + vec2(TIME * 0.09, w.z * 0.3)).r, b = texture(ruido, w.zy * 0.9 - vec2(TIME * 0.16, w.x * 0.4)).g; float g = a * 0.6 + b * 0.4; float ch = texture(ruido, lado.xy * 0.42 + vec2(-TIME * 0.10, r * 0.22 - TIME * 0.22)).r; float fora = clamp((r - 1.0) / 0.62, 0.0, 1.0);
		vec3 sup = mix(vec3(1.0, 0.26, 0.02), vec3(1.0, 0.66, 0.20), smoothstep(0.32, 0.66, g)) * (0.55 + 0.75 * smoothstep(0.35, 0.80, g)) * (0.75 + 0.5 * cc) + vec3(1.0, 0.36, 0.05) * potz(1.0 - cc, 3.0) * 0.8;
		o = (sup * nucleo + vec3(1.0, 0.34, 0.05) * potz(1.0 - fora, 3.0) * (0.35 + 1.3 * smoothstep(0.35, 0.75, ch)) * (1.0 - nucleo)) * max(par.z, 0.01);
	}
	else { vec3 h = hexa(q * 3.4); float beira = smoothstep(0.075, 0.0, h.z), pulso = 0.5 + 0.5 * sin(TIME * 3.4 - n.y * 6.0); o = vec3(0.45, 1.0, 0.42) * (beira * (0.35 + 0.9 * potz(1.0 - c, 1.5)) + potz(1.0 - c, 3.0) * 0.7) * (0.6 + 0.4 * pulso) + vec3(1.0, 0.75, 0.35) * par.z * (0.35 + beira * 2.0); }
	ALPHA = 0.94 * nucleo * clamp(par.y, 0.0, 1.0); ALBEDO = o * par.y; // o sol cobre o que está atrás; o casulo só soma luz
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
