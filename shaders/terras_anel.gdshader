shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_schlick_ggx;
#include "terras_fx.gdshaderinc"
// Ondas que se abrem na superfície. INSTANCE_CUSTOM = (tempo 0..1, forma: 0 água, 1 rachadura elétrica, 2 poeira; semente; força)
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; varying flat vec4 v_c;
void vertex() { v_c = INSTANCE_CUSTOM; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p), a = atan(p.y, p.x), t = v_c.x, f = v_c.w; float n = texture(ruido, vec2(a * 0.477 + v_c.z, r * 0.4 - t * 0.2)).g; vec2 rd = p / max(r, 0.001); float fora = smoothstep(1.0, 0.92, r);
	if (v_c.y < 0.5) {
		float R = 0.10 + 0.86 * (1.0 - potz(1.0 - t, 1.8)); float x = (r - R) + (n - 0.5) * 0.05; float env = smoothstep(0.03, 0.0, x) * smoothstep(-0.55, -0.02, x); float w = 42.0; float on = sin(x * w) * env; float de = cos(x * w) * env; float esp = smoothstep(0.045, 0.0, abs(x)) * (0.45 + 0.9 * n) + 0.35 * smoothstep(0.55, 0.9, n) * env; float some = potz(1.0 - t, 1.2) * f;
		vec3 mn = nrm(vec3(-rd.x * de * 0.9 * some, 1.0, -rd.y * de * 0.9 * some)); NORMAL = nrm((VIEW_MATRIX * vec4(mn, 0.0)).xyz); float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); esp = clamp(esp * some * 1.2, 0.0, 1.0); ALBEDO = mix(vec3(0.02, 0.07, 0.07), vec3(0.85, 0.94, 0.94), esp); ROUGHNESS = mix(0.05, 0.6, esp); SPECULAR = 0.7; EMISSION = vec3(0.13, 0.30, 0.30) * (abs(on) * 0.5 * some * (0.3 + potz(1.0 - c, 2.0)) + esp * 0.35); ALPHA = clamp((env * (0.30 + 0.30 * abs(on)) * some + esp * 0.75) * fora, 0.0, 1.0);
	} else if (v_c.y < 1.5) {
		float z = 0.0; for (int i = 0; i < 2; i++) { float fi = float(i); vec2 q = p * (1.6 + fi * 1.7) + v_c.z * 7.0 + fi * 3.0; float m = abs(texture(ruido, q * 0.33).r - 0.5) + abs(texture(ruido, q * 0.9 + floor(TIME * 18.0) * 0.13).g - 0.5) * 0.12; z += smoothstep(0.030, 0.0, m) * (1.0 - fi * 0.4); }
		float x = r - t * 1.05; float some = potz(1.0 - t, 1.4) * f; float al = z * smoothstep(1.0, 0.1, r) * some + smoothstep(0.05, 0.0, abs(x)) * some * 0.8 + 0.5 * exp(-r * r * 9.0) * some; ALBEDO = vec3(0.0); ROUGHNESS = 1.0; SPECULAR = 0.0; EMISSION = mix(vec3(0.45, 0.42, 1.0), vec3(1.0, 1.0, 1.0), clamp(al * 0.5, 0.0, 1.0)) * al * 4.0; ALPHA = clamp(al * 1.2, 0.0, 1.0) * fora;
	} else {
		float R = 0.15 + 0.8 * (1.0 - potz(1.0 - t, 2.4)); float x = abs(r - R - (n - 0.5) * 0.14); float al = smoothstep(0.22, 0.0, x) * potz(1.0 - t, 1.3) * f; ALBEDO = vec3(0.42, 0.34, 0.24); ROUGHNESS = 1.0; SPECULAR = 0.0; EMISSION = ALBEDO * 0.08; ALPHA = clamp(al * (0.4 + 0.8 * n), 0.0, 1.0) * fora;
	}
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.05, 1.0); ALPHA = clamp(ALPHA, 0.0, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
