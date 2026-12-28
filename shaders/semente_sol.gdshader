shader_type spatial;
#include "terras_fx.gdshaderinc"
// Gota de sol: ouro líquido com grãos que fervem e borda em brasa
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform float vida = 1.0; uniform float fase = 0.0; varying vec3 v_p;
void vertex() { v_p = VERTEX; float t = TIME * 1.6 + fase; VERTEX += NORMAL * 0.045 * (sin(t * 1.9 + VERTEX.y * 9.0) + sin(t * 2.7 + VERTEX.x * 11.0) * cos(t + VERTEX.z * 8.0)); float y = clamp(VERTEX.y / 0.5, -1.0, 1.0); VERTEX.xz *= 1.0 - 0.55 * smoothstep(0.1, 1.0, y); VERTEX.y += 0.34 * potz(max(y, 0.0), 2.0); }
void fragment() { vec3 n = nrm(NORMAL); float c = clamp(dot(n, VIEW), 0.0, 1.0); vec2 q = v_p.xy * 0.8 + v_p.z * vec2(0.6, 0.4) + fase; float g = texture(ruido, q + vec2(0.0, -TIME * 0.07)).g * 0.55 + texture(ruido, q * 1.9 + vec2(TIME * 0.05, TIME * 0.09)).b * 0.45; float ve = smoothstep(0.62, 0.40, g); ALBEDO = vec3(0.85, 0.42, 0.05); ROUGHNESS = 0.2; SPECULAR = 0.6; EMISSION = (mix(vec3(1.0, 0.36, 0.03), vec3(1.0, 0.80, 0.36), clamp(ve * 0.6 + potz(c, 1.6) * 0.7, 0.0, 1.0)) * (0.55 + 2.1 * potz(c, 1.3) * (0.55 + 0.7 * ve)) + vec3(1.0, 0.40, 0.05) * potz(1.0 - c, 2.0) * 1.1) * vida;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.05, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
