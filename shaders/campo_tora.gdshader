shader_type spatial;
render_mode cull_disabled;
// Tora seca ao sol: mesma casca da mata, desbotada em cinza quente, podre clara por dentro.
#include "res://shaders/campo_comum.gdshaderinc"
// Casca: COR r = oclusão, g = musgo, b = líquen, a = acaso. Na tora, UV2 = (distância ao buraco, 1 por dentro).
uniform sampler2D casca_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D casca_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D liquen_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D solo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
#if true
uniform sampler2D podre_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D podre_r : repeat_enable, filter_linear_mipmap_anisotropic;
#endif
uniform float seiva = 0.0;      // Árvore-Mãe: luz âmbar subindo pelos sulcos (flores acesas)
uniform float ladrilho = 9.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec4 q = texture(ruido_t, UV * 0.23 + wp.xz * 0.004); float d = distance(wp, olho); vec2 uv = UV; vec2 um = UV * ladrilho / 5.0;
#if true
	float dentro = step(0.5, UV2.y); vec4 lf = texture(ruido_t, UV * vec2(2.6, 0.35)); if (UV2.x + (lf.r - 0.45) * 1.1 < 0.0) discard;
	vec3 c = mix(texture(casca_c, uv).rgb, texture(podre_c, uv).rgb, dentro), r = mix(texture(casca_r, uv).rgb, texture(podre_r, uv).rgb, dentro);
#else
	float dentro = 0.0; vec3 c = texture(casca_c, uv).rgb, r = texture(casca_r, uv).rgb;
#endif
	float perto = smoothstep(16.0, 4.0, d); vec3 r2 = texture(casca_r, UV * 4.3 + 0.37).rgb; c *= mix(1.0, 0.62 + 0.62 * r2.b, perto * 0.7); c *= vec3(2.05, 1.72, 1.36) * mix(vec3(0.80, 0.76, 0.72), vec3(1.12, 1.08, 1.0), q.r) * mix(0.72, 1.1, COLOR.a);
	vec4 l = texture(liquen_c, um * 0.9 + 0.13); float wl = l.a * smoothstep(0.25, 0.6, COLOR.b + (q.g - 0.5) * 0.9) * smoothstep(0.25, 0.5, r.b); c = mix(c, l.rgb * 0.82, wl * 0.9);
	vec3 mc = texture(musgo_c, um).rgb, mr = texture(musgo_r, um).rgb; float wm = smoothstep(-0.13, 0.13, COLOR.g - 0.5 + (mr.b - 0.5) * 0.30 + (0.5 - r.b) * 0.28 + (q.a - 0.5) * 0.4);
	c = mix(c, mc * mix(vec3(0.55, 0.74, 0.46), vec3(1.0, 0.92, 0.52), q.b), wm); float dh = wp.y - altura_chao(wp.xz); float wt = smoothstep(0.9, 0.0, dh + (r.b - 0.5) * 0.8 + (q.g - 0.5)) * (1.0 - wm * 0.6); c = mix(c, texture(solo_c, wp.xz / 9.0).rgb, wt);
	vec2 a = acorda(wp); c = vico(c, a.x) * mix(0.35, 1.0, clamp(COLOR.r, 0.0, 1.0)); vec3 N = NORMAL; N = relevo(N, VERTEX, uv, r.xy, 1.25 * (1.0 - wm)); N = relevo(N, VERTEX, um, mr.xy, 1.0 * wm); N = relevo(N, VERTEX, UV * 4.3, r2.xy, 0.55 * perto * (1.0 - wm));
	float sulco = smoothstep(0.24, 0.04, r.b) * (1.0 - wm) * (0.35 + 0.65 * smoothstep(0.3, 0.7, r2.b)); float corre = smoothstep(0.35, 0.9, texture(ruido_t, vec2(UV.x * 0.31, UV.y * 0.12 - relogio * 0.016)).r);
	vec3 em = 0.0 * vec3(0.10, 0.55, 0.36) * (sulco * corre * 0.16 + wm * (mr.b * mr.b * mr.b) * smoothstep(0.4, 0.8, q.r) * 0.16) * a.x * (1.0 - dentro * 0.5);
	em += vec3(1.0, 0.62, 0.22) * (sulco * 1.4 + 0.10 + wm * mc.g) * a.y * 1.2;
	EMISSION = em; ALBEDO = c; NORMAL = N; ROUGHNESS = mix(0.84, 0.90, wm) - (1.0 - wl) * 0.06 * r2.b; SPECULAR = 0.32; AO = clamp(COLOR.r, 0.0, 1.0) * mix(0.35, 1.0, smoothstep(0.02, 0.6, mix(r.b, mr.b, wm))); AO_LIGHT_AFFECT = 0.4; BACKLIGHT = mc * wm * 0.3;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
