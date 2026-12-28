shader_type spatial;
render_mode shadows_disabled, specular_schlick_ggx;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// INSTANCE_CUSTOM = (forma: 0 brasa, 1 gosma, 2 farpa; semente; 0; 0)
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; varying flat vec4 v_c; varying vec3 v_p;
void vertex() { v_c = INSTANCE_CUSTOM; v_p = VERTEX; float t = TIME * 3.0 + v_c.y * 40.0; if (v_c.x < 0.5) { VERTEX += NORMAL * 0.10 * sin(t + VERTEX.x * 6.0) * cos(t * 1.3 + VERTEX.y * 7.0); VERTEX.z *= 1.0 + 0.45 * smoothstep(-0.2, 1.0, VERTEX.z); VERTEX.xy *= 1.0 - 0.45 * smoothstep(0.1, 1.2, VERTEX.z); } else if (v_c.x < 1.5) { VERTEX += NORMAL * 0.07 * sin(t * 2.2 + VERTEX.y * 2.5 + VERTEX.x * 2.0); } else { VERTEX = vec3(VERTEX.xy * 0.18 * (1.0 - 0.8 * smoothstep(0.2, -1.0, VERTEX.z)), VERTEX.z * 1.6); } }
void fragment() {
	float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec2 q = v_p.xy * 0.22 + v_p.z * vec2(0.17, 0.13) + v_c.y; float n = texture(ruido, q * 1.6 - vec2(0.0, TIME * 0.25)).r * 0.6 + texture(ruido, q * 3.4 - vec2(0.0, TIME * 0.8)).g * 0.4;
	if (v_c.x < 0.5) { float cr = smoothstep(0.42, 0.60, n); vec3 q2 = mix(vec3(1.0, 0.18, 0.01), vec3(1.0, 0.52, 0.10), smoothstep(0.55, 0.25, n)); ALBEDO = vec3(0.03, 0.015, 0.01); ROUGHNESS = 0.8; EMISSION = q2 * (1.0 - cr * 0.93) * (0.5 + 1.0 * c) + vec3(1.0, 0.25, 0.03) * potz(1.0 - c, 2.0) * 0.9; }
	else if (v_c.x < 1.5) { ALBEDO = vec3(0.07, 0.11, 0.015); ROUGHNESS = 0.05; CLEARCOAT = 1.0; float bo = smoothstep(0.60, 0.36, n); EMISSION = vec3(0.24, 0.42, 0.03) * (0.01 + 0.42 * potz(1.0 - c, 2.4) + 0.30 * bo * c); }
	else { ALBEDO = vec3(0.42, 0.33, 0.20); ROUGHNESS = 0.35; EMISSION = vec3(0.9, 0.35, 0.10) * smoothstep(0.4, -1.0, v_p.z) * 0.8 + vec3(0.03, 0.04, 0.045); }
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
