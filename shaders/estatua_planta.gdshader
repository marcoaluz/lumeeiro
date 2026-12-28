shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
// flores do caminho, tufos e trepadeira. Cada muda nasce na hora dela (INSTANCE_CUSTOM.x), abre e balança
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform float floresce = 0.0; uniform float acende = 0.0; uniform float relogio = 0.0; uniform float cipo = 0.0; uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
varying vec3 v_cor; varying float v_abre; varying float v_ac;
void vertex() {
	vec4 cu = INSTANCE_CUSTOM; v_ac = cu.w;
	if (cipo > 0.5) { v_cor = vec3(1.0); float k = smoothstep(UV2.x - 0.02, UV2.x + 0.10, floresce * 1.15); v_abre = k; VERTEX -= NORMAL * 0.05 * (1.0 - k); if (k < 0.01) VERTEX = vec3(0.0, -2.0, 0.0); }
	else {
		float k = clamp((floresce - cu.x * 0.72) / 0.28, 0.0, 1.0); float s = k * k * (3.0 - 2.0 * k) + 0.12 * sin(k * PI); v_abre = smoothstep(0.45, 1.0, k); vec3 p = VERTEX;
		if (UV.x > 0.5 && UV.x < 1.5) p.xz *= mix(0.30, 1.0, v_abre); // botão que abre
		p *= s * cu.z; vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz; float ba = UV2.x * UV2.x; if (UV.x > 0.5) ba = 1.0; p.x += ba * 0.055 * sin(relogio * 1.3 + o.x * 0.8 + o.z * 0.5) + ba * 0.02 * sin(relogio * 3.1 + cu.y * 20.0); p.z += ba * 0.04 * cos(relogio * 1.1 + o.z * 0.7 + cu.y * 9.0); VERTEX = p;
		v_cor = cu.y < 0.55 ? vec3(1.0, 0.36, 0.045) : (cu.y < 0.80 ? vec3(0.92, 0.80, 0.52) : vec3(0.42, 0.36, 0.95)); }
}
void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL; NORMAL = nrm(n); float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float g = texture(ruido, UV * vec2(1.0, 2.3) + v_ac).g; float pet = step(0.5, UV.x) * step(UV.x, 1.5), mio = step(1.5, UV.x); vec3 verde = mix(vec3(0.035, 0.085, 0.016), vec3(0.16, 0.26, 0.045), UV.y * 0.8 + 0.3 * g); float fio_ = 0.5 + 0.5 * sin(texture(ruido, vec2(UV.y * 0.15 + v_ac, v_ac * 3.0)).r * 40.0 + UV.y * 22.0); vec3 petala = v_cor * mix(vec3(0.16, 0.10, 0.13), vec3(0.58), smoothstep(0.0, 0.9, UV.y)) * (0.62 + 0.6 * g) * (0.86 + 0.14 * fio_); vec3 col = mix(verde, petala, pet); col = mix(col, vec3(1.0, 0.62, 0.14), mio);
	ALBEDO = col; ROUGHNESS = 0.62; SPECULAR = 0.3; BACKLIGHT = col * mix(0.65, 0.95, pet); AO = COLOR.g; float luz = v_abre * (0.30 + 0.70 * acende); EMISSION = petala * pet * potz(1.0 - UV.y, 1.6) * 1.5 * luz + vec3(1.0, 0.55, 0.12) * mio * 1.9 * luz + col * vec3(0.07, 0.10, 0.09) * (0.6 + potz(1.0 - c, 2.0));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
