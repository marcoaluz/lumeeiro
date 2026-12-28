shader_type spatial;
// Folha que cai de vez em quando, do tamanho de um tapete voador para um besouro.
render_mode cull_disabled, diffuse_burley;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform float t = 0.0;
uniform vec3 caixa = vec3(84.0, 70.0, 84.0);
uniform float dose = 0.5;
varying vec3 sem;
void vertex() {
	vec4 s = INSTANCE_CUSTOM; sem = s.xyz; vec3 cam = CAMERA_POSITION_WORLD; float a = t * (0.5 + s.x * 0.5) + s.y * 40.0; float vq = 1.7 + s.z * 1.6;
	vec3 b = vec3(s.x, s.y, s.z) * caixa + vec3(sin(a) * 3.2 + t * 0.6, -t * vq, cos(a * 0.8) * 2.6 + t * 0.25); vec3 r = mod(b - cam + caixa * 0.5, caixa) - caixa * 0.5;
	float volta = floor((b.y - cam.y + caixa.y * 0.5) / caixa.y); float some = step(fract(sin(volta * 12.9 + s.y * 78.2) * 43758.5), dose) * smoothstep(3.0, 6.0, length(r)) * smoothstep(0.5, 0.42, max(abs(r.x), abs(r.z)) / caixa.x);
	float ry = a * 0.9 + s.z * 6.0; float rx = sin(a) * 0.75 + 0.2; float rz = cos(a * 0.8) * 0.6; vec3 v = VERTEX * (1.0 + s.x * 1.4) * some; vec3 n = vec3(0.0, 1.0, 0.0); v.y += (v.x * v.x * 0.16 - v.z * v.z * 0.05);  n = nrm(vec3(-v.x * 0.32, 1.0, v.z * 0.1));
	mat3 X = mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(rx), sin(rx)), vec3(0.0, -sin(rx), cos(rx))); mat3 Y = mat3(vec3(cos(ry), 0.0, -sin(ry)), vec3(0.0, 1.0, 0.0), vec3(sin(ry), 0.0, cos(ry))); mat3 Z = mat3(vec3(cos(rz), sin(rz), 0.0), vec3(-sin(rz), cos(rz), 0.0), vec3(0.0, 0.0, 1.0));
	VERTEX = Y * X * Z * v + cam + r; NORMAL = Y * X * Z * n; MODELVIEW_MATRIX = VIEW_MATRIX; MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float w = 0.62 * potz(max(1.0 - p.y * p.y, 0.0), 0.72) * (1.0 - 0.28 * p.y); float b = abs(p.x) + 0.012 * sin(p.y * 60.0 + sem.x * 9.0); if (b > w) discard;
	float nerv = smoothstep(0.035, 0.0, abs(p.x)); float lat = smoothstep(0.13, 0.0, abs(fract((p.y + abs(p.x) * 0.75) * 5.5) - 0.5)) * smoothstep(0.02, 0.2, abs(p.x));
	vec3 c = mix(vec3(0.16, 0.10, 0.03), vec3(0.10, 0.14, 0.035), step(0.6, sem.z)); c = mix(c, c * vec3(1.5, 0.9, 0.5), smoothstep(0.5, 1.0, b / max(w, 0.01)));
	ALBEDO = mix(c, c * 1.7, max(nerv, lat * 0.5)); ROUGHNESS = 0.55; SPECULAR = 0.35; BACKLIGHT = c * vec3(1.7, 1.6, 0.8) * (1.0 - 0.6 * max(nerv, lat * 0.6)); if (!FRONT_FACING) NORMAL = -NORMAL;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
