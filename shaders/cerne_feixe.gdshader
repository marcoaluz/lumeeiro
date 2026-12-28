shader_type spatial;
// Fio de luar: um retângulo que gira em volta do próprio eixo para encarar a câmera. custom: raio, comprimento, acaso, força.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, depth_test_disabled, fog_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable; uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 luz_dir = vec3(0.2, 0.62, -0.76); uniform vec3 luz_cor : source_color = vec3(0.70, 0.86, 1.0); uniform float forca = 1.0; uniform float t = 0.0; uniform float apaga = 0.006;
varying float sem; varying vec3 vpos; varying float tapa; varying float fase; varying float comp;
void vertex() {
	vec3 pe = MODEL_MATRIX[3].xyz; float raio = INSTANCE_CUSTOM.x; comp = INSTANCE_CUSTOM.y; sem = INSTANCE_CUSTOM.z; vec3 cam = CAMERA_POSITION_WORLD; vec3 lado = nrm(cross(luz_dir, cam - (pe + luz_dir * comp * 0.3))); float a = mix(1.0, 0.34, UV.y); vec3 w = pe + luz_dir * (UV.y * comp - 3.0) + lado * (UV.x - 0.5) * 2.0 * raio * 1.25 * a; fase = 0.55 + 1.3 * potz(max(dot(nrm(w - cam), luz_dir), 0.0), 2.0); float d = length(cross(cam - pe, luz_dir)); tapa = smoothstep(raio * 0.4, raio * 2.4, d) * INSTANCE_CUSTOM.w; vec4 v = VIEW_MATRIX * vec4(w, 1.0); vpos = v.xyz; POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	float x = UV.x * 2.0 - 1.0; float n = texture(ruido_tex, vec2(x * 0.10 + sem * 7.0, UV.y * 0.55 + sem + t * 0.004)).b, n2 = texture(ruido_tex, vec2(x * 0.34 + sem * 3.0 - t * 0.003, UV.y * 0.05 + sem)).r; float perfil = potz(max(1.0 - x * x, 0.0), 2.6) * (0.40 + 0.95 * smoothstep(0.25, 0.8, n2)) * (0.55 + 0.7 * n); float longo = smoothstep(0.0, 0.05, UV.y) * mix(0.55, 1.35, UV.y) * smoothstep(1.0, 0.94, UV.y);
	float z = texture(depth_tex, SCREEN_UV).r; vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); float dz = -q.z / q.w + vpos.z; ALBEDO = luz_cor * forca * fase * exp(vpos.z * apaga); ALPHA = clamp(perfil * longo * tapa * smoothstep(0.0, 5.0, dz) * smoothstep(1.0, 9.0, -vpos.z), 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
