shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Casca de folha seca e pétala, olhos com pseudopupila que segue a câmera, camuflagem que some na mata.
uniform sampler2D grao_n : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D casca : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform float tempo = 0.0; uniform float some = 0.0; uniform float fraco = 0.0; uniform float fio = 0.0; uniform float brilho = 1.0; uniform float olho = 1.0; varying vec4 k; varying vec3 wp;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { k = CUSTOM0; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (!FRONT_FACING) { } vec3 c = COLOR.rgb; vec3 e = vec3(0.0); float ao = COLOR.a; ROUGHNESS = 0.62; SPECULAR = 0.35;
	if (k.w < 0.5) { float m = rd(UV * vec2(18.0, 26.0)); float gr = rd(UV * 90.0); c *= 0.72 + 0.4 * m + 0.14 * gr; NORMAL_MAP = texture(grao_n, UV * vec2(0.8, 0.6)).rgb; NORMAL_MAP_DEPTH = 0.55; ROUGHNESS = 0.50 + 0.2 * m; RIM = 0.3; RIM_TINT = 0.8;
		float b = k.x; float ve = 0.5 + 0.5 * rd(vec2(UV.x * 16.0, UV.y * 9.0 - tempo * 0.8)); e = vec3(1.0, 0.42, 0.07) * b * b * fraco * ve * (0.75 + 0.25 * sin(tempo * 8.0)) * 2.6; e += vec3(1.0, 0.30, 0.10) * k.y * k.y * fio * 2.4; }
	else if (k.w < 1.5) { vec3 n = nrm(NORMAL); float nv = clamp(dot(n, nrm(VIEW)), 0.0, 1.0); vec2 u = UV; u.x += mod(floor(u.y), 2.0) * 0.5; float fw = fwidth(UV.y); float om = smoothstep(0.52, 0.36, length(fract(u) - 0.5)) * (1.0 - smoothstep(0.2, 0.7, fw)); float pp = smoothstep(0.955, 0.985, nv) + 0.45 * smoothstep(0.03, 0.0, abs(nv - 0.86)) * 0.5; float fx = smoothstep(0.35, 0.65, sin(UV.y * 0.9 + 0.7 * sin(UV.x * 0.37)) * 0.5 + 0.5); c = mix(c * 0.55, c * 1.15, fx); c *= 0.8 + 0.35 * om; c = mix(c, vec3(0.012, 0.006, 0.008), clamp(pp, 0.0, 1.0)); ALBEDO = c; ROUGHNESS = 0.12 + 0.12 * om; SPECULAR = 0.6; CLEARCOAT = 0.8; CLEARCOAT_ROUGHNESS = 0.05; e = c * (0.22 + 0.5 * potz(nv, 3.0)) * vec3(1.0, 0.8, 0.45) * olho * (1.0 - clamp(pp, 0.0, 1.0)); }
	else if (k.w < 2.5) { ROUGHNESS = 0.1; SPECULAR = 0.8; e = vec3(0.5, 0.2, 0.05) * 0.25; }
	else { float me = smoothstep(0.045, 0.0, abs(UV.x)); vec2 v = vec2(UV.x, UV.y * 5.0 - abs(UV.x) * 2.2); float ve = smoothstep(0.10, 0.0, abs(fract(v.y) - 0.5) - 0.01) * 0.6; float mic = smoothstep(0.55, 0.75, rd(vec2(UV.x * 30.0, UV.y * 60.0))); c = mix(c, c * vec3(0.55, 0.36, 0.33), max(me, ve * 0.8)); c *= 0.82 + 0.3 * mic; float bor = smoothstep(0.55, 0.75, rd(UV * vec2(5.0, 9.0) + 3.0)); c = mix(c, vec3(0.10, 0.05, 0.03), bor * 0.35 * smoothstep(0.4, 1.0, abs(UV.x))); BACKLIGHT = c * vec3(0.75, 0.55, 0.40); ROUGHNESS = 0.7; }
	if (some > 0.001) { vec3 f = texture(casca, wp.xz * 0.12 + wp.y * vec2(0.07, 0.11)).rgb; float r = rd(wp.xz * 0.9 + wp.y * 0.8) * 0.7 + rd(wp.zy * 3.0) * 0.3; float on = smoothstep(r - 0.12, r + 0.02, some * 1.15); float fr = smoothstep(0.10, 0.0, abs(some * 1.15 - r)); c = mix(c, f * vec3(0.55, 0.5, 0.36), on); e *= 1.0 - on; e += vec3(0.55, 0.42, 0.16) * fr * 0.35 * step(some, 0.985); float inv = smoothstep(0.55, 1.0, some) * 0.90; float a = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))); float bd = potz(1.0 - abs(dot(nrm(NORMAL), nrm(VIEW))), 2.0) * 0.10; if (a < inv - bd) discard; }
	ALBEDO = c; AO = ao; AO_LIGHT_AFFECT = 0.4; EMISSION = e * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
