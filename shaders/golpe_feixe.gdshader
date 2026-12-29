shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "terras_fx.gdshaderinc"
// O raio de sol e os trovões dos golpes especiais: um quadro esticado de `de` até `ate`, virado para quem olha. par = (largura, força, idade 0..1, tipo: 0 raio de sol, 1 trovão)
instance uniform vec4 de = vec4(0.0); instance uniform vec4 ate = vec4(0.0, 0.0, 1.0, 0.0); instance uniform vec4 par = vec4(1.0, 0.0, 0.0, 0.0);
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
varying flat float v_l;
void vertex() {
	vec3 e = ate.xyz - de.xyz; v_l = max(length(e), 0.01); vec3 d = e / v_l; vec3 p = de.xyz + e * (VERTEX.y + 0.5); vec3 s = nrm(cross(d, p - CAMERA_POSITION_WORLD) + vec3(0.00001));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + s * VERTEX.x * par.x, 1.0);
}
float fio(float y, float s) { return serra(y * 0.22, s) * 1.0 + serra(y * 0.63, s + 3.0) * 0.55 + serra(y * 1.7, s + 7.0) * 0.24; }
void fragment() {
	float esc = par.w > 0.5 ? max(1.0, 3.6 / max(par.x, 0.01)) : 1.0; float larg = par.x * esc, comp = v_l * esc; float y = (1.0 - UV.y) * comp, x = (UV.x - 0.5) * larg, k = 1.0 - UV.y; vec3 c; float f; float s = de.w;
	if (par.w < 0.5) {
		float n = texture(ruido, vec2(y * 0.045 - TIME * 2.6, UV.x * 0.5 + s)).r, m = texture(ruido, vec2(y * 0.11 - TIME * 4.3, UV.x * 0.8 + s * 2.0)).g; float r = abs(UV.x - 0.5) * 2.0; float nasce = smoothstep(0.0, 1.4, y);
		float w = 0.17 * (0.85 + 0.3 * m) * (0.35 + 0.65 * nasce); f = smoothstep(w, w * 0.35, r) * 5.5 + exp(-r * r * 22.0) * (0.7 + 1.0 * n) + potz(1.0 - r, 3.0) * 0.35 * m;
		float volta = abs(r - (0.30 + 0.16 * sin(y * 1.9 - TIME * 26.0))); f += smoothstep(0.045, 0.0, volta) * 0.9 * nasce; // o fio que dá voltas no feixe
		f *= smoothstep(1.0, 0.8, r); c = mix(vec3(1.0, 0.42, 0.08), vec3(1.0, 0.93, 0.72), clamp(smoothstep(w * 1.6, 0.0, r) + 0.12 * n, 0.0, 1.0));
	} else {
		float q = floor(TIME * 22.0) * 1.7 + s * 31.0; float solta = min(1.0, min(y, comp - y) * 0.6); float amp = min(1.0, larg * 0.16); float cx = fio(y, q) * solta * amp; float d = abs(x - cx); float w = 0.025 * larg;
		f = smoothstep(w, 0.0, d) * 6.0 + exp(-d * 5.5) * 1.1 + exp(-d * 2.4) * 0.16;
		for (int i = 0; i < 4; i++) { float fi = float(i); float y0 = comp * (0.12 + 0.7 * sorte(q + fi * 3.7)); float L = comp * (0.12 + 0.2 * sorte(q + fi * 5.1)); float t = (y - y0) / L; if (t > 0.0 && t < 1.0) { float l = sorte(q + fi * 9.3) < 0.5 ? -1.0 : 1.0; float gx = fio(y0, q) * amp + l * (y - y0) * 0.42 + serra(y * 1.4, q + fi * 13.0) * 0.3 * min(t * 5.0, 1.0); float db = abs(x - gx); f += (smoothstep(w * 0.7 * (1.0 - t) + 0.01, 0.0, db) * 2.6 + exp(-db * 8.0) * 0.35) * (1.0 - t); } }
		float borda = smoothstep(0.5, 0.18, abs(UV.x - 0.5)) * smoothstep(0.0, min(larg * 0.22, comp * 0.25), min(y, comp - y)); f *= borda * borda * potz(1.0 - par.z, 1.4) * (0.75 + 0.25 * sorte(q + 0.3)); c = mix(vec3(0.34, 0.52, 1.0), vec3(1.0), clamp(f * 0.2, 0.0, 1.0));
	}
	ALBEDO = c * f * par.y * smoothstep(0.0, 0.02, k + 0.01);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
