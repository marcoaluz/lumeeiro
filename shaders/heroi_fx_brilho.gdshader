shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D prof : hint_depth_texture, filter_nearest;
instance uniform vec4 cor = vec4(1.0, 0.45, 0.10, 1.0); instance uniform vec4 par = vec4(1.0, 0.0, 0.0, 1.0); // tamanho, forma (0 clarão 1 estrela 2 anel), semente, plano (1 vira para a câmera, 0 usa o nó)
varying float v_z;
void vertex() { vec3 c = MODEL_MATRIX[3].xyz; if (par.w > 0.5) { vec3 x = INV_VIEW_MATRIX[0].xyz, y = INV_VIEW_MATRIX[1].xyz; VERTEX = (inverse(MODEL_MATRIX) * vec4(c + (x * VERTEX.x + y * VERTEX.y) * par.x, 1.0)).xyz; } else { VERTEX *= par.x; } v_z = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p), a = atan(p.y, p.x); float f;
	if (par.y < 0.5) { f = potz(max(1.0 - r, 0.0), 2.6) * 0.55 + 0.10 * exp(-r * r * 40.0) * smoothstep(1.0, 0.8, r) * 6.0; }
	else if (par.y < 1.5) { float n = texture(ruido, vec2(a * 0.95 + par.z, par.z * 0.37)).b; float ra = potz(clamp(n * 1.5 - 0.35, 0.0, 1.0), 3.0); f = potz(max(1.0 - r, 0.0), 3.0) * 0.8 + ra * potz(max(1.0 - r, 0.0), 1.6) * 1.8 + exp(-r * r * 60.0) * 2.0; }
	else { float n = texture(ruido, vec2(a * 0.477 + par.z, r * 0.25)).g; float d = abs(r - 0.84 - (n - 0.5) * 0.10); f = smoothstep(0.12, 0.0, d) * (0.35 + 0.9 * n) + smoothstep(0.03, 0.0, d) * 1.4 + 0.10 * smoothstep(0.84, 0.3, 1.0 - r) * step(r, 0.84); f *= smoothstep(1.0, 0.95, r); }
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(prof, SCREEN_UV).r, 1.0); float dz = v_z - q.z / q.w; f *= mix(smoothstep(0.0, 0.35 + 0.25 * par.x, dz), 1.0, 0.25); ALBEDO = cor.rgb * cor.a * f;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
