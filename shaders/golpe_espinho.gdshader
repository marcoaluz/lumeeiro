shader_type spatial;
render_mode specular_schlick_ggx;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN
// Os espinhos do abalo: casca verde-escura com seiva acesa por dentro. INSTANCE_CUSTOM = (quanto brilha, semente, 0, 0)
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; varying vec3 v_p; varying flat vec4 v_c;
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); }
void vertex() { v_p = VERTEX; v_c = INSTANCE_CUSTOM; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float a = atan(v_p.x, v_p.z) * 0.159; float n = texture(ruido, vec2(a * 2.0 + v_c.y, v_p.y * 0.45 + v_c.y * 3.0)).r, m = texture(ruido, vec2(a * 5.0, v_p.y * 1.6 + v_c.y)).g; float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float ponta = smoothstep(0.35, 1.0, v_p.y);
	ALBEDO = mix(vec3(0.030, 0.055, 0.022), vec3(0.42, 0.33, 0.17), ponta * 0.85) * (0.55 + 0.9 * m); ROUGHNESS = mix(0.62, 0.30, ponta); SPECULAR = 0.5; METALLIC = 0.15;
	float veio = smoothstep(0.055, 0.0, abs(n - 0.5)); EMISSION = vec3(1.0, 0.42, 0.06) * veio * v_c.x * 2.6 * (1.0 - 0.6 * ponta) + vec3(0.35, 0.75, 0.30) * potz(1.0 - c, 3.0) * (0.05 + 0.35 * v_c.x);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
