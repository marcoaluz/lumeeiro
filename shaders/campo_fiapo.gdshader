shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
// Guarda-chuva de fiapos do dente-de-leão: os fios são desenhados em polar. UV.x = volta, UV.y = raio; UV2.y = quantos fios.
#include "res://shaders/campo_comum.gdshaderinc"
instance uniform vec2 balanca = vec2(0.0); uniform float raio = 0.19;
varying vec3 wp; varying float esc;
void vertex() { esc = length(MODEL_MATRIX[1].xyz); vec3 d = balanco(balanca.x, balanca.y); vec3 r = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float t = relogio * 1.9 + UV2.x * 40.0; d += vec3(sin(t), cos(t * 1.2), sin(t * 0.8 + 1.0)) * 0.006 * esc; d += foge(r, 0.5); wp = r + d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz; }
void fragment() {
	float n = max(floor(UV2.y + 0.5), 8.0); float an = UV.x * n; float k = clamp(UV.y, 0.001, 1.0); float dl = abs(fract(an) - 0.5) / n * 6.2832 * k * raio; dl = (0.5 / n * 6.2832 * k * raio) - dl; float px = max(length(fwidth(VERTEX)) / max(esc, 0.01) * 0.7, 1e-5); float L = 0.0011; float w = max(L, px * 0.75); float fio = smoothstep(w * 1.6, w * 0.4, dl) * clamp(L / w * 1.15, 0.0, 1.0);
	float comp = 0.80 + 0.20 * fract(sin(floor(an) * 12.9 + UV2.x * 78.0) * 43758.5); fio *= smoothstep(comp, comp - 0.05, k); float penugem = 0.055 * smoothstep(0.15, 0.75, k) * smoothstep(1.0, 0.8, k); float d = distance(wp, olho); float al = clamp(fio * 0.95 + penugem, 0.0, 1.0) * smoothstep(0.35, 1.4, d); if (vaza(wp, FRAGCOORD.xy)) al *= 0.15;
	vec2 a = acorda(wp); ALBEDO = vico(vec3(0.74, 0.70, 0.60), a.x); ALPHA = al * 0.85; ROUGHNESS = 0.55; SPECULAR = 0.3; NORMAL = FRONT_FACING ? NORMAL : -NORMAL; BACKLIGHT = vec3(0.62, 0.57, 0.46); EMISSION = OURO * a.y * 2.0 + vec3(1.0, 0.8, 0.5) * a.x * 0.04;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
