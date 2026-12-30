shader_type spatial;
render_mode cull_disabled, shadows_disabled;
#include "chefe_breu_comum.gdshaderinc"
// Cerdas e musgo seco em lâminas viradas para a câmera. TANGENT = direção do fio; UV = (raiz..ponta, sorteio); UV2 = (largura com sinal, comprimento); COLOR = cor da ponta
instance uniform vec2 longe = vec2(0.0); uniform vec3 sopro = vec3(0.0); uniform float eletrico = 0.0;
varying float v_t; varying float v_c; varying vec3 v_w; varying vec3 v_nw;
void vertex() {
	v_t = UV.x; v_c = UV.y; vec3 d = nrm(TANGENT); float comp = UV2.y, t = UV.x; vec3 p = VERTEX + (sopro + vec3(sin(tempo * 1.9 + UV.y * 40.0), sin(tempo * 1.5 + UV.y * 71.0), cos(tempo * 1.7 + UV.y * 53.0)) * 0.05) * comp * t * t + NORMAL * eletrico * comp * t * 0.6;
	vec3 cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; vec3 v = cam - p; float dist = length(v); float px = dist * 1.1 / max(abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y, 1.0); float lar = max(abs(UV2.x) * 0.5 * (1.0 - 0.55 * t), px) * (1.0 - smoothstep(0.80, 1.0, t)); if (longe.y > 0.0) lar *= 1.0 - smoothstep(longe.x, longe.y, dist);
	VERTEX = p + nrm(cross(d, v)) * lar * sign(UV2.x); v_w = (MODEL_MATRIX * vec4(p, 1.0)).xyz; v_nw = mat3(MODEL_MATRIX) * NORMAL; NORMAL = nrm(NORMAL + nrm(v) * 0.25); }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (poeira(max(some, 0.35 * smoothstep(0.35, 0.85, morte)), FRAGCOORD.xy, v_c)) discard;
	vec2 ch = chega(v_w, nrm(v_nw), 0.6); float vel = potz(1.0 - clamp(abs(dot(NORMAL, nrm(VIEW))), 0.0, 1.0), 2.0); ALBEDO = COLOR.rgb * mix(0.25, 1.0, v_t) * (1.0 - some); ROUGHNESS = 0.7; SPECULAR = 0.25; AO = mix(0.4, 1.0, v_t) * COLOR.a;
	EMISSION = vec3(0.02, 0.30, 0.38) * ch.x * ch.y * (0.05 + 0.35 * vel) * v_t * (1.0 - some) + vec3(0.6, 0.9, 1.0) * pisca * 0.2 * v_t;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
