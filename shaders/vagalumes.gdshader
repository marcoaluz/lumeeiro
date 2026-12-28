shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;
// Os vaga-lumes da abertura: cada um passeia, pisca no seu ritmo e pertence a uma flor (INSTANCE_CUSTOM.y); quando a flor morre, eles se apagam um por um.
uniform float viva[6];   // 0..4 flores, 5 os que andam soltos pela mata
uniform float relogio = 0.0;
varying float luz;
void vertex() {
	vec4 s = INSTANCE_CUSTOM; float t = relogio * (0.55 + 0.5 * s.x); int g = int(clamp(s.y * 6.0, 0.0, 5.0)); float f = s.z * 40.0;
	vec3 o = MODEL_MATRIX[3].xyz + vec3(sin(t * 0.7 + f) * 2.6 + sin(t * 1.9 + f * 1.7) * 0.8, sin(t * 0.9 + f * 2.3) * 1.1 + sin(t * 2.3 + f) * 0.35, cos(t * 0.6 + f * 1.3) * 2.6 + cos(t * 2.1 + f * 0.7) * 0.8);
	float pisca = smoothstep(-0.55, 0.35, sin(relogio * (0.9 + 1.3 * s.w) + f * 3.0)); luz = smoothstep(s.x, s.x + 0.08, viva[g] * 1.08) * (0.12 + 0.88 * pisca);
	float d = distance(o, CAMERA_POSITION_WORLD); luz *= smoothstep(0.8, 3.0, d); mat4 m = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(o, 1.0)); VERTEX *= (0.55 + 0.5 * s.w) * mix(1.0, 2.4, smoothstep(15.0, 110.0, d)) * step(0.004, luz); MODELVIEW_MATRIX = VIEW_MATRIX * m;
}
void fragment() { float r = length(UV - 0.5) * 2.0; float g = max(0.0, 1.0 - r); ALBEDO = clamp(vec3(1.0, 0.80, 0.30) * (g * g * g * 0.55 + exp(-r * r * 80.0) * 2.6) * luz, vec3(0.0), vec3(60.0)); }
