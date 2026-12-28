shader_type spatial;
// O âmbar do lampião grande, com a chama lá dentro. Coordenadas do próprio nó: eixo em x = z = 0, chama em y 7. acesa 0 apagado e empoeirado .. 1 aceso.
#include "res://shaders/cerne_comum.gdshaderinc"
uniform float acesa = 0.0; uniform float vida = 1.0; uniform float fase = 0.0;
varying vec3 wp; varying vec3 lp; varying vec3 lo;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; lp = VERTEX; lo = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec3 V = VIEW; vec4 g = texture(ruido_t, vec2(atan(lp.z, lp.x) * 0.32, lp.y * 0.16)); vec3 N = nrm(NORMAL + (g.rgb - 0.5) * 0.18); float nv = clamp(dot(N, V), 0.0, 1.0); vec3 rd = nrm(lp - lo); vec3 no = nrm(vec3(lp.x, (lp.y - 7.0) * 0.4, lp.z)); vec3 rf = refract(rd, no, 0.80); if (dot(rf, rf) < 0.01) rf = rd;
	float esp = clamp(-2.0 * dot(rf.xz, lp.xz) / max(dot(rf.xz, rf.xz), 0.05), 0.2, 3.4); float br = 0.0; float nuc = 0.0; float dt = esp / 12.0; float tt = relogio * 1.6 + fase;
	for (int i = 0; i < 12; i++) { vec3 p = lp + rf * (float(i) + 0.5) * dt; float y = p.y - 6.1; float o = texture(ruido_t, vec2(p.x * 0.16 + p.z * 0.11 + fase, p.y * 0.12 - tt * 0.13)).r - 0.5; vec2 q = p.xz + vec2(o, texture(ruido_t, vec2(p.z * 0.15 + 0.4, p.y * 0.13 - tt * 0.15)).g - 0.5) * smoothstep(0.0, 2.2, y) * 0.9; float ra = 0.52 * smoothstep(-0.25, 0.45, y) * potz(max(1.0 - y / 2.6, 0.0), 0.85) + 0.02; float d = length(q) / ra; float f = smoothstep(1.0, 0.25, d) * step(-0.3, y) * step(y, 2.6); br += f * dt; nuc += exp(-dot(p.xz, p.xz) * 0.9 - (p.y - 7.0) * (p.y - 7.0) * 0.45) * dt; }
	float ac = acesa * mix(0.55, 1.0, vida); vec3 abs_ = exp(-vec3(0.10, 0.42, 1.35) * esp); vec2 sv = seiva_em(wp); float hd = distance(wp, heroi); float po = smoothstep(0.35, 0.75, g.a + 0.25 * smoothstep(6.5, 5.0, lp.y)) * (1.0 - 0.75 * acesa);
	vec3 em = vec3(1.0, 0.50, 0.12) * abs_ * (0.03 + 0.35 * heroi_e * exp(-hd / 6.0)) * (1.0 - po * 0.6) + (vec3(1.0, 0.78, 0.40) * br * 9.0 + vec3(1.0, 0.50, 0.13) * nuc * 1.7 + vec3(1.0, 0.44, 0.10) * (0.55 + 0.5 * g.r) * (0.35 + 0.65 * (1.0 - nv))) * ac + OURO * sv.x * 0.5;
	EMISSION = em * (1.0 - 0.7 * breu) + vec3(1.0, 0.8, 0.5) * potz(1.0 - nv, 4.0) * (0.05 + 0.5 * ac); ALBEDO = mix(vec3(0.10, 0.040, 0.010), vec3(0.16, 0.14, 0.11), po); NORMAL = N; ROUGHNESS = mix(0.28, 0.65, po); SPECULAR = 0.45;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
