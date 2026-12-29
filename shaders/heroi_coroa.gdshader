shader_type spatial;
// a coroa do Besouro Rei: nasce de baixo para cima, e as gotas de âmbar acendem por último
#include "heroi_comum.gdshaderinc"
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); }
uniform sampler2D pele : filter_linear_mipmap_anisotropic, repeat_disable; uniform float cresce = 0.0; uniform float luz = 1.0; uniform float branco = 0.0;
varying float alto;
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); }
void vertex() { alto = clamp(VERTEX.y / 1.36, 0.0, 1.0); }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float sobe = cresce * 1.25 - alto; if (sobe < 0.0) discard;
	vec4 t = texture(pele, UV); float amb = smoothstep(0.15, 0.7, t.g); vec3 n = nrm(NORMAL); if (!FRONT_FACING) n = -n; NORMAL = n; float c = clamp(dot(n, VIEW), 0.0, 1.0); vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, n);
	float rug = mix(0.20, 0.42, t.b) * mix(1.0, 0.4, amb); vec3 ouro = vec3(1.0, 0.60, 0.20) * (0.40 + 0.75 * t.r); vec3 e = mata_em_volta(rw, rug * 0.8);
	ALBEDO = mix(ouro * 0.8, vec3(0.45, 0.13, 0.01), amb); METALLIC = 0.95 * (1.0 - amb); ROUGHNESS = rug; SPECULAR = 0.5;
	EMISSION = (dot(e, vec3(0.3, 0.5, 0.2)) * vec3(2.9, 1.42, 0.36) + vec3(1.0, 0.45, 0.08) * (0.06 + 0.30 * potz(1.0 - c, 2.0)) * luz) * (0.35 + 0.8 * t.r) * (1.0 - amb);
	EMISSION += amb * mix(vec3(1.0, 0.24, 0.015), vec3(1.0, 0.62, 0.20), potz(c, 2.0)) * (0.3 + 2.6 * luz * smoothstep(0.75, 1.0, cresce)) * (0.9 + 0.1 * sin(TIME * 2.3 + alto * 9.0));
	EMISSION += vec3(1.0, 0.72, 0.32) * 5.0 * smoothstep(0.10, 0.0, sobe) * step(cresce, 0.995) + vec3(1.0, 0.85, 0.6) * branco * 2.0;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
