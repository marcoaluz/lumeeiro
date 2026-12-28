shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
#include "chefe_aranha_comum.gdshaderinc"
// Fita de seda ao longo de uma curva de quatro pontos do mundo (versão "Menos aflição" da Tecelã). UV = (através, ao longo).
uniform vec3 p0 = vec3(0.0); uniform vec3 p1 = vec3(0.0, 1.0, 0.0); uniform vec3 p2 = vec3(0.0, 2.0, 0.0); uniform vec3 p3 = vec3(0.0, 3.0, 0.0); uniform float largo = 0.9; uniform float tempo = 0.0; uniform float fase = 0.0; uniform float onda = 0.5; uniform float luz = 0.5; uniform float some = 0.0; uniform float pisca = 0.0; uniform float torce = 1.2;
varying vec2 u;
vec3 curva(float t) { float q = 1.0 - t; return p0 * q * q * q + p1 * 3.0 * q * q * t + p2 * 3.0 * q * t * t + p3 * t * t * t; }
vec3 ponto(float x, float t) {
	vec3 p = curva(t); vec3 d = nrm(curva(min(t + 0.02, 1.0)) - curva(max(t - 0.02, 0.0))); vec3 l = nrm(cross(d, vec3(0.13, 0.97, 0.21))); vec3 n = cross(l, d); float a = torce * sin(t * 4.0 + fase * 1.7 + tempo * 0.7) * 0.8 + fase; vec3 lx = l * cos(a) + n * sin(a), ny = n * cos(a) - l * sin(a); float w = largo * (0.35 + 0.65 * sin(clamp(t * 0.92 + 0.05, 0.0, 1.0) * 3.1415927)) * (1.0 - 0.75 * smoothstep(0.86, 1.0, t)); float env = sin(clamp(t, 0.0, 1.0) * 3.1415927);
	return p + lx * x * w + ny * (sin(t * 9.0 - tempo * 3.2 + fase * 3.0) * onda * env + (x * x - 0.3) * w * 0.35 + sin(t * 23.0 - tempo * 5.0 + x * 2.0) * 0.06 * env); }
void vertex() { u = vec2(UV.x * 2.0 - 1.0, UV.y); vec3 p = ponto(u.x, u.y); vec3 a = ponto(u.x + 0.15, u.y) - p, b = ponto(u.x, u.y + 0.01) - p; VERTEX = p; NORMAL = nrm(cross(a, b)); }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float fran = smoothstep(0.90, 1.0, u.y); if (fran > 0.0 && h(vec2(floor(u.x * 26.0), 3.0)) < fran * 0.9) discard; if (poeira(some, FRAGCOORD.xy, u.y)) discard; vec3 n = NORMAL; if (dot(n, VIEW) < 0.0) n = -n; float fio = 0.5 + 0.5 * sin(u.x * 95.0); n = nrm(n + TANGENT * 0.0 + vec3((fio - 0.5) * 0.10, 0.0, 0.0)); NORMAL = n; float c = clamp(dot(n, VIEW), 0.0, 1.0);
	float bor = smoothstep(0.72, 0.80, abs(u.x)) * smoothstep(0.98, 0.92, abs(u.x)); float ren = smoothstep(0.10, 0.03, abs(abs(u.x) - 0.32 - 0.22 * sin(u.y * 46.0))) * smoothstep(0.75, 0.6, abs(u.x)); vec3 al = mix(vec3(0.20, 0.21, 0.36), vec3(0.50, 0.54, 0.72), 0.35 + 0.4 * fio); al = mix(al, vec3(0.82, 0.86, 0.95), max(bor, ren * 0.8)); float gole = potz(0.5 + 0.5 * sin(u.y * 9.0 - tempo * 2.6 + fase), 6.0);
	ALBEDO = al; ROUGHNESS = 0.38; SPECULAR = 0.5; BACKLIGHT = al * 0.7; EMISSION = vec3(1.0, 0.58, 0.18) * luz * (0.05 + 0.30 * exp(-u.y * 5.0) + (0.9 * max(bor, ren) + 0.10) * gole * 0.7) + vec3(0.06, 0.08, 0.18) * potz(1.0 - c, 3.0) + vec3(0.8, 0.88, 1.0) * pisca * 0.35;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
