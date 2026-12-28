shader_type spatial;
// Chão do campo: relva trançada, palha e terra clara; de longe as rajadas de vento correm por cima.
#include "res://shaders/campo_comum.gdshaderinc"
uniform sampler2D splat_t : repeat_disable, filter_linear_mipmap;
uniform sampler2D relva_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relva_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D solo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D solo_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D areia_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D areia_r : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp;
vec2 uvs(vec2 p) { return (p * 2.0 + 544.5) / 1088.0; }
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float saia = VERTEX.y; wp.y = altura_chao(wp.xz); float d = distance(wp, olho); float k = smoothstep(26.0, 12.0, d);
	if (k > 0.0) { vec4 s = textureLod(splat_t, uvs(wp.xz), 0.0); wp.y += k * mix((textureLod(relva_r, wp.xz / 8.0, 3.0).b - 0.4) * 0.40, (textureLod(solo_r, wp.xz / 9.0, 2.0).b - 0.45) * 0.42, s.g); }
	wp.y += saia; VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; NORMAL = vec3(0.0, 1.0, 0.0);
}
void le(sampler2D c, sampler2D r, vec2 uv, float n, out vec3 cor, out vec3 rel) {
	float l = n * 8.0; float f = fract(l); vec2 a = sin(vec2(3.0, 7.0) * floor(l)), b = sin(vec2(3.0, 7.0) * (floor(l) + 1.0)); vec2 dx = dFdx(uv), dy = dFdy(uv);
	f = smoothstep(0.2, 0.8, f); cor = mix(textureGrad(c, uv + a, dx, dy).rgb, textureGrad(c, uv + b, dx, dy).rgb, f); rel = mix(textureGrad(r, uv + a, dx, dy).rgb, textureGrad(r, uv + b, dx, dy).rgb, f);
}
void fragment() {
	vec2 p = wp.xz; vec4 s = texture(splat_t, uvs(p)); vec4 q = texture(ruido_t, p / 97.0); vec4 q2 = texture(ruido_t, p / 23.0); float d = distance(wp, olho); float longe = smoothstep(30.0, 110.0, d);
	vec3 rc, rr, sc, sr, ac, ar; le(relva_c, relva_r, p / 8.0, q.r, rc, rr); le(solo_c, solo_r, p / 9.0, q.g, sc, sr); le(areia_c, areia_r, p / 3.5, q.b, ac, ar);
	float wt = smoothstep(-0.14, 0.14, s.g - 0.5 + (sr.b - rr.b) * 0.45 + (q2.a - 0.5) * 0.35); float wa = smoothstep(-0.12, 0.12, q2.r - 0.45 + (ar.b - sr.b) * 0.5);
	vec3 barro = mix(sc * vec3(1.75, 1.18, 0.78), ac * vec3(1.05, 0.72, 0.46), wa); float g = dot(rc, vec3(0.3, 0.5, 0.2)); vec3 palha = mix(rc, g * vec3(1.30, 1.10, 0.45), 0.5); vec3 viva = mix(rc, g * vec3(0.62, 1.25, 0.22), 0.6);
	vec3 r = mix(palha, viva, smoothstep(0.2, 0.8, s.r + (q2.g - 0.5) * 0.5)); vec3 prado = mix(vec3(0.250, 0.230, 0.065), vec3(0.105, 0.200, 0.030), smoothstep(0.15, 0.85, s.r + (q.b - 0.5) * 0.4)); r = mix(r, prado * mix(0.75, 1.25, q2.b), longe * 0.75);
	vec3 c = mix(r, barro, wt); vec3 rel = mix(rr, mix(sr, ar, wa), wt); c *= mix(0.62, 1.02, q.a) * mix(0.80, 1.08, q2.b); float vt = rajada(p); c *= 1.0 + (vt - 0.4) * 0.30 * longe * (1.0 - wt);
	float e = 1.0; vec3 n = nrm(vec3(altura_chao(p - vec2(e, 0.0)) - altura_chao(p + vec2(e, 0.0)), 2.0 * e, altura_chao(p - vec2(0.0, e)) - altura_chao(p + vec2(0.0, e)))); vec2 xy = (rel.xy * 2.0 - 1.0) * mix(1.0, 0.35, smoothstep(8.0, 45.0, d)); n = nrm(n + vec3(xy.x, 0.0, xy.y));
	vec2 a = acorda(wp); float cav = smoothstep(0.02, 0.55, rel.b); c = vico(c, a.x) * mix(0.50, 1.0, s.b); float fio = 1.0 - abs(texture(ruido_t, p / 31.0 + q2.rg * 0.05).r - 0.5) * 2.0; fio = potz(fio, 34.0); float pulso = 0.5 + 0.5 * sin(relogio * 1.5 - (distance(p, heroi.xz)) * 0.10 + q.r * 9.0);
	EMISSION = OURO * (0.55 + 1.6 * rel.b * rel.b + fio * 2.0) * a.y * 0.85 + OURO * fio * pulso * a.x * 0.10 * cav;
	ALBEDO = c; ROUGHNESS = mix(0.80, 0.93, wt); SPECULAR = 0.30; AO = mix(0.45, 1.0, s.b) * mix(0.55, 1.0, cav); AO_LIGHT_AFFECT = 0.35; NORMAL = nrm((VIEW_MATRIX * vec4(n, 0.0)).xyz); BACKLIGHT = vec3(0.80, 0.92, 0.26) * (1.0 - wt) * mix(0.35, 0.75, longe) * cav;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
