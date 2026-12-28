shader_type spatial;
render_mode cull_disabled;
// Miudeza pintada no vértice. COR rgb, a = translucidez; UV2 = (balanço, 1 = pétala que toma a cor da instância). Serve a miolos (instância com balanca), pendões, florzinhas e pelos.
#include "res://shaders/campo_comum.gdshaderinc"
uniform float some = 9999.0; uniform float mole = 1.0; uniform float brota = 0.0; uniform float preso = 0.0; uniform float lumes = 0.0;
instance uniform vec2 balanca = vec2(0.0);
varying vec3 wp; varying vec4 cu;
vec3 paleta(float k) { k = fract(k) * 5.0; vec3 c = vec3(0.90, 0.66, 0.05); c = mix(c, vec3(0.30, 0.36, 0.86), step(1.0, k)); c = mix(c, vec3(0.86, 0.84, 0.78), step(2.0, k)); c = mix(c, vec3(0.80, 0.24, 0.42), step(3.0, k)); return mix(c, vec3(0.52, 0.26, 0.74), step(4.0, k)); }
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; cu = vec4(0.5); vec3 d = balanco(balanca.x, balanca.y);
	if (some < 9000.0) { cu = INSTANCE_CUSTOM; float k = smoothstep(some, some * 0.74, distance(o, olho)); vec2 a = acorda(o); VERTEX *= k * mix(1.0, mix(0.42, 1.0, a.x) + a.y * 0.22, brota); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float e = length(MODEL_MATRIX[1].xyz); float h = clamp(UV2.x, 0.0, 1.0); float vt = rajada(o.xz); float w = h * h * min(e, 12.0) * mole; float t = relogio * (1.7 + cu.x) + cu.x * 20.0; d = preso > 0.5 ? balanco(cu.x, cu.y) : vec3(0.86, -0.15, 0.42) * (0.03 + 0.16 * vt) * w + vec3(sin(t), 0.0, cos(t * 0.8)) * 0.025 * w + foge(wp, h * min(e * 0.35, 1.8)); }
	else wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec3 c = pow(cv.rgb, vec3(2.2)); if (UV2.y > 0.5) { vec3 p = paleta(cu.y); c = mix(p * 0.55 + vec3(0.12, 0.12, 0.02), p, smoothstep(0.0, 0.5, cv.g)) * cv.r * mix(0.85, 1.12, cv.b); }
	c *= mix(0.82, 1.15, fract(cu.z * 3.7)); float ch = smoothstep(-0.15, 0.7, wp.y - altura_chao(wp.xz)); vec2 a = acorda(wp); c = vico(c, a.x) * mix(0.45, 1.0, ch); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; ALBEDO = c; NORMAL = N; ROUGHNESS = 0.62; SPECULAR = 0.32; BACKLIGHT = mix(vec3(1.0), c * 2.0, 0.35) * cv.a * 0.95; AO = mix(0.5, 1.0, ch); AO_LIGHT_AFFECT = 0.25;
	EMISSION = OURO * a.y * 0.8 + c * lumes * a.x;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
