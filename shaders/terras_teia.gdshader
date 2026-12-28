shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
#include "terras_fx.gdshaderinc"
// Teia que estala aberta, segura e se desfaz. par = (tempo 0..1, tamanho, semente, 0)
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; instance uniform vec4 par = vec4(0.0, 1.0, 0.0, 0.0);
void vertex() { float t = par.x; float e = par.y * (1.0 - exp(-t * 34.0) * cos(t * 90.0)); VERTEX *= e; float r = length(UV * 2.0 - 1.0); VERTEX.z -= r * r * 0.22 * par.y; VERTEX.y -= smoothstep(0.55, 1.0, t) * r * 0.5 * par.y; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p), a = atan(p.y, p.x) + par.z * 6.28318; float N = 13.0; float u = a / 6.28318 * N + 0.22 * sin(a * 3.0 + par.z * 20.0); float i = floor(u), fu = fract(u); float comp = 0.66 + 0.32 * sorte(i + par.z * 31.0); float px = fwidth(r) * 0.75 + 0.0012; float viva = 1.0 - exp(-par.x * 40.0);
	float raio = smoothstep(px * 1.8 + 0.0035, 0.0, min(fu, 1.0 - fu) * 6.28318 / N * r) * step(r, mix(comp, 0.66 + 0.32 * sorte(i + 1.0 + par.z * 31.0), step(0.5, fu))); float barriga = r + 0.085 * r * (1.0 - potz(abs(fu * 2.0 - 1.0), 2.0)) * -1.0; float v = potz(clamp(barriga, 0.0, 1.0), 0.82) * 8.5 + i / N; float esp = smoothstep(px * 9.0 + 0.030, 0.0, min(fract(v), 1.0 - fract(v)) ) * step(barriga, comp * 0.94); float gota = smoothstep(0.62, 0.80, texture(ruido, p * 1.7 + par.z).b);
	float n = texture(ruido, p * 0.5 + par.z).g; float rasga = smoothstep(0.62, 1.0, par.x); float al = max(raio, esp * 0.72) + exp(-r * r * 26.0) * 0.8; al *= smoothstep(rasga * 1.25 - 0.12, rasga * 1.25 + 0.02, n + 0.02) * viva * (1.0 - smoothstep(0.92, 1.0, par.x));
	ALBEDO = vec3(0.80, 0.90, 1.0) * (0.72 + 1.3 * gota + 1.4 * exp(-par.x * 14.0)); ALPHA = clamp(al * 0.92, 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
