shader_type spatial;
render_mode cull_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Ninfeias miúdas: abrem quando a luz da flor-lampião chega. CUSTOM0.xyz = pétala fechada, CUSTOM1.xyz = normal fechada. COR r = ao longo, g = verticilo, b = acaso, a = 1 pétala, 0 estame.
#include "res://shaders/mata_comum.gdshaderinc"
#include "res://shaders/brejo_onda.gdshaderinc"
uniform sampler2D petala_t : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float some = 110.0;
varying vec3 wp; varying float acaso; varying float ab;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; acaso = INSTANCE_CUSTOM.x; float viva = acorda(o).x; ab = smoothstep(0.15 + 0.35 * COLOR.g, 0.62 + 0.35 * COLOR.g, viva * 0.88 + 0.12 * step(0.8, acaso) + 0.18 * step(0.72, fract(acaso * 5.0))); ab = clamp(ab + 0.03 * sin(relogio * 0.8 + COLOR.b * 6.0) * ab, 0.0, 1.0);
	VERTEX = mix(CUSTOM0.xyz, VERTEX, ab) * smoothstep(some, some * 0.75, distance(o, olho)); NORMAL = nrm(mix(CUSTOM1.xyz, NORMAL, ab)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 a = aneis(o.xz); vec3 d = vec3(-a.y * (wp.y - o.y) * 0.8, a.x * 1.1, -a.z * (wp.y - o.y) * 0.8) + foge(wp, COLOR.r * 0.5); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 co = clamp(COLOR, 0.0, 1.0); vec3 t = texture(petala_t, UV).rgb; float s = co.r; vec3 ponta = acaso < 0.45 ? vec3(0.62, 0.10, 0.28) : (acaso < 0.8 ? vec3(0.78, 0.74, 0.62) : vec3(0.34, 0.16, 0.56)); vec3 bas = acaso < 0.8 ? vec3(0.86, 0.60, 0.56) : vec3(0.70, 0.56, 0.80); vec3 c = mix(bas, ponta, smoothstep(0.1, 1.0, s) * 0.85 + (co.b - 0.5) * 0.2) * mix(0.75, 1.1, t.b); c = mix(c, vec3(0.16, 0.22, 0.07) * mix(0.6, 1.2, t.b), (1.0 - ab) * step(co.g, 0.1) * 0.9); vec3 est = mix(vec3(0.85, 0.42, 0.06), vec3(1.0, 0.72, 0.20), s); c = mix(est, c, co.a);
	vec2 a = acorda(wp); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; float dentro = (1.0 - s); ALBEDO = desbota(c, max(a.x, 0.5)) * mix(0.55, 1.0, max(s, 0.3)); NORMAL = N; ROUGHNESS = 0.45; SPECULAR = 0.4; BACKLIGHT = c * 0.8 * (1.0 - t.r * 0.35);
	EMISSION = (vec3(1.0, 0.56, 0.16) * dentro * dentro * 0.55 + est * (1.0 - co.a) * 0.8 + c * t.r * 0.10) * ab * mix(0.25, 1.0, a.x) + vec3(1.0, 0.62, 0.22) * a.y * 0.5;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
