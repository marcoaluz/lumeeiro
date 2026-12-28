shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;
// Brilho fraco em volta de cada inimigo: no breu, dá para ver quem vem. Cresce quando ele prepara o golpe.
varying vec4 cor;
void vertex() { cor = COLOR; mat4 m = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); float e = length(MODEL_MATRIX[0].xyz); float d = distance(MODEL_MATRIX[3].xyz, CAMERA_POSITION_WORLD); VERTEX *= e * mix(0.8, 1.6, smoothstep(12.0, 60.0, d)); MODELVIEW_MATRIX = VIEW_MATRIX * m; }
void fragment() { float r = length(UV - 0.5) * 2.0; float g = max(0.0, 1.0 - r); ALBEDO = cor.rgb * (g * g * g * 0.55 + exp(-r * r * 60.0) * 0.8) * cor.a;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
