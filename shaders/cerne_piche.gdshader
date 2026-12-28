shader_type spatial;
render_mode cull_disabled;
// Teias e pingos da resina do Breu: preto molhado. Quando a luz da colônia volta, derretem: afinam, cedem e somem. COR g = .5 cordão, 1 película; b = ao longo.
#include "res://shaders/cerne_comum.gdshaderinc"
uniform float some = 0.0; varying vec3 wp; varying float ac0; varying float mor;
void vertex() { ac0 = INSTANCE_CUSTOM.x; vec3 o = MODEL_MATRIX[3].xyz; if (some > 0.0) VERTEX *= smoothstep(some, some * 0.75, distance(o, olho)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec2 a = acorda(wp); mor = clamp(max(a.x * 1.25, seiva_em(wp).x * 1.5) + lume_perto(wp), 0.0, 1.0); vec3 d = vec3(0.0, -1.0, 0.0) * mor * mor * (1.6 + 2.0 * ac0) + vento(wp, 0.05) * step(0.4, COLOR.g); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 q = texture(ruido_t, wp.xy * 0.13 + wp.z * 0.09), q2 = texture(ruido_t, wp.zy * 0.41 + wp.x * 0.2); float pel = smoothstep(0.8, 0.95, COLOR.g); if (q2.r * 0.6 + q.g * 0.4 < mor * 1.05 - 0.02) discard; if (pel > 0.5 && q.r * 0.6 + q2.b * 0.4 < 0.47) discard;
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL; N = nrm(N + (q2.rgb - 0.5) * 0.35); float bo = smoothstep(0.10, 0.0, q2.r * 0.6 + q.g * 0.4 - mor * 1.05) * step(0.02, mor); EMISSION = (breu_brilho(N, VIEW, wp, q2.r) * 1.6 + BRASA * bo * 2.0) * (1.0 - 0.8 * breu); ALBEDO = vec3(0.012, 0.012, 0.015); NORMAL = N; ROUGHNESS = 0.36; SPECULAR = 0.0;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
