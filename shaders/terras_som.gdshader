shader_type spatial;
render_mode unshaded, blend_mix, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
#include "terras_fx.gdshaderinc"
// Coaxo: três cascas de som. Onde cortam o chão e os troncos nasce uma linha; de lado, vê-se o ar tremer. par = (raio, força, semente, 0)
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D prof : hint_depth_texture, filter_nearest; instance uniform vec4 par = vec4(1.0, 1.0, 0.0, 0.0); instance uniform vec4 cor = vec4(0.62, 1.0, 0.25, 1.0); varying vec3 v_w;
void vertex() { v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(prof, SCREEN_UV).r, 1.0); vec3 cena = (INV_VIEW_MATRIX * vec4(q.xyz / q.w, 1.0)).xyz; vec3 c = NODE_POSITION_WORLD; float d = length(cena - c); vec3 rd = nrm(v_w - CAMERA_POSITION_WORLD); float lc = length(cena - CAMERA_POSITION_WORLD); vec3 oc = CAMERA_POSITION_WORLD - c; float b = dot(oc, rd); vec3 dn = (cena - c) / max(d, 0.001); float al = 0.0, br = 0.0;
	for (int i = 0; i < 3; i++) {
		float R = par.x * (1.0 - 0.17 * float(i)); if (R < 0.2) { continue; } float f = 1.0 - 0.28 * float(i); float an = atan(dn.z, dn.x); float n = texture(ruido, vec2(an * 0.477 + par.z, R * 0.02 + float(i) * 0.3)).b; float larg = 0.16 + R * 0.016; float x = abs(d - R + sin(an * 40.0 + float(i) * 2.0) * larg * 0.35); float l = smoothstep(larg, 0.0, x) * (0.55 + 0.7 * n); al += l * f; br += smoothstep(larg * 0.35, 0.0, x) * f; al += 0.05 * f * smoothstep(-larg * 6.0, 0.0, d - R) * step(d, R);
		float k = dot(oc, oc) - R * R, h = b * b - k; if (h > 0.0) { h = sqrt(h); float t1 = -b + h, t0 = -b - h; float vis = step(0.0, t1) * step(t1, lc) + step(0.0, t0) * step(t0, lc); float p = length(oc + rd * -b) / R; vec3 pe = nrm(oc + rd * max(t0, 0.0)); float ri = 0.5 + 0.5 * sin(pe.y * 46.0 + float(i)); al += (potz(clamp(p, 0.0, 1.0), 46.0) * smoothstep(1.0, 0.985, p) * 0.50 + 0.022 * ri) * vis * f; }
	}
	vec3 co = mix(cor.rgb, vec3(0.95, 1.0, 0.80), clamp(br, 0.0, 1.0) * 0.7); ALBEDO = co * (1.0 + 1.6 * br) * cor.a; ALPHA = clamp(al * par.y, 0.0, 0.92);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
