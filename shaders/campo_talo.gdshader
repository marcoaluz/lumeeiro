shader_type spatial;
// Talo das flores gigantes. COR r = oclusão, g = andamento, b = acaso, a = família/4; UV2 = (peso do balanço, fase).
#include "res://shaders/campo_comum.gdshaderinc"
uniform sampler2D petala_t : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 d = balanco(UV2.y, UV2.x); wp += d; VERTEX += d; }
void fragment() {
	vec4 cv = clamp(COLOR, 0.0, 1.0); float f = floor(cv.a * 4.0 + 0.5); vec2 u = vec2(fract(UV.x * 2.0), fract(UV.y * 0.5)); vec2 ua = clamp(u, 0.01, 0.99) * 0.5; vec2 dx = dFdx(UV * vec2(2.0, 0.5)) * 0.5, dy = dFdy(UV * vec2(2.0, 0.5)) * 0.5; vec3 t = textureGrad(petala_t, ua, dx, dy).rgb; vec4 q = texture(ruido_t, vec2(UV.x * 0.3, UV.y * 0.12) + cv.b); float d = distance(wp, olho);
	vec3 a0 = f < 0.5 ? vec3(0.150, 0.250, 0.045) : (f < 1.5 ? vec3(0.185, 0.290, 0.055) : (f < 2.5 ? vec3(0.300, 0.290, 0.130) : (f < 3.5 ? vec3(0.150, 0.260, 0.060) : vec3(0.130, 0.215, 0.060)))); vec3 roxo = vec3(0.230, 0.085, 0.060); vec3 c = mix(a0, roxo, clamp(smoothstep(0.34, 0.0, cv.g) * (0.20 + 0.80 * q.r) * 0.62, 0.0, 1.0)); c *= 0.62 + 0.62 * t.b; c = mix(c, c * vec3(1.45, 1.40, 1.1), t.r * 0.45); c *= mix(0.78, 1.18, q.g);
	float po = smoothstep(0.55, 0.85, texture(ruido_t, UV * vec2(1.7, 0.9)).a); c = mix(c, vec3(0.42, 0.40, 0.26), po * 0.16); vec2 a = acorda(wp); c = vico(c, a.x) * mix(0.45, 1.0, cv.r); ALBEDO = c; ROUGHNESS = 0.58; SPECULAR = 0.36; float fr = potz(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	BACKLIGHT = vec3(0.95, 0.95, 0.45) * (0.22 + 0.78 * fr); AO = cv.r; AO_LIGHT_AFFECT = 0.3; EMISSION = OURO * a.y * (0.6 + t.r * 2.0) * 1.5 + OURO * t.r * a.x * 0.05;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
