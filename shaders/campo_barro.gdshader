shader_type spatial;
// Cupinzeiro: barro vermelho endurecido. COR r = oclusão, g = boca de galeria, b = acaso, a = base onde o capim e a terra encostam.
#include "res://shaders/campo_comum.gdshaderinc"
uniform sampler2D solo_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D pedra_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D areia_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D areia_r : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = nrm(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 w = pow(abs(wn), vec3(5.0)); w /= w.x + w.y + w.z; vec2 ux = wp.zy, uy = wp.xz, uz = wp.xy; vec4 cv = clamp(COLOR, 0.0, 1.0); vec4 q = texture(ruido_t, vec2(wp.x + wp.z, wp.y) * 0.05); vec4 q2 = texture(ruido_t, wp.xz * 0.02 + wp.y * 0.013);
	vec3 a1 = texture(areia_c, ux / 3.0).rgb * w.x + texture(areia_c, uy / 3.0).rgb * w.y + texture(areia_c, uz / 3.0).rgb * w.z; vec3 rx = texture(areia_r, ux / 3.0).rgb, ry = texture(areia_r, uy / 3.0).rgb, rz = texture(areia_r, uz / 3.0).rgb; vec3 px = texture(pedra_r, ux / 5.0).rgb, py = texture(pedra_r, uy / 5.0).rgb, pz = texture(pedra_r, uz / 5.0).rgb; rx = mix(rx, px, 0.5); ry = mix(ry, py, 0.5); rz = mix(rz, pz, 0.5); float h = rx.b * w.x + ry.b * w.y + rz.b * w.z;
	vec3 n = nrm(wn + (vec3(0.0, rx.y * 2.0 - 1.0, rx.x * 2.0 - 1.0) * w.x + vec3(ry.x * 2.0 - 1.0, 0.0, ry.y * 2.0 - 1.0) * w.y + vec3(rz.x * 2.0 - 1.0, rz.y * 2.0 - 1.0, 0.0) * w.z) * 1.3);
	float l = dot(a1, vec3(0.4, 0.4, 0.2)); vec3 c = mix(vec3(0.44, 0.145, 0.052), vec3(0.70, 0.300, 0.120), q.r) * (0.55 + 1.35 * l); c = mix(c, vec3(0.60, 0.36, 0.20) * (0.5 + l), smoothstep(0.55, 0.85, q2.g) * 0.55); c = mix(c, vec3(0.17, 0.055, 0.028), smoothstep(0.55, 0.9, q.b) * 0.5); c *= mix(0.72, 1.12, cv.b); c = mix(c, texture(solo_c, wp.xz / 9.0).rgb * vec3(1.5, 1.0, 0.7), cv.a * 0.7); c = mix(c, vec3(0.020, 0.008, 0.005), cv.g);
	vec2 a = acorda(wp); ALBEDO = vico(c, a.x) * mix(0.35, 1.0, cv.r); NORMAL = nrm((VIEW_MATRIX * vec4(n, 0.0)).xyz); ROUGHNESS = 0.93; SPECULAR = 0.22; AO = cv.r * mix(0.5, 1.0, h); AO_LIGHT_AFFECT = 0.45; EMISSION = OURO * a.y * (0.5 + h) * 1.4 + OURO * cv.g * a.x * 0.35 * (0.6 + 0.4 * sin(relogio * 1.1 + wp.y));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
