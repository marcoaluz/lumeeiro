shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "terras_fx.gdshaderinc"
// Coluna de raio: quadro em pé que gira para quem olha. par = (tempo 0..1, altura, largura, semente)
instance uniform vec4 par = vec4(0.0, 60.0, 14.0, 0.0); uniform vec3 cor : source_color = vec3(0.50, 0.55, 1.0);
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; vec3 f = CAMERA_POSITION_WORLD - o; f.y = 0.0; f = nrm(f); vec3 x = vec3(f.z, 0.0, -f.x); vec3 p = o + x * VERTEX.x * par.z + vec3(0.0, (VERTEX.y + 0.5) * par.y, 0.0); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0); }
float fio(float y, float s) { return serra(y * 0.16, s) * 1.35 + serra(y * 0.47, s + 3.0) * 0.62 + serra(y * 1.3, s + 7.0) * 0.26 + serra(y * 3.7, s + 11.0) * 0.10; }
void fragment() {
	float t = par.x, y = (1.0 - UV.y) * par.y, x = (UV.x - 0.5) * par.z; float golpe = floor(t * 5.0); float s = par.w * 31.0 + (golpe < 1.0 ? 0.0 : golpe) * 5.0; float pisca = max(potz(1.0 - fract(t * 5.0), 2.0), 0.0) * (1.0 - t); pisca = golpe < 1.0 ? 1.0 - fract(t * 5.0) * 0.45 : pisca * 0.9; float cresce = smoothstep(0.0, 1.0, y / max(par.y, 0.1)); float solta = smoothstep(0.0, 7.0, y);
	float c = fio(y, s) * solta; float d = abs(x - c); float w = 0.13 + 0.10 * cresce; float f = smoothstep(w, 0.0, d) * 7.0 + exp(-d * 2.6) * 1.5 + exp(-d * 0.75) * 0.30;
	for (int i = 0; i < 5; i++) { float fi = float(i); float y0 = par.y * (0.18 + 0.72 * sorte(s + fi * 3.7)); float L = par.y * (0.10 + 0.16 * sorte(s + fi * 5.1)); float k = (y0 - y) / L; if (k > 0.0 && k < 1.0) { float l = sorte(s + fi * 9.3) < 0.5 ? -1.0 : 1.0; float cx = fio(y0, s) + l * (y0 - y) * (0.35 + 0.5 * sorte(s + fi)) + serra(y * 1.1, s + fi * 13.0) * 0.45 * min(k * 5.0, 1.0); float db = abs(x - cx); f += (smoothstep(0.09 * (1.0 - k) + 0.02, 0.0, db) * 3.0 + exp(-db * 5.0) * 0.5) * (1.0 - k); } }
	f *= pisca * smoothstep(0.5, 0.40, abs(UV.x - 0.5)) * smoothstep(1.0, 0.86, 1.0 - UV.y); ALBEDO = mix(cor, vec3(1.0), clamp(f * 0.22, 0.0, 1.0)) * f;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
