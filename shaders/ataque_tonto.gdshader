shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Estrelinha de quem ficou tonto. COLOR.a é a força
void fragment() {
	vec2 q = (UV - 0.5) * 2.0; float r = length(q), a = atan(q.y, q.x) + 1.5708; float p = abs(fract(a / TAU * 5.0) - 0.5) * 2.0; float borda = mix(0.34, 0.86, p * p); float f = smoothstep(borda + 0.08, borda - 0.06, r) * 2.2 + exp(-r * 4.0) * 1.2; f *= smoothstep(1.0, 0.7, r);
	ALBEDO = COLOR.rgb * f * COLOR.a;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
