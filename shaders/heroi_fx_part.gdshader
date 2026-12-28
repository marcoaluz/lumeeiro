shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform bool risco = true;
void fragment() { vec2 p = UV * 2.0 - 1.0; float f = risco ? potz(max(1.0 - abs(p.x), 0.0), 2.0) * potz(max(1.0 - abs(p.y), 0.0), 1.2) * 2.4 : exp(-dot(p, p) * 9.0) * 1.8 * smoothstep(1.0, 0.7, length(p)); ALBEDO = COLOR.rgb * COLOR.a * f;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
