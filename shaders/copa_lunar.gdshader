shader_type spatial;
render_mode cull_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Ipomeias-brancas: fechadas em parafuso, abrem quando a luz chega. CUSTOM0/1 = posição e normal fechadas. COR r = raio, b = acaso, a = 1 pétala.
#include "res://shaders/mata_comum.gdshaderinc"
uniform float some = 110.0; uniform float mae = 0.0;
varying vec3 wp; varying float ab; varying float acaso;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; acaso = INSTANCE_CUSTOM.x; float viva = max(acorda(o).x, mae); ab = smoothstep(0.10 + 0.45 * acaso, 0.55 + 0.45 * acaso, viva + 0.30 * step(0.62, acaso) + 0.75 * step(0.86, acaso)); VERTEX = mix(CUSTOM0.xyz, VERTEX, ab) * smoothstep(some, some * 0.75, distance(o, olho)); NORMAL = nrm(mix(CUSTOM1.xyz, NORMAL, ab)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 d = vento(wp, COLOR.r * 0.10) + foge(wp, COLOR.r * 0.5); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	float s = clamp(COLOR.r, 0.0, 1.0); float est = smoothstep(0.10, 0.02, abs(UV.x - 0.5)) * smoothstep(0.25, 0.5, s) * smoothstep(1.02, 0.7, s); float fio = 0.5 + 0.5 * sin(UV.x * 150.0); vec3 c = mix(vec3(0.62, 0.70, 0.66), vec3(0.86, 0.88, 0.92), smoothstep(0.2, 0.7, s)) * (0.90 + 0.10 * fio); c = mix(c, vec3(0.50, 0.66, 0.42), est * 0.55); c = mix(vec3(0.42, 0.50, 0.34) * (0.8 + 0.2 * fio), c, max(ab, 0.15)); c = mix(vec3(0.95, 0.80, 0.42), c, COLOR.a); vec2 a = acorda(wp); float gar = smoothstep(0.50, 0.15, s) * COLOR.a;
	ALBEDO = c * mix(0.42, 0.66, s); NORMAL = FRONT_FACING ? NORMAL : -NORMAL; ROUGHNESS = 0.55; SPECULAR = 0.3; BACKLIGHT = c * 0.75; EMISSION = (vec3(0.55, 0.68, 1.0) * 0.10 * smoothstep(0.3, 1.0, s) + vec3(1.0, 0.72, 0.32) * gar * 0.55 + vec3(1.0, 0.7, 0.3) * (1.0 - COLOR.a) * 0.6) * ab * mix(0.45, 1.0, a.x) + vec3(1.0, 0.62, 0.22) * (a.y * 0.6 + mae * 0.10);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
