shader_type spatial;
render_mode cull_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Antenas que varrem o ar (lacraia e louva): malha ao longo de -Z com t em K.z.
uniform float tempo = 0.0; uniform float lado = 1.0; uniform float comp = 8.0; uniform float abre = 0.55; uniform float ergue = 0.35; uniform float nervo = 1.0; uniform vec3 cor : source_color = vec3(1.0);
void vertex() { float t = CUSTOM0.z; float a = lado * (abre * t + 0.35 * t * t) + sin(tempo * 2.3 * nervo + lado * 1.4 - t * 2.6) * 0.30 * t; float b = ergue * (1.0 - t * 1.5) + sin(tempo * 3.1 * nervo + lado * 0.7 - t * 3.4) * 0.22 * t; vec3 d = nrm(vec3(sin(a), b, -cos(a))); vec3 c = vec3(sin(a * 0.62) * t, b * t * 0.85, -cos(a * 0.5) * t) * comp; vec3 x = nrm(cross(d, vec3(0.0, 1.0, 0.0))); vec3 y = cross(x, d); NORMAL = nrm(x * NORMAL.x + y * NORMAL.y - d * NORMAL.z); VERTEX = c + x * VERTEX.x + y * VERTEX.y; }
void fragment() { ALBEDO = COLOR.rgb * cor; ROUGHNESS = 0.45; SPECULAR = 0.5; BACKLIGHT = COLOR.rgb * 0.3; RIM = 0.3;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
