shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
// lencinho de folha: nervura central, veias, limbo translúcido e beirada roída. velho = folha de outono
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D racha_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float velho = 0.0; uniform float luz = 1.0; uniform vec3 vento = vec3(0.0); uniform float relogio = 0.0;
void vertex() { float k = UV2.x; float a = sin(relogio * 6.0 + VERTEX.x * 21.0 - k * 4.0), b = sin(relogio * 8.3 + VERTEX.y * 17.0 - k * 5.0); VERTEX += k * k * (vento * 0.085 + (vec3(a, 0.5 * b, b) * 0.010 + vec3(0.0, a, 0.0) * 0.008) * (1.0 + 2.2 * length(vento))); }
void fragment() {
	vec2 u = vec2(UV.x * 2.0 - 1.0, UV.y); float meio = smoothstep(0.075, 0.020, abs(u.x) * (1.0 + 0.5 * u.y)); float v = u.y * 9.0 - abs(u.x) * 3.2; float lat = smoothstep(0.10, 0.03, abs(fract(v) - 0.5) * (0.6 + 0.9 * abs(u.x))) * smoothstep(1.0, 0.75, abs(u.x)); float mi = 1.0 - smoothstep(0.02, 0.14, texture(racha_tex, UV * vec2(0.9, 1.3)).b); float veia = max(meio, max(lat * 0.75, mi * 0.35)); float no = texture(ruido, UV * vec2(1.3, 2.1)).r, gr = texture(ruido, UV * 7.0).b;
	vec3 viva = mix(vec3(0.050, 0.150, 0.022), vec3(0.150, 0.300, 0.045), no); viva = mix(viva, vec3(0.42, 0.56, 0.16), veia * 0.75); vec3 seca = mix(vec3(0.26, 0.090, 0.020), vec3(0.46, 0.22, 0.045), no); seca = mix(seca, vec3(0.60, 0.40, 0.17), veia * 0.6); seca *= 0.75 + 0.5 * gr; vec3 col = mix(viva, seca, velho) * (0.8 + 0.4 * gr);
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL; vec2 d = vec2(dFdx(veia), dFdy(veia)); NORMAL = nrm(n - vec3(d.x, -d.y, 0.0) * 0.45); float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = col; ROUGHNESS = mix(0.48, 0.75, velho); SPECULAR = 0.4; AO = COLOR.g; BACKLIGHT = col * 1.1; RIM = 0.3; RIM_TINT = 0.6; EMISSION = col * vec3(0.10, 0.15, 0.14) * (0.5 + potz(1.0 - c, 2.0)) + col * vec3(0.7, 1.0, 0.3) * luz * 0.10;
	float roi = abs(u.x) + (gr - 0.5) * 0.10 + (no - 0.5) * 0.10 * velho; ALPHA = step(roi, 0.985); ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
