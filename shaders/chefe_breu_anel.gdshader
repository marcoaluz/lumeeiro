shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled; // sem névoa: com alfa já multiplicado ela pintaria o quadrado inteiro
#include "chefe_aranha_comum.gdshaderinc"
// O anel de breu: muralha baixa de escuro que se abre rente ao chão, com a crista fria. UV = (volta, altura)
uniform sampler2D velho : filter_linear_mipmap, repeat_enable; uniform float raio = 1.0; uniform float forca = 0.0; uniform float alto = 8.5; uniform float tempo = 0.0;
varying float v_l;
void vertex() { float a = UV.x * 6.2831853; float h_ = UV.y; float r = raio * (1.0 + 0.0 * h_) - h_ * h_ * alto * 0.55; float y = h_ * alto * (0.75 + 0.35 * sin(a * 7.0 + tempo * 3.0) * h_); VERTEX = vec3(cos(a) * r, y - 0.4, sin(a) * r); v_l = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); }
void fragment() {
	float n = texture(velho, vec2(UV.x * 4.0, UV.y * 0.30 - tempo * 0.22)).r * 0.6 + texture(velho, vec2(UV.x * 9.0 + 0.3, UV.y * 0.7 - tempo * 0.5)).r * 0.4; float d = smoothstep(0.30, 0.62, n + (1.0 - UV.y) * 0.55 - 0.18) * smoothstep(1.0, 0.75, UV.y) * forca * smoothstep(0.8, 3.0, v_l); float cr = smoothstep(0.07, 0.0, abs(n + (1.0 - UV.y) * 0.55 - 0.50)) * smoothstep(1.0, 0.5, UV.y) * smoothstep(0.0, 0.25, UV.y);
	ALBEDO = clamp(vec3(0.002, 0.004, 0.008) * d + vec3(0.04, 0.42, 0.62) * cr * forca * 0.55, vec3(0.0), vec3(60.0)); ALPHA = clamp(d * 0.93, 0.0, 1.0); PREMUL_ALPHA_FACTOR = 1.0; } // LIMPA: positiva e limitada
