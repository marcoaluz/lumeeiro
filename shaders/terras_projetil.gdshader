shader_type spatial;
render_mode shadows_disabled, specular_schlick_ggx;
#include "terras_fx.gdshaderinc"
// INSTANCE_CUSTOM = (forma: 0 jato d'água, 1 novelo de teia, 2 ferrão; semente; 0; 0). Frente = -Z
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; varying flat vec4 v_c; varying vec3 v_p;
void vertex() {
	v_c = INSTANCE_CUSTOM; v_p = VERTEX; float t = TIME * 3.0 + v_c.y * 40.0;
	if (v_c.x < 0.5) { VERTEX += NORMAL * (0.10 * sin(t * 2.4 + VERTEX.z * 4.0) * cos(t * 1.7 + VERTEX.x * 5.0) + 0.05 * sin(t * 5.0 + VERTEX.y * 9.0)); float z = VERTEX.z; VERTEX.z *= 1.0 + 1.3 * smoothstep(-0.3, 1.0, z); VERTEX.xy *= 1.0 - 0.82 * smoothstep(0.0, 1.05, z); VERTEX.xy *= 1.0 + 0.18 * sin(z * 9.0 - t * 4.0) * smoothstep(0.0, 0.6, z); }
	else if (v_c.x < 1.5) { float a = TIME * 7.0 + v_c.y * 30.0; float c = cos(a), s = sin(a); v_p = VERTEX; VERTEX += NORMAL * 0.05 * sin(VERTEX.x * 8.0 + VERTEX.y * 5.0); VERTEX.yz = mat2(vec2(c, s), vec2(-s, c)) * VERTEX.yz; NORMAL.yz = mat2(vec2(c, s), vec2(-s, c)) * NORMAL.yz; }
	else { float z = VERTEX.z; float perfil = mix(0.30, 0.02, smoothstep(0.35, -1.0, z)) + 0.07 * smoothstep(0.55, 0.95, z); VERTEX.xy *= perfil * (1.0 + 0.16 * step(0.0, sin(z * 26.0)) * smoothstep(-0.9, -0.2, z) * smoothstep(0.5, 0.1, z)); VERTEX.z *= 1.7; }
}
void fragment() {
	vec3 n = nrm(NORMAL); float c = clamp(dot(n, VIEW), 0.0, 1.0), fr = potz(1.0 - c, 2.4);
	if (v_c.x < 0.5) { float a = texture(ruido, v_p.xy * 0.5 + vec2(0.0, v_p.z * 0.4 - TIME * 1.1) + v_c.y).g, b = texture(ruido, v_p.xz * 0.9 - TIME * 0.7 + v_c.y).b; n = nrm(n + (vec3(a, b, 0.5) - 0.5) * 1.1); float esp = smoothstep(0.56, 0.70, b) * 0.8 + smoothstep(0.2, 1.0, v_p.z) * smoothstep(0.45, 0.6, a); NORMAL = n; ALBEDO = mix(vec3(0.02, 0.13, 0.14), vec3(0.80, 0.95, 0.95), clamp(esp, 0.0, 1.0)); ROUGHNESS = mix(0.04, 0.5, clamp(esp, 0.0, 1.0)); SPECULAR = 0.8; EMISSION = vec3(0.10, 0.62, 0.62) * (0.10 + 1.25 * fr) + vec3(0.25, 0.60, 0.60) * esp * 0.35 + vec3(0.8, 1.0, 1.0) * smoothstep(0.94, 0.98, dot(n, nrm(VIEW + vec3(-0.4, 0.7, 0.3)))) * 1.4; }
	else if (v_c.x < 1.5) { vec3 q = nrm(v_p); float f = 0.0; for (int i = 0; i < 4; i++) { float fi = float(i); vec3 e = nrm(vec3(sin(fi * 2.4 + 0.6), cos(fi * 1.7), sin(fi * 3.9 + 1.0))); float k = dot(q, e); float l = potz(0.5 + 0.5 * cos(k * 34.0 + fi), 3.0) * smoothstep(0.85, 0.3, abs(k)); f = max(f, l * (0.7 + 0.3 * sorte(fi))); } NORMAL = n; ALBEDO = vec3(0.86, 0.92, 1.0) * (0.24 + 0.80 * f); ROUGHNESS = 0.7; EMISSION = vec3(0.55, 0.70, 0.95) * (0.10 + 0.45 * f + 0.7 * fr); }
	else { float pt = smoothstep(0.3, -1.0, v_p.z); ALBEDO = mix(vec3(0.10, 0.045, 0.02), vec3(0.85, 0.45, 0.08), pt); ROUGHNESS = 0.18; SPECULAR = 0.7; EMISSION = vec3(1.0, 0.52, 0.06) * (0.10 + 2.6 * potz(pt, 2.0) + 0.7 * fr); }
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.05, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
