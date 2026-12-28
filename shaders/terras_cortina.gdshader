shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "terras_fx.gdshaderinc"
// Parede baixa de luz em volta da marca: com a câmera rente ao chão ainda se lê o círculo. Mesmos dados da marca.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; varying flat vec4 v_c; varying float v_y;
void vertex() { v_c = INSTANCE_CUSTOM; float R = v_c.z, k = v_c.x; v_y = UV.y; VERTEX = vec3(VERTEX.x * R, (1.0 - UV.y) * (0.35 + 1.5 * k) * (0.6 + R * 0.12), VERTEX.z * R); }
void fragment() { float h = 1.0 - v_y, k = clamp(v_c.x, 0.0, 1.0); float n = texture(ruido, vec2(UV.x * 5.0 + v_c.w, h * 0.35 - TIME * 0.55)).b; float al = potz(max(1.0 - h, 0.0), 1.8) * (0.25 + 0.9 * n) * smoothstep(0.0, 0.15, k) * (0.20 + 0.42 * k); vec3 c = v_c.y < 0.5 ? vec3(1.0, 0.30, 0.05) : (v_c.y < 1.5 ? vec3(0.45, 0.50, 1.0) : (v_c.y < 2.5 ? vec3(0.15, 0.85, 0.75) : vec3(1.0, 0.60, 0.10))); ALBEDO = c * (1.2 + 1.2 * k); ALPHA = clamp(al, 0.0, 0.8);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
