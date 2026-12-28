shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;
// "uma por uma, pequenas luzes levantaram voo"
uniform float k = 0.0; varying float vida;
void vertex() {
	vec4 s = INSTANCE_CUSTOM; float t = max(0.0, k - s.x * 9.0); vec3 o = MODEL_MATRIX[3].xyz + vec3(sin(t * (0.5 + s.y) + s.z * 40.0) * 3.5, t * (1.6 + 2.4 * s.y), cos(t * (0.4 + s.z) + s.y * 40.0) * 3.5);
	vida = smoothstep(0.0, 1.2, t) * (0.6 + 0.4 * sin(TIME * (2.0 + 3.0 * s.z) + s.w * 20.0)); mat4 m = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(o, 1.0)); VERTEX *= 0.8 + 1.2 * s.w; MODELVIEW_MATRIX = VIEW_MATRIX * m;
}
void fragment() { float r = length(UV - 0.5) * 2.0; float g = max(0.0, 1.0 - r); ALBEDO = vec3(1.0, 0.78, 0.30) * (g * g * g * 0.7 + exp(-r * r * 70.0) * 2.2) * vida;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
