shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
#include "terras_fx.gdshaderinc"
// A gosma da lacraia: uma bolha viva que incha no chão. par = (tamanho 0..1, estouro 0..1, semente, quanto já levou de tiro 0..1)
instance uniform vec4 par = vec4(0.0);
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
varying vec3 v_p;
void vertex() {
	vec3 p = VERTEX; float t = TIME * (1.6 + 1.2 * par.w) + par.z * 40.0; float o = 0.05 * sin(p.x * 2.6 + p.z * 1.9 + t) + 0.045 * sin(p.z * 3.1 - p.y * 2.0 - t * 1.3 + 1.0) + 0.035 * sin(p.y * 4.0 + p.x * 3.0 + t * 1.9); p *= 1.0 + o * (0.7 + 0.6 * par.w) + 0.05 * sin(t * 1.7); p.y = p.y > 0.0 ? p.y * 0.78 : max(p.y, -0.30); p.xz *= 1.0 + 0.34 * smoothstep(0.25, -0.30, p.y);
	p *= 1.0 + 0.55 * par.y; v_p = VERTEX; VERTEX = p; NORMAL = nrm(NORMAL + vec3(cos(v_p.x * 4.0 + t), 0.0, sin(v_p.z * 5.0 - t * 1.3)) * 0.22);
}
vec4 tres(vec3 p, vec3 w) { return texture(ruido, p.zy) * w.x + texture(ruido, p.xz) * w.y + texture(ruido, p.xy) * w.z; } // o ruído pelos três eixos: sem polo, sem gomos
void fragment() {
	vec3 w = abs(v_p) * abs(v_p); w /= max(w.x + w.y + w.z, 0.001); vec3 q = v_p + par.z * 7.0; float n = tres(q * 0.42 + vec3(0.0, TIME * 0.03, 0.0), w).r, m = tres(q * 1.05 - vec3(0.0, TIME * 0.06, 0.0), w).g; if (par.y > 0.0 && n * 0.6 + m * 0.4 < par.y * 1.1) { discard; }
	float fr = potz(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.4); float bolha = smoothstep(0.62, 0.74, m) * smoothstep(0.86, 0.76, m); float pulso = 0.5 + 0.5 * sin(TIME * (2.0 + 5.0 * par.x) + par.z * 30.0);
	ALBEDO = mix(vec3(0.015, 0.045, 0.006), vec3(0.11, 0.17, 0.025), smoothstep(0.30, 0.75, n)); ROUGHNESS = 0.13; SPECULAR = 0.65; float quente = par.x * (0.35 + 0.65 * pulso) + par.w * 0.8 + par.y * 2.0;
	EMISSION = vec3(0.26, 0.72, 0.06) * (0.02 + 0.42 * fr + 0.35 * bolha + 0.45 * quente * smoothstep(0.50, 0.85, n)) + vec3(0.9, 0.55, 0.05) * smoothstep(0.75, 1.0, par.x) * pulso * 0.35;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
