shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_schlick_ggx, world_vertex_coords;
#include "terras_fx.gdshaderinc"
// Um tubo de verdade entre `de` e `ate`: o jorro do Sapo-Boi (água) e a ventania do Teiú (ar que abre em cone). par = (raio na boca, raio na ponta, força, tipo: 0 água, 1 ar)
instance uniform vec4 de = vec4(0.0); instance uniform vec4 ate = vec4(0.0, 0.0, 1.0, 0.0); instance uniform vec4 par = vec4(0.5, 1.2, 0.0, 0.0);
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
varying float v_y; varying float v_a; varying float v_k; varying vec3 v_n;
void vertex() {
	vec3 e = ate.xyz - de.xyz; float l = max(length(e), 0.01); vec3 d = e / l; vec3 s = nrm(cross(d, abs(d.y) < 0.95 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0))); vec3 u = cross(s, d); float k = UV.y; float a = UV.x * TAU; vec3 fora = s * cos(a) + u * sin(a);
	float r = mix(par.x, par.y, par.w > 0.5 ? k : potz(k, 0.8)); float y = k * l; float o = par.w > 0.5 ? 0.10 : 0.20; r *= 1.0 + o * sin(a * 3.0 + y * 0.9 - TIME * 30.0) * k + o * 0.8 * sin(a * 5.0 - y * 1.7 + TIME * 41.0) * k; r *= mix(0.35, 1.0, par.z);
	VERTEX = de.xyz + d * y + fora * r; NORMAL = fora; v_n = fora; v_y = y; v_a = a / TAU; v_k = k;
}
void fragment() {
	vec3 vd = nrm((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float fr = 1.0 - abs(dot(vd, nrm(v_n)));
	float n = texture(ruido, vec2(v_a * 2.0, v_y * 0.045 - TIME * 3.4)).r, m = texture(ruido, vec2(v_a * 5.0 + 0.3, v_y * 0.11 - TIME * 6.1)).g; float a;
	if (par.w < 0.5) { // água: miolo azul-verde, fios de espuma, borda clara, e se desfaz em gotas na ponta
		float esp = smoothstep(0.52, 0.80, n * 0.6 + m * 0.5 + 0.18 * v_k); ALBEDO = mix(vec3(0.10, 0.30, 0.30), vec3(0.86, 0.95, 0.94), clamp(esp + fr * fr * 0.45, 0.0, 1.0)); EMISSION = ALBEDO * (0.10 + 0.30 * esp); ROUGHNESS = 0.08 + 0.5 * esp; SPECULAR = 0.7; a = mix(0.55, 0.95, max(esp, fr)) * smoothstep(0.0, 0.03, v_k) * (1.0 - smoothstep(0.80, 1.0, v_k) * (1.0 - esp) * 0.9);
	} else { // vento: riscos de poeira que se esticam no sentido do sopro
		float ri = smoothstep(0.50, 0.85, n * 0.55 + m * 0.6); ALBEDO = mix(vec3(0.70, 0.58, 0.42), vec3(1.0, 0.94, 0.82), ri); EMISSION = ALBEDO * 0.22; ROUGHNESS = 1.0; SPECULAR = 0.0; a = (0.10 + 0.62 * ri) * smoothstep(1.0, 0.55, fr) * smoothstep(0.0, 0.05, v_k) * (1.0 - smoothstep(0.70, 1.0, v_k));
	}
	ALPHA = clamp(a * smoothstep(0.0, 0.5, par.z), 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
