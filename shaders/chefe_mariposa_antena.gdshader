shader_type spatial;
render_mode cull_disabled;
#include "chefe_aranha_comum.gdshaderinc"
// Antena de pluma. K = (andamento, farpa 0..1, sorteio, lado). `ergue` levanta, `curva` arqueia, a ponta atrasa.
uniform float lado = 1.0; uniform float tempo = 0.0; uniform float ergue = 0.4; uniform float curva = 0.3; uniform float sente = 0.5; uniform float some = 0.0; uniform float raio = 0.0; uniform float pisca = 0.0; uniform float veias = 0.0; uniform vec2 atraso = vec2(0.0);
varying vec4 k;
void vertex() {
	k = CUSTOM0; float t = k.x; float a = ergue + curva * t + 0.10 * sin(tempo * 1.7 - t * 2.4) + 0.05 * sente * sin(tempo * 7.0 - t * 5.0) * t + atraso.y * t; mat3 r = giro(vec3(1.0, 0.0, 0.0), a) * giro(vec3(0.0, 1.0, 0.0), 0.12 * sin(tempo * 1.2 + t * 2.0) + atraso.x * t); vec3 p = r * VERTEX; vec3 n = r * NORMAL;
	if (k.w != 0.0) { vec4 mv = MODELVIEW_MATRIX * vec4(p * vec3(lado, 1.0, 1.0), 1.0); float px = length(mv.xyz) * 1.1 / max(abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y, 1.0); p += r * vec3(0.0, 0.0, 1.0) * UV.y * max(0.0, px - 0.03) * (1.0 - 0.6 * k.y); } p.x *= lado; n.x *= lado; VERTEX = p; NORMAL = n;
}
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (poeira(some, FRAGCOORD.xy, 1.0 - k.x)) discard; vec3 n = NORMAL; if (dot(n, VIEW) < 0.0) n = -n; NORMAL = n; vec3 c = mix(COLOR.rgb * 0.55, COLOR.rgb * 1.1, k.y); float f = potz(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = c; ROUGHNESS = 0.6; SPECULAR = 0.35; BACKLIGHT = c * 0.8; EMISSION = c * vec3(0.03, 0.045, 0.09) * f + vec3(1.0, 0.55, 0.16) * veias * (0.05 + 0.5 * potz(0.5 + 0.5 * sin(k.x * 14.0 + tempo * 6.0), 6.0)) * (1.0 - k.y * 0.6) + vec3(0.45, 0.65, 1.0) * raio * (0.06 + 0.9 * step(0.72, h(vec2(floor(tempo * 22.0), floor(k.x * 9.0))))) + vec3(0.8, 0.88, 1.0) * pisca * 0.3;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
