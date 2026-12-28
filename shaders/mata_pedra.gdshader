shader_type spatial;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D pedra_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D pedra_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D liquen_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = nrm(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 w = pow(abs(wn), vec3(5.0)); w /= w.x + w.y + w.z; vec2 ux = wp.zy / 6.0, uy = wp.xz / 6.0, uz = wp.xy / 6.0; vec3 q = texture(ruido_t, wp.xz * 0.05 + wp.y * 0.03).rgb;
	vec3 c = texture(pedra_c, ux).rgb * w.x + texture(pedra_c, uy).rgb * w.y + texture(pedra_c, uz).rgb * w.z; vec3 rx = texture(pedra_r, ux).rgb, ry = texture(pedra_r, uy).rgb, rz = texture(pedra_r, uz).rgb; float h = rx.b * w.x + ry.b * w.y + rz.b * w.z;
	vec3 n = nrm(wn + (vec3(0.0, rx.y * 2.0 - 1.0, rx.x * 2.0 - 1.0) * w.x + vec3(ry.x * 2.0 - 1.0, 0.0, ry.y * 2.0 - 1.0) * w.y + vec3(rz.x * 2.0 - 1.0, rz.y * 2.0 - 1.0, 0.0) * w.z) * 1.2);
	vec4 l = texture(liquen_c, ux * 1.3) * w.x + texture(liquen_c, uy * 1.3) * w.y + texture(liquen_c, uz * 1.3) * w.z; float wl = smoothstep(0.35, 0.65, l.a) * smoothstep(0.15, 0.55, COLOR.b + (q.r - 0.45)); c = mix(c * mix(0.6, 1.0, q.g), l.rgb / max(l.a, 0.4) * 0.8, wl * 0.92);
	vec3 mr = texture(musgo_r, wp.xz / 5.0).rgb, mc = texture(musgo_c, wp.xz / 5.0).rgb; float wm = smoothstep(-0.12, 0.12, COLOR.g - 0.55 + (mr.b - 0.5) * 0.4 + (q.b - 0.5) * 0.5) * smoothstep(0.0, 0.35, wn.y); c = mix(c, mc * mix(vec3(0.55, 0.74, 0.46), vec3(1.0, 0.92, 0.52), q.r), wm); n = nrm(mix(n, nrm(wn + vec3(mr.x * 2.0 - 1.0, 0.0, mr.y * 2.0 - 1.0)), wm));
	vec2 a = acorda(wp); ALBEDO = desbota(c, a.x) * mix(0.35, 1.0, clamp(COLOR.r, 0.0, 1.0)); EMISSION = vec3(0.10, 0.55, 0.36) * wm * (mr.b * mr.b * mr.b) * 0.12 * a.x + vec3(1.0, 0.62, 0.22) * (0.1 + wm * mc.g) * a.y * 0.6;
	NORMAL = nrm((VIEW_MATRIX * vec4(n, 0.0)).xyz); ROUGHNESS = mix(0.74, 0.9, max(wm, wl)); SPECULAR = 0.4; AO = COLOR.r * mix(0.45, 1.0, h); AO_LIGHT_AFFECT = 0.35;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
