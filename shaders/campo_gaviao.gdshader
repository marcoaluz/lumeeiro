shader_type spatial;
// Só sombra: a silhueta do gavião planando lá em cima, na linha do sol. A sombra de verdade cai no chão, nas plantas, no herói e na bruma.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, ambient_light_disabled;
uniform sampler2D ave_tex : filter_linear_mipmap, repeat_disable; uniform float corte = 0.5; uniform float bate = 0.0;
void vertex() { float x = abs(UV.x * 2.0 - 1.0); VERTEX.x *= 1.0 - 0.10 * bate * x; VERTEX.z += 0.05 * bate * x * x; }
void fragment() { if (texture(ave_tex, UV).r < corte) discard; ALBEDO = vec3(0.0); }
