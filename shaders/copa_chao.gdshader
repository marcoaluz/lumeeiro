shader_type spatial;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Chão das ilhas de folhagem: musgo, casca podre e folhiço por baixo das folhas. Some dentro das nuvens. Splat: R musgo, G folhiço, B oclusão, A beira.
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D splat_t : repeat_disable, filter_linear_mipmap;
uniform sampler2D solo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D solo_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D podre_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D podre_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 mae_pos = vec3(0.0); uniform float mae = 0.0; uniform float mae_r = 0.0;
varying vec3 wp;
vec2 uvs(vec2 p) { return (p * 2.0 + 544.5) / 1088.0; }
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float saia = VERTEX.y; wp.y = altura_chao(wp.xz); float d = distance(wp, olho); float k = smoothstep(26.0, 12.0, d);
	if (k > 0.0) { float s = textureLod(splat_t, uvs(wp.xz), 0.0).r; wp.y += k * mix((textureLod(solo_r, wp.xz / 9.0, 2.0).b - 0.45) * 0.36, (textureLod(musgo_r, wp.xz / 5.0, 3.0).b - 0.4) * 0.42, s); } wp.y += saia; VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	if (wp.y < -8.0) discard;
	vec2 p = wp.xz; vec4 s = texture(splat_t, uvs(p)); vec4 q = texture(ruido_t, p / 97.0); vec4 q2 = texture(ruido_t, p / 23.0); float d = distance(wp, olho); vec3 sc = texture(solo_c, p / 9.0).rgb, sr = texture(solo_r, p / 9.0).rgb, mc = texture(musgo_c, p / 5.0).rgb, mr = texture(musgo_r, p / 5.0).rgb, pc = texture(podre_c, p / 7.0).rgb, pr = texture(podre_r, p / 7.0).rgb;
	float wm = smoothstep(-0.16, 0.16, s.r - 0.5 + (mr.b - sr.b) * 0.42 + (q2.a - 0.5) * 0.35), wp2 = smoothstep(0.42, 0.62, q2.r + s.a * 0.3) * (1.0 - wm); vec3 c = mix(mix(sc * vec3(0.72, 0.76, 0.80), pc * 0.8, wp2), mc * mix(vec3(0.42, 0.72, 0.62), vec3(0.80, 0.95, 0.62), q2.g), wm); vec3 r = mix(mix(sr, pr, wp2), mr, wm); c *= mix(0.62, 1.12, q.a) * mix(0.75, 1.1, q2.b);
	float e = 1.0; vec3 n = nrm(vec3(altura_chao(p - vec2(e, 0.0)) - altura_chao(p + vec2(e, 0.0)), 2.0 * e, altura_chao(p - vec2(0.0, e)) - altura_chao(p + vec2(0.0, e)))); vec2 xy = (r.xy * 2.0 - 1.0) * 1.15; n = nrm(n + vec3(xy.x, 0.0, xy.y));
	vec2 a = acorda(wp); float cav = smoothstep(0.05, 0.6, r.b); float luzinha = quad(smoothstep(0.55, 0.95, mr.b)) * wm * smoothstep(0.35, 0.8, q2.a); c = desbota(c, max(a.x, mae)) * mix(0.35, 1.0, s.b); float dm = distance(p, mae_pos.xz); float ond = exp(-quad((dm - mae_r) / 9.0)) * mae;
	EMISSION = vec3(0.25, 0.55, 0.75) * luzinha * 0.16 * cav * a.x + vec3(1.0, 0.62, 0.22) * (0.25 + mc.g * wm) * (0.55 * a.y + ond * 1.3 + mae * 0.10 * luzinha * 6.0); ALBEDO = c; ROUGHNESS = mix(0.86, 0.80, wm) - 0.10 * (1.0 - r.b) * (1.0 - wm); SPECULAR = 0.35; AO = s.b * mix(0.45, 1.0, cav); AO_LIGHT_AFFECT = 0.35; NORMAL = nrm((VIEW_MATRIX * vec4(n, 0.0)).xyz); BACKLIGHT = c * wm * 0.35;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
