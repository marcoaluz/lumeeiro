shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
#include "bicho_rig.gdshaderinc"
// Pelo em lâminas: uma por fio, presa ao osso de onde nasce. abre.w arrepia.
uniform sampler2D racha_tex : filter_linear_mipmap, repeat_enable; uniform vec3 contorno : source_color = vec3(0.26, 0.34, 0.37); uniform float proprio = 0.06; uniform float comprimento = 0.12;
varying vec3 v_p; varying vec3 v_c; varying float v_h;
void vertex() { v_p = VERTEX; v_h = UV.x; v_c = lin(COLOR.rgb); vec3 p = VERTEX + NORMAL * comprimento * abre.w * UV.x; mat3 r = posa(p, CUSTOM0, CUSTOM1, CUSTOM2, TIME); p += vec3(sin(TIME * 9.0 + UV.y * 40.0), cos(TIME * 8.0 + UV.y * 60.0), 0.0) * 0.006 * UV.x; VERTEX = p; NORMAL = r * NORMAL; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float som = 1.0; if (luz.z > 0.25) { som = texture(racha_tex, v_p.xz * 0.9 + v_p.y).g - (luz.z - 0.3) * 1.15; if (som < 0.0) { discard; } }
	float h = clamp(v_h, 0.0, 1.0); vec3 n = nrm(NORMAL); if (dot(n, VIEW) < 0.0) { n = nrm(n - 1.6 * dot(n, VIEW) * VIEW); } float c = clamp(dot(n, VIEW), 0.0, 1.0), fr = potz(1.0 - c, 2.2); vec3 b = v_c * (0.38 + 0.80 * h) * (0.8 + 0.4 * UV.y);
	NORMAL = n; ALBEDO = b; ROUGHNESS = 0.62; SPECULAR = 0.35; AO = clamp(mix(COLOR.a, 1.0, h * 0.6) * (0.55 + 0.45 * h), 0.0, 1.0); AO_LIGHT_AFFECT = 0.5; BACKLIGHT = b * 0.75;
	EMISSION = b * (vec3(0.09, 0.14, 0.16) * (0.35 + 1.3 * fr) + proprio) + contorno * 0.22 * fr * h * (1.0 - luz.z) + vec3(1.0, 0.30, 0.05) * luz.x * h * fr * 0.8 + vec3(1.0, 0.06, 0.03) * luz.w * fr * h * 0.30 + vec3(1.0, 0.85, 0.62) * luz.y * (0.15 + 0.8 * h) + vec3(1.0, 0.45, 0.12) * smoothstep(0.09, 0.0, som) * 3.0;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
