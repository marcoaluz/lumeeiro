shader_type spatial;
render_mode cull_disabled;
#include "heroi_comum.gdshaderinc"
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;  vec3 n = FRONT_FACING ? NORMAL : -NORMAL; NORMAL = n; float c = clamp(dot(n, VIEW), 0.0, 1.0); vec3 f = mix(COLOR.rgb, cor_pelicula(c, COLOR.r) * 0.8, COLOR.g > 0.98 ? 1.0 : 0.0); ALBEDO = f; METALLIC = 0.7; ROUGHNESS = 0.3; EMISSION = mata_em_volta(mat3(INV_VIEW_MATRIX) * reflect(-VIEW, n), 0.25) * f; ALPHA = COLOR.a; ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
