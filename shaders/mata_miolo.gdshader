shader_type spatial;
render_mode cull_disabled;
// Miolo-brasa. COR r = parte (0 brasa, .5 filete, 1 antera), g = andamento/gomo, b = acaso.
#include "res://shaders/mata_comum.gdshaderinc"
uniform float abertura = 0.0; uniform float vida = 1.0; uniform vec3 cor_veia : source_color = vec3(1.0, 0.7, 0.3); uniform vec3 centro = vec3(0.0, 7.0, 0.0);
varying vec3 vp;
void vertex() { float par = COLOR.r; float a = smoothstep(0.35, 0.95, abertura); vec3 v = VERTEX - centro; if (par > 0.25) v = mix(v * vec3(0.30, 0.35, 0.30), v, a); else v *= mix(0.72, 1.0, a); v += vec3(sin(relogio + COLOR.b * 30.0), 0.0, cos(relogio * 1.2 + COLOR.b * 20.0)) * 0.05 * COLOR.g * step(0.25, par); VERTEX = v + centro; vp = VERTEX; }
void fragment() {
	float par = COLOR.r, g = COLOR.g; float a = smoothstep(0.05, 0.7, abertura); float n = texture(ruido_t, vp.xz * 0.22 + vec2(0.0, vp.y * 0.2 - relogio * 0.05)).r; float falha = mix(0.35 + 0.65 * step(0.4, fract(sin(floor(relogio * 10.0)) * 91.7)), 1.0, smoothstep(0.0, 0.55, vida)); float brasa = smoothstep(0.25, 0.85, n + g * 0.35 - 0.12 + 0.12 * sin(relogio * 1.7));
	vec3 fogo = mix(vec3(0.85, 0.16, 0.02), vec3(1.0, 0.66, 0.22), brasa); vec3 cinza = vec3(0.09, 0.08, 0.075) * (0.6 + 0.8 * g); vec3 c; vec3 e;
	if (par < 0.25) { c = mix(cinza, vec3(0.42, 0.14, 0.03) * (0.4 + g), a); e = fogo * (0.35 + 1.9 * brasa * (0.35 + 0.65 * g)) * a * 1.9; } else if (par < 0.75) { c = mix(cinza, mix(vec3(0.75, 0.42, 0.16), cor_veia, g), a); e = mix(vec3(1.0, 0.5, 0.14), cor_veia, g) * (0.18 + 0.75 * (1.0 - g)) * a; } else { c = mix(cinza, vec3(0.80, 0.52, 0.15), a); e = vec3(1.0, 0.62, 0.22) * 0.6 * a * (0.6 + 0.4 * sin(relogio * 2.0 + COLOR.b * 40.0)); }
	ALBEDO = c; EMISSION = e * falha * mix(0.45, 1.0, vida); ROUGHNESS = 0.6; BACKLIGHT = c * 0.6; if (!FRONT_FACING) NORMAL = -NORMAL;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
