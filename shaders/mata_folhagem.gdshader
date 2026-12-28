shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Plantas do atlas. COR r = balanço, g = acaso, b = oclusão, a = 1 no caule.
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D atlas_c : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D atlas_r : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float some = 120.0; uniform float mole = 1.0; uniform float tomba = 1.0; uniform vec3 tinta : source_color = vec3(1.0); uniform float translucida = 1.0; uniform float lumes = 0.0; uniform float solta_n = 0.0;
varying vec3 wp; varying vec3 base; varying float acaso; varying float alto;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float k = smoothstep(some, some * 0.72, distance(o, olho)); VERTEX *= k * abre_clareira(o); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float e = length(MODEL_MATRIX[1].xyz); acaso = fract(INSTANCE_CUSTOM.w + COLOR.g); base = o; alto = COLOR.r;
	vec3 d = vento(wp, COLOR.r * e * 0.045 * mole) + foge(wp, COLOR.r * min(e * 0.30, 1.7) * tomba); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 t = texture(atlas_c, UV); vec3 r = texture(atlas_r, UV).rgb; float caule = step(0.5, COLOR.a); float lod = textureQueryLod(atlas_c, UV).x; float al = clamp((t.a * (1.0 + max(lod, 0.0) * 0.22) - 0.5) / max(fwidth(t.a), 0.02) + 0.5, 0.0, 1.0); al = mix(al, 1.0, caule);
	vec4 q = texture(ruido_t, base.xz * 0.013 + acaso * 0.07); vec3 c = mix(t.rgb, vec3(0.16, 0.115, 0.055), caule) * tinta; c *= mix(vec3(0.62, 0.80, 0.62), vec3(1.18, 1.02, 0.62), q.r) * mix(0.72, 1.15, acaso); c = mix(c, c.ggg * vec3(1.45, 0.95, 0.42), step(0.95, acaso) * 0.7);
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL; vec3 N2 = relevo(N, VERTEX, UV, r.xy, FRONT_FACING ? 0.9 : -0.9); N = mix(N2, N, caule); if (solta_n > 0.0) N = nrm(mix(N, NORMAL, solta_n)); vec2 a = acorda(wp); float ao = clamp(COLOR.b, 0.0, 1.0); c = desbota(c, a.x) * mix(0.30, 1.0, ao);
	ALBEDO = c; ALPHA = al; ALPHA_SCISSOR_THRESHOLD = 0.4; ALPHA_ANTIALIASING_EDGE = 0.3; ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(atlas_c, 0)); NORMAL = N; ROUGHNESS = 0.62; SPECULAR = 0.35; BACKLIGHT = c * r.b * 0.9 * translucida * (1.0 - caule) * ao; AO = ao; AO_LIGHT_AFFECT = 0.25;
	float veia = (1.0 - r.b) * step(0.3, t.a) * (1.0 - caule); float ponta = smoothstep(0.75, 1.0, alto) * lumes; EMISSION = vec3(0.10, 0.60, 0.40) * (veia * veia * 0.22 * smoothstep(0.35, 0.75, q.g) + ponta * 0.30 * smoothstep(0.55, 0.9, fract(acaso * 7.0))) * a.x * ao + vec3(1.0, 0.62, 0.22) * (t.g + 0.1) * a.y * ao * 0.9;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
