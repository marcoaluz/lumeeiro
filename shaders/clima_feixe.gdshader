shader_type spatial;
// Feixe de luar barato: um retângulo que gira em torno do próprio eixo para encarar a câmera. É o que sustenta os raios na qualidade 0.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "res://shaders/clima_comum.gdshaderinc"
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 luz_dir = vec3(0.24, 0.55, -0.8);
uniform vec3 luz_cor : source_color = vec3(0.7, 0.85, 1.0);
uniform float forca = 1.0;
uniform float comp = 105.0;
uniform float t = 0.0;
uniform float apaga = 0.012;
varying float fase; varying float sem; varying vec3 vpos; varying float tapa;
void vertex() {
	vec3 pe = MODEL_MATRIX[3].xyz; float raio = INSTANCE_CUSTOM.x; sem = INSTANCE_CUSTOM.y; vec3 cam = CAMERA_POSITION_WORLD; vec3 meio = pe + luz_dir * comp * 0.3; vec3 lado = nrm(cross(luz_dir, cam - meio));
	vec3 w = pe + luz_dir * (UV.y * comp - 5.0) + lado * (UV.x - 0.5) * 2.0 * raio * 1.35; vec3 vd = nrm(w - cam); fase = 0.35 + 1.5 * potz(max(dot(vd, luz_dir), 0.0), 2.0);
	float d = length(cross(cam - pe, luz_dir)); tapa = smoothstep(raio * 0.5, raio * 2.6, d) * smoothstep(260.0, 120.0, distance(cam, pe)) * INSTANCE_CUSTOM.z * (1.0 - copa_ave_em(copa_ponto(pe, luz_dir)));
	vec4 v = VIEW_MATRIX * vec4(w, 1.0); vpos = v.xyz; POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	float x = UV.x * 2.0 - 1.0; float n = texture(ruido_tex, vec2(x * 0.16 + sem * 7.0, UV.y * 0.05 + sem + t * 0.002)).b; float n2 = texture(ruido_tex, vec2(x * 0.42 + sem * 3.0 - t * 0.003, UV.y * 0.02 + sem)).r;
	float perfil = potz(max(1.0 - x * x, 0.0), 1.6) * (0.35 + 0.9 * smoothstep(0.25, 0.8, n2)) * (0.6 + 0.6 * n);
	float comprido = smoothstep(0.0, 0.10, UV.y) * smoothstep(1.0, 0.25, UV.y);
	float z = texture(depth_tex, SCREEN_UV).r; vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); float dz = -q.z / q.w + vpos.z; 
	ALBEDO = luz_cor * forca * fase * exp(vpos.z * apaga); ALPHA = clamp(perfil * comprido * tapa * smoothstep(0.0, 7.0, dz) * smoothstep(1.0, 9.0, -vpos.z), 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
