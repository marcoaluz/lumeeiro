shader_type spatial;
render_mode cull_disabled, shadows_disabled;
#include "chefe_aranha_comum.gdshaderinc"
// Pelo em lâminas viradas para a câmera (Tecelã e Mariposa). TANGENT = direção do fio; UV = (raiz..ponta, sorteio); UV2 = (largura com sinal, comprimento).
instance uniform vec2 perto = vec2(0.0); instance uniform vec2 longe = vec2(0.0); // distância em que os fios brotam (x..y) e em que afinam até sumir (x..y); zero desliga
uniform float tempo = 0.0; uniform float pisca = 0.0; uniform float some = 0.0; uniform float murcha = 0.0; uniform vec3 sopro = vec3(0.0); uniform float eletrico = 0.0; uniform vec3 raiz = vec3(0.006, 0.008, 0.018); uniform float brilho_fio = 0.35; uniform float contra = 0.9; uniform float mole = 1.0; uniform vec3 calor = vec3(0.0); uniform float cor_forca = 1.0; uniform vec3 contorno = vec3(0.05, 0.07, 0.12); // luz fria na beira, para a silhueta se ler no escuro
varying float v_t; varying vec3 v_d; varying float v_c;
void vertex() {
	v_t = UV.x; v_c = UV.y; vec3 d = nrm(TANGENT); float comp = UV2.y, t = UV.x; vec3 p = VERTEX;
	p += (sopro + vec3(sin(tempo * 2.1 + UV.y * 40.0), sin(tempo * 1.7 + UV.y * 71.0), cos(tempo * 1.9 + UV.y * 53.0)) * 0.05 * mole) * comp * t * t; p += NORMAL * eletrico * comp * t * 0.55;
	vec3 cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; vec3 v = cam - p; float dist = length(v); vec3 lado = nrm(cross(d, v)); float px = dist * 1.2 / max(abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y, 1.0);
	float lar = max(abs(UV2.x) * 0.5 * (1.0 - 0.45 * t), px) * (1.0 - smoothstep(0.80, 1.0, t)); if (longe.y > 0.0) lar *= 1.0 - smoothstep(longe.x, longe.y, dist); if (perto.y > 0.0) lar *= smoothstep(perto.x, perto.y, dist); VERTEX = p + lado * lar * sign(UV2.x); v_d = (MODELVIEW_MATRIX * vec4(d, 0.0)).xyz; NORMAL = nrm(NORMAL + nrm(v) * 0.25);
}
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (poeira(some, FRAGCOORD.xy, v_c)) discard;
	vec3 c = mix(raiz, COLOR.rgb * cor_forca, smoothstep(0.05, 0.75, v_t)); float cz = dot(c, vec3(0.3, 0.55, 0.15)); c = mix(c, vec3(cz) * vec3(0.55, 0.55, 0.6), murcha); ALBEDO = c; float vel = potz(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.5);
	AO = mix(0.35, 1.0, v_t) * COLOR.a; AO_LIGHT_AFFECT = 0.8; ROUGHNESS = 0.6; SPECULAR = 0.3; EMISSION = (c * 0.8 + 0.04) * vel * v_t * contorno + calor * v_t * (0.25 + vel) + vec3(0.8, 0.88, 1.0) * pisca * (0.10 + 0.6 * vel) * v_t + vec3(0.55, 0.45, 1.0) * smoothstep(0.10, 0.0, abs(v_c - some)) * step(0.001, some) * 0.12;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
void light() { // fio: brilho em faixa ao longo do pelo e halo quando a luz vem de trás
	vec3 t = nrm(v_d); float tl = clamp(dot(t, LIGHT), -1.0, 1.0); float sl = sqrt(max(1.0 - tl * tl, 0.0)); float nl = clamp((dot(NORMAL, LIGHT) + 0.3) / 1.3, 0.0, 1.0); float th = clamp(dot(t, nrm(LIGHT + VIEW)), -1.0, 1.0); float sh = sqrt(max(1.0 - th * th, 0.0)); vec3 l = LIGHT_COLOR * min(ATTENUATION, 4.0);
	float tras = potz(clamp(dot(-LIGHT, VIEW), 0.0, 1.0), 5.0) * v_t; DIFFUSE_LIGHT += l * (nl * mix(0.55, 1.0, sl) * 0.33 + tras * contra); SPECULAR_LIGHT += l * nl * (potz(sh, 90.0) * 0.35 + potz(sh, 14.0) * 0.05) * brilho_fio * (0.15 + ALBEDO * 1.6) * v_t;
}
