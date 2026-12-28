shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;
// Paina acesa: fios finos que saem do caroço e respiram
uniform float vida = 1.0; varying float raio;
instance uniform float fase = 0.0;
void vertex() {
	float r = length(VERTEX); raio = clamp(r / 1.15, 0.0, 1.0); vec3 d = VERTEX / max(r, 0.001);
	VERTEX += vec3(sin(TIME * 1.3 + fase + d.y * 4.0), cos(TIME * 1.1 + fase + d.x * 5.0), sin(TIME * 0.9 + fase + d.z * 4.0)) * 0.07 * raio * raio; VERTEX *= 0.94 + 0.06 * sin(TIME * 2.2 + fase);
}
void fragment() {
	float borda = clamp(1.0 - abs(UV.x * 2.0 - 1.0), 0.0, 1.0); /* o antisserrilhado extrapola a UV: sem o limite, a luz fica negativa */ float tufo = smoothstep(0.80, 1.0, raio); float a = borda * mix(0.30, 1.0, tufo) * (1.0 - smoothstep(0.97, 1.0, UV.y) * 0.7);
	ALBEDO = mix(vec3(1.0, 0.56, 0.18), vec3(1.0, 0.84, 0.55), tufo) * a * (1.5 + 2.3 * tufo) * vida;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
