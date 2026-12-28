#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
#include "res://shaders/mata_comum.gdshaderinc"
// Casca do Brejo: a mesma da mata (COR r = oclusão, g = musgo, b = líquen, a = acaso) com a linha d'água: limo escorrido, preto molhado, brilho. Na tora, UV2 = (distância ao buraco, 1 por dentro).
uniform sampler2D casca_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D casca_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D liquen_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D solo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
#ifdef TORA
uniform sampler2D podre_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D podre_r : repeat_enable, filter_linear_mipmap_anisotropic;
#endif
uniform float ladrilho = 8.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec4 q = texture(ruido_t, UV * 0.23 + wp.xz * 0.004); float d = distance(wp, olho); vec2 uv = UV; vec2 um = UV * ladrilho / 5.0;
#ifdef TORA
	float dentro = step(0.5, UV2.y); vec4 lf = texture(ruido_t, UV * vec2(2.6, 0.35)); if (UV2.x + (lf.r - 0.45) * 1.1 < 0.0) discard;
	vec3 c = mix(texture(casca_c, uv).rgb, texture(podre_c, uv).rgb, dentro), r = mix(texture(casca_r, uv).rgb, texture(podre_r, uv).rgb, dentro);
#else
	float dentro = 0.0; vec3 c = texture(casca_c, uv).rgb, r = texture(casca_r, uv).rgb;
#endif
	float perto = smoothstep(16.0, 4.0, d); vec3 r2 = texture(casca_r, UV * 4.3 + 0.37).rgb; c *= mix(1.0, 0.62 + 0.62 * r2.b, perto * 0.7); c *= mix(vec3(0.74, 0.76, 0.70), vec3(1.10, 1.08, 0.98), q.r) * mix(0.72, 1.1, COLOR.a);
	vec4 l = texture(liquen_c, um * 0.9 + 0.13); float wl = l.a * smoothstep(0.25, 0.6, COLOR.b + (q.g - 0.5) * 0.9) * smoothstep(0.25, 0.5, r.b); c = mix(c, l.rgb * 0.82, wl * 0.9);
	float agua = smoothstep(2.6, 0.1, wp.y + (q.b - 0.5) * 2.2 + (r.b - 0.5) * 0.5); float limo = smoothstep(7.5, 1.0, wp.y + (q.g - 0.5) * 7.0) * (1.0 - agua * 0.55);
	vec3 mc = texture(musgo_c, um).rgb, mr = texture(musgo_r, um).rgb; float wm = smoothstep(-0.13, 0.13, COLOR.g + limo * 0.22 - agua * 0.75 - 0.5 + (mr.b - 0.5) * 0.30 + (0.5 - r.b) * 0.28 + (q.a - 0.5) * 0.4);
	c = mix(c, mc * mix(vec3(0.50, 0.74, 0.46), vec3(0.95, 0.95, 0.50), q.b), wm); vec3 lim = vec3(0.050, 0.075, 0.018) * (0.5 + 1.1 * r2.b); c = mix(c, lim, clamp(agua * 0.72 + limo * 0.28 * (1.0 - wm), 0.0, 1.0)); float dh = wp.y - altura_chao(wp.xz); float wt = smoothstep(0.9, 0.0, dh + (r.b - 0.5) * 0.8 + (q.g - 0.5)) * (1.0 - wm * 0.6) * step(-0.2, wp.y); c = mix(c, texture(solo_c, wp.xz / 9.0).rgb * 0.6, wt);
	vec2 a = acorda(wp); c = desbota(c, a.x) * mix(0.35, 1.0, clamp(COLOR.r, 0.0, 1.0)); c *= mix(1.0, 0.45, smoothstep(0.5, 0.0, wp.y)); vec3 N = NORMAL; N = relevo(N, VERTEX, uv, r.xy, 1.25 * (1.0 - wm) * (1.0 - agua * 0.45)); N = relevo(N, VERTEX, um, mr.xy, 1.0 * wm); N = relevo(N, VERTEX, UV * 4.3, r2.xy, 0.55 * perto * (1.0 - wm));
	float sulco = smoothstep(0.24, 0.04, r.b) * (1.0 - wm) * (0.35 + 0.65 * smoothstep(0.3, 0.7, r2.b)); float corre = smoothstep(0.35, 0.9, texture(ruido_t, vec2(UV.x * 0.31, UV.y * 0.12 - relogio * 0.016)).r);
	vec3 em = vec3(0.16, 0.60, 0.22) * (sulco * corre * 0.16 + wm * (mr.b * mr.b * mr.b) * smoothstep(0.4, 0.8, q.r) * 0.16) * a.x * (1.0 - dentro * 0.5); em += vec3(1.0, 0.62, 0.22) * (sulco * 1.4 + 0.10 + wm * mc.g) * a.y * 0.8;
	float molhado = clamp(agua + limo * 0.45 * (1.0 - wm), 0.0, 1.0); EMISSION = em; ALBEDO = c; NORMAL = N; ROUGHNESS = mix(mix(0.80, 0.90, wm) - (1.0 - wl) * 0.06 * r2.b, 0.30 + 0.2 * r2.b, molhado); SPECULAR = mix(0.32, 0.5, molhado); AO = clamp(COLOR.r, 0.0, 1.0) * mix(0.35, 1.0, smoothstep(0.02, 0.6, mix(r.b, mr.b, wm))); AO_LIGHT_AFFECT = 0.4; BACKLIGHT = mc * wm * 0.3;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
