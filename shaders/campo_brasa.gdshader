shader_type spatial;
render_mode cull_disabled;
// Miolo do girassol-lampião: centenas de floretas em espiral que acendem da borda para o centro. COR r = floreta da borda, g = raio, b = acaso, a = altura na floreta.
#include "res://shaders/campo_comum.gdshaderinc"
uniform float abertura = 0.0; uniform float vida = 1.0;
varying vec3 lp;
void vertex() { lp = VERTEX; float a = smoothstep(0.3, 0.95, abertura); VERTEX.y += (0.10 * sin(relogio * 1.4 - COLOR.g * 5.0) * COLOR.a - 0.25 * (1.0 - a) * COLOR.g) * 0.6; VERTEX.xz *= mix(0.86, 1.0, a); }
void fragment() {
	vec4 cv = clamp(COLOR, 0.0, 1.0); float a = smoothstep(0.05, 0.75, abertura); float falha = mix(0.35 + 0.65 * step(0.4, fract(sin(floor(relogio * 10.0)) * 91.7)), 1.0, smoothstep(0.0, 0.55, vida)); float an = atan(lp.z, lp.x); float esp = 0.5 + 0.5 * sin(an * 3.0 - cv.g * 13.0 + relogio * 1.1); float frente = smoothstep(0.0, 0.3, abertura * 1.5 - (1.0 - cv.g) * 0.7 - 0.1); float br = 0.45 + 0.55 * sin(relogio * (1.2 + cv.b) + cv.b * 40.0);
	vec3 viva = mix(vec3(0.42, 0.13, 0.02), vec3(0.95, 0.52, 0.06), smoothstep(0.45, 0.9, cv.g)); vec3 morta = mix(vec3(0.045, 0.032, 0.022), vec3(0.16, 0.10, 0.05), cv.b * cv.a); vec3 c = mix(morta, viva, a) * mix(0.35, 1.0, cv.a);
	vec3 fogo = mix(vec3(1.0, 0.30, 0.03), vec3(1.0, 0.74, 0.26), clamp(esp * 0.7 + cv.a * 0.4, 0.0, 1.0)); EMISSION = fogo * (0.16 + 1.5 * esp * esp * cv.a + 0.5 * br * cv.a * cv.a + 0.7 * cv.r * cv.a) * frente * a * falha * mix(0.5, 1.0, vida);
	ALBEDO = c; NORMAL = FRONT_FACING ? NORMAL : -NORMAL; ROUGHNESS = 0.6; SPECULAR = 0.35; AO = mix(0.4, 1.0, cv.a); AO_LIGHT_AFFECT = 0.3; BACKLIGHT = vec3(0.8, 0.5, 0.2) * cv.a * 0.6;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
