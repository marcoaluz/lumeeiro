shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "terras_fx.gdshaderinc"
// A luz do ferrão do Breu: um quadro esticado de `de` até `ate`, virado para quem olha. par = (largura, força, 0, tipo: 0 o tiro, 1 a mira que avisa)
instance uniform vec4 de = vec4(0.0); instance uniform vec4 ate = vec4(0.0, 0.0, 1.0, 0.0); instance uniform vec4 par = vec4(1.0, 0.0, 0.0, 0.0);
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
varying flat float v_l;
void vertex() {
	vec3 e = ate.xyz - de.xyz; v_l = max(length(e), 0.01); vec3 d = e / v_l; vec3 p = de.xyz + e * (VERTEX.y + 0.5); vec3 s = nrm(cross(d, p - CAMERA_POSITION_WORLD) + vec3(0.00001));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + s * VERTEX.x * par.x, 1.0);
}
void fragment() {
	float y = (1.0 - UV.y) * v_l, r = abs(UV.x - 0.5) * 2.0; vec3 c; float f;
	if (par.w < 0.5) {
		float n = texture(ruido, vec2(y * 0.05 - TIME * 5.0, UV.x * 0.4)).r, m = texture(ruido, vec2(y * 0.16 - TIME * 8.0, UV.x)).g; float w = 0.20 * (0.7 + 0.6 * m);
		f = smoothstep(w, w * 0.3, r) * 7.0 + exp(-r * r * 14.0) * (1.0 + 1.6 * n) + potz(max(1.0 - r, 0.0), 3.0) * 0.5 * m; float volta = abs(r - (0.34 + 0.18 * sin(y * 1.3 - TIME * 40.0))); f += smoothstep(0.06, 0.0, volta) * 1.2;
		f *= smoothstep(1.0, 0.75, r); c = mix(vec3(1.0, 0.045, 0.10), vec3(1.0, 0.86, 0.80), clamp(smoothstep(w * 1.5, 0.0, r), 0.0, 1.0));
	} else { // fio fino que corre para o alvo; quando trava, engrossa e pisca
		float corre = smoothstep(0.55, 1.0, fract(y * 0.10 - TIME * 3.5)); f = smoothstep(0.24, 0.0, r) * (0.55 + 1.4 * corre) + exp(-r * r * 9.0) * 0.22; f *= 1.0 + 1.6 * step(0.9, par.y) * (0.5 + 0.5 * sin(TIME * 70.0)); c = vec3(1.0, 0.07, 0.10);
	}
	ALBEDO = c * f * par.y * smoothstep(0.0, 0.6, y);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
