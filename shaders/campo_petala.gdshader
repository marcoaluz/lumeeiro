shader_type spatial;
render_mode cull_disabled;
// Pétala das flores gigantes. COR r = oclusão, g = andamento base..ponta, b = acaso, a = balanço. O sol atravessa e desenha a nervura.
#include "res://shaders/campo_comum.gdshaderinc"
uniform sampler2D petala_t : repeat_disable, filter_linear_mipmap_anisotropic;
uniform vec2 ladrilho = vec2(0.0); uniform vec3 cor_base : source_color; uniform vec3 cor_meio : source_color; uniform vec3 cor_ponta : source_color; uniform vec3 cor_veia : source_color; uniform vec3 passa : source_color = vec3(1.0); uniform vec3 outra : source_color = vec3(1.0); uniform float quanto_outra = 0.0;
uniform float mancha = 0.0; uniform float rugas = 1.0; uniform float veia_f = 0.5; uniform float treme = 0.05; uniform float mole = 1.0;
instance uniform vec2 balanca = vec2(0.0); instance uniform float sorte = 0.5;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float e = length(MODEL_MATRIX[1].xyz); float f = COLOR.b * 40.0; vec3 d = balanco(balanca.x, balanca.y); d += (vec3(0.0, 1.0, 0.0) * sin(relogio * 2.3 + f + UV.x * 2.0) + vec3(0.6, 0.0, 0.3) * sin(relogio * 1.7 + f * 1.3)) * COLOR.a * treme * min(e * 0.25, 1.6) * mole; d += foge(wp, COLOR.a * min(e * 0.35, 1.5)); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (IN_SHADOW_PASS) { if (rend(FRAGCOORD.xy) < 0.42) discard; } else if (vaza(wp, FRAGCOORD.xy)) discard;
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec2 u = clamp(UV, 0.004, 0.996); vec2 ua = (u + ladrilho) * 0.5; vec3 t = texture(petala_t, ua).rgb; float s = cv.g; float lod = max(textureQueryLod(petala_t, ua).x, 0.0); float ep = exp2(min(lod, 5.0)) / 2048.0; vec2 inc = vec2(texture(petala_t, ua - vec2(ep, 0.0)).b - texture(petala_t, ua + vec2(ep, 0.0)).b, texture(petala_t, ua - vec2(0.0, ep)).b - texture(petala_t, ua + vec2(0.0, ep)).b) * 2.6 * rugas;
	vec3 cb = mix(cor_base, outra, quanto_outra * step(0.62, sorte)), cm = mix(cor_meio, outra, quanto_outra * step(0.62, sorte)); vec3 c = mix(cb, cm, smoothstep(0.02, 0.45, s)); c = mix(c, cor_ponta, smoothstep(0.45, 1.0, s + (cv.b - 0.5) * 0.25)); c *= mix(0.82, 1.14, cv.b) * mix(0.90, 1.10, sorte); c = mix(c, cor_veia, t.r * veia_f * (1.0 - 0.4 * s)); c *= 0.80 + 0.32 * t.b;
	float man = mancha * smoothstep(0.36, 0.18, s + (t.r - 0.3) * 0.10 + abs(u.x - 0.5) * 0.12); c = mix(c, vec3(0.018, 0.008, 0.022), man); float velha = smoothstep(0.93, 1.0, s + (t.g - 0.6) * 0.18) * step(0.55, fract(cv.b * 7.0 + sorte)); c = mix(c, c * vec3(0.62, 0.42, 0.26), velha * 0.8);
	vec2 a = acorda(wp); c = vico(c, a.x * 0.8 + 0.2) * mix(0.55, 1.0, cv.r); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; NORMAL = relevo(N, VERTEX, UV, clamp(inc * 0.5 + 0.5, 0.0, 1.0), FRONT_FACING ? 1.0 : -1.0); ALBEDO = c; ROUGHNESS = 0.50; SPECULAR = 0.34; AO = cv.r; AO_LIGHT_AFFECT = 0.2;
	BACKLIGHT = passa * 0.66 * mix(0.55, 1.0, t.g) * (1.0 - t.r * 0.55) * (1.0 - man) * mix(0.45, 1.0, cv.r); EMISSION = (OURO * 1.2 + c) * (0.3 + s) * a.y * 0.8;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
