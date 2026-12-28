shader_type spatial;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Ilhas do Brejo: lodo encharcado que brilha na margem, húmus e musgo no alto. Splat: R musgo, G lodo, B oclusão, A folhiço.
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D splat_t : repeat_disable, filter_linear_mipmap;
uniform sampler2D solo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D solo_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lodo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lodo_r : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp;
vec2 uvs(vec2 p) { return (p * 2.0 + 544.5) / 1088.0; }
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float saia = VERTEX.y; wp.y = altura_chao(wp.xz); float d = distance(wp, olho);
	float k = smoothstep(26.0, 12.0, d) * smoothstep(0.15, 0.9, wp.y); if (k > 0.0) { vec4 s = textureLod(splat_t, uvs(wp.xz), 0.0); wp.y += k * ((textureLod(solo_r, wp.xz / 9.0, 2.0).b - 0.45) * 0.36 * (1.0 - s.r) * (1.0 - s.g * 0.6) + (textureLod(musgo_r, wp.xz / 5.0, 3.0).b - 0.4) * 0.42 * s.r); }
	wp.y += saia; VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; NORMAL = vec3(0.0, 1.0, 0.0);
}
void le(sampler2D c, sampler2D r, vec2 uv, float n, out vec3 cor, out vec3 rel) { // duas leituras deslocadas por um ruído lento: some a repetição
	float l = n * 8.0; float f = fract(l); vec2 a = sin(vec2(3.0, 7.0) * floor(l)), b = sin(vec2(3.0, 7.0) * (floor(l) + 1.0)); vec2 dx = dFdx(uv), dy = dFdy(uv);
	f = smoothstep(0.2, 0.8, f); cor = mix(textureGrad(c, uv + a, dx, dy).rgb, textureGrad(c, uv + b, dx, dy).rgb, f); rel = mix(textureGrad(r, uv + a, dx, dy).rgb, textureGrad(r, uv + b, dx, dy).rgb, f);
}
void fragment() {
	vec2 p = wp.xz; vec4 s = texture(splat_t, uvs(p)); vec4 q = texture(ruido_t, p / 97.0); vec4 q2 = texture(ruido_t, p / 23.0); float d = distance(wp, olho); vec3 sc, sr, mc, mr, lc, lr; le(solo_c, solo_r, p / 9.0, q.r, sc, sr); le(musgo_c, musgo_r, p / 5.0, q.g, mc, mr); le(lodo_c, lodo_r, p / 10.0, q.b, lc, lr);
	float wm = smoothstep(-0.16, 0.16, s.r - 0.5 + (mr.b - sr.b) * 0.42 + (q2.a - 0.5) * 0.35), wl = smoothstep(-0.14, 0.14, s.g - 0.45 + (lr.b - sr.b) * 0.4 + (q2.r - 0.5) * 0.4) * (1.0 - wm); vec3 c = mix(mix(sc * vec3(0.80, 0.82, 0.76), lc * 1.25, wl), mc * mix(vec3(0.54, 0.78, 0.48), vec3(0.98, 0.98, 0.52), q2.g), wm); vec3 r = mix(mix(sr, lr, wl), mr, wm);
	c *= mix(0.62, 1.12, q.a) * mix(0.75, 1.1, q2.b); float e = 1.0; vec3 n = nrm(vec3(altura_chao(p - vec2(e, 0.0)) - altura_chao(p + vec2(e, 0.0)), 2.0 * e, altura_chao(p - vec2(0.0, e)) - altura_chao(p + vec2(0.0, e))));
	// encharcado: perto da linha d'água e nos fundos do lodo a superfície vira espelho escuro
	float perto_agua = smoothstep(1.5, 0.05, wp.y + (r.b - 0.5) * 0.5); float poca = smoothstep(0.52, 0.30, r.b + (q2.b - 0.5) * 0.35 - perto_agua * 0.20) * wl; float mol = clamp(max(perto_agua * (1.0 - wm * 0.6), poca), 0.0, 1.0); c *= mix(1.0, 0.48, mol);
	vec2 xy = (r.xy * 2.0 - 1.0) * mix(1.15, 0.12, poca); vec3 fino = texture(solo_r, p / 1.63).rgb; xy += (fino.xy * 2.0 - 1.0) * 0.45 * smoothstep(14.0, 3.0, d) * (1.0 - wm) * (1.0 - mol); n = nrm(n + vec3(xy.x, 0.0, xy.y));
	vec2 a = acorda(wp); float cav = smoothstep(0.05, 0.6, r.b); c = desbota(c, a.x) * mix(0.45, 1.0, s.b); float fio = 1.0 - abs(texture(ruido_t, p / 31.0 + q2.rg * 0.05).r - 0.5) * 2.0; fio = potz(fio, 34.0) * (1.0 - wm * 0.7); float luzinha = potz(smoothstep(0.55, 0.95, mr.b), 2.0) * wm * smoothstep(0.35, 0.8, q2.a);
	EMISSION = (vec3(0.16, 0.60, 0.26) * (luzinha * 0.16 + fio * 0.30 * (0.55 + 0.45 * sin(relogio * 1.3 + q.r * 9.0))) * cav + vec3(0.02, 0.06, 0.03) * wm * mc.g) * a.x + vec3(1.0, 0.62, 0.22) * (0.25 + mc.g * wm + fio * 3.0) * 0.55 * a.y;
	ALBEDO = c; ROUGHNESS = mix(mix(mix(0.86, 0.62, wl), 0.82, wm) - 0.12 * (1.0 - r.b) * (1.0 - wm), 0.27, mol); SPECULAR = mix(0.35, 0.42, mol); AO = mix(0.35, 1.0, s.b) * mix(0.45, 1.0, max(cav, poca)); AO_LIGHT_AFFECT = 0.35; NORMAL = nrm((VIEW_MATRIX * vec4(n, 0.0)).xyz); BACKLIGHT = c * wm * 0.35;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
