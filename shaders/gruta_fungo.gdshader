shader_type spatial;
render_mode cull_disabled;
// Cogumelos azuis miúdos. Mesmas convenções do molde da mata: COR g = parte (0 chapéu, .5 lamela, 1 haste), b = raio ou altura, a = finura.
#include "res://shaders/gruta_comum.gdshaderinc"
uniform float some = 80.0; varying vec3 wp; varying float ac;
void vertex() { VERTEX *= smoothstep(some, some * 0.75, distance(MODEL_MATRIX[3].xyz, olho)); ac = INSTANCE_CUSTOM.x; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 d = foge(wp, 0.25 * smoothstep(0.2, 1.0, wp.y - MODEL_MATRIX[3].y)); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 co = clamp(COLOR, 0.0, 1.0); float topo = step(co.g, 0.25), haste = step(0.75, co.g), lam = 1.0 - topo - haste; vec2 a = acorda(wp); vec3 c = topo * mix(vec3(0.05, 0.16, 0.42), vec3(0.02, 0.07, 0.26), co.b) + haste * vec3(0.16, 0.24, 0.40) + lam * vec3(0.20, 0.40, 0.62); c *= mix(0.75, 1.15, ac); float p = pulsa(ac); vec3 luz = mix(vec3(0.05, 0.42, 1.0), vec3(0.10, 0.80, 0.90), fract(ac * 5.0) * 0.6);
	float hd = distance(wp, heroi); EMISSION = luz * (lam * 1.3 + topo * (0.05 + 0.50 * potz(co.b, 3.0)) + haste * 0.18 * smoothstep(0.4, 1.0, co.b)) * p * mix(0.55, 1.25, a.x) * (1.0 + 0.8 * smoothstep(7.0, 2.0, hd)) + OURO * a.y * 0.8; ALBEDO = c; NORMAL = FRONT_FACING ? NORMAL : -NORMAL; ROUGHNESS = 0.38; SPECULAR = 0.5; BACKLIGHT = c * co.a;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
