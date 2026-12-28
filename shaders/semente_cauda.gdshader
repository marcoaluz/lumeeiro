shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "terras_fx.gdshaderinc"
// Cauda de luz entre dois pontos do mundo: cabeca (xyz, largura) -> ponta (xyz, força)
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; instance uniform vec4 cabeca = vec4(0.0); instance uniform vec4 ponta = vec4(0.0, 1.0, 0.0, 0.0); uniform vec3 cor : source_color = vec3(0.7, 0.8, 1.0); uniform vec3 miolo : source_color = vec3(1.0);
void vertex() { float u = UV.y; vec3 d = ponta.xyz - cabeca.xyz; vec3 p = cabeca.xyz + d * u; vec3 s = nrm(cross(d, p - CAMERA_POSITION_WORLD)); float dist = distance(p, CAMERA_POSITION_WORLD); p += s * (UV.x - 0.5) * 2.0 * max(cabeca.w * (1.0 - 0.75 * u), dist * 0.0022); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0); }
void fragment() { float x = clamp(1.0 - abs(UV.x * 2.0 - 1.0), 0.0, 1.0); float n = texture(ruido, vec2(UV.x * 0.5, UV.y * 1.6 - TIME * 1.8)).b; float f = potz(x, 1.7) * potz(max(1.0 - UV.y, 0.0), 1.5); float nuc = potz(x, 7.0) * potz(max(1.0 - UV.y, 0.0), 2.4); ALBEDO = mix(cor, miolo, clamp(nuc * 1.3, 0.0, 1.0)) * (1.0 + 2.6 * nuc + 0.7 * n); ALPHA = clamp((f * (0.35 + 0.8 * n) + nuc) * ponta.w, 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
