shader_type spatial;
render_mode cull_disabled;
// A gaiola de resina preta. k 0 inteira; racha com luz até 0,82; daí a 1 os cacos voam e somem. CUSTOM0 = centro do caco e acaso; CUSTOM1.x = 1 no cordão que a segura.
#include "res://shaders/cerne_comum.gdshaderinc"
uniform float k = 0.0; uniform float brilho = 0.0; varying vec3 wp; varying vec3 lp; varying float voa; varying float rn;
void vertex() {
	vec3 c = CUSTOM0.xyz; rn = CUSTOM0.w; float preso = CUSTOM1.x; lp = VERTEX; voa = smoothstep(0.82, 1.0, k); float tr = smoothstep(0.35, 0.82, k); vec3 d = nrm(c); vec3 v = VERTEX - c; float s = sin(voa * (3.0 + rn * 7.0) * (1.0 - preso)), co = cos(voa * (3.0 + rn * 7.0) * (1.0 - preso)); v = mix(v, vec3(v.x * co - v.y * s, v.x * s + v.y * co, v.z), step(0.001, voa)); v *= mix(1.0 - voa * voa * 0.85, 1.0, preso);
	vec3 sai = d * ((0.10 + 0.14 * rn) * tr + voa * (7.0 + 12.0 * rn)) - vec3(0.0, 1.0, 0.0) * voa * voa * (6.0 + 8.0 * rn); sai = mix(sai, vec3(0.0, voa * 26.0, 0.0), preso); vec3 treme = vec3(sin(relogio * 31.0 + rn * 60.0), sin(relogio * 27.0 + rn * 33.0), sin(relogio * 35.0 + rn * 71.0)) * 0.035 * tr * (1.0 - voa); VERTEX = c + v + sai + treme * (1.0 - preso); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec4 q = texture(ruido_t, lp.xy * 0.31 + lp.z * 0.17), q2 = texture(ruido_t, lp.zy * 0.9 + lp.x * 0.5); if (voa > 0.0 && q2.r * 0.7 + rn * 0.3 < voa * 1.15 - 0.30) discard;
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL; N = nrm(N + (q2.rgb - 0.5) * 0.40); vec3 no = (VIEW_MATRIX * vec4(nrm(-lp + vec3(0.0, 0.01, 0.0)), 0.0)).xyz; float den = clamp(dot(N, no), 0.0, 1.0) * exp(-max(length(lp) - 3.0, 0.0) / 2.5);
	float ra = potz(1.0 - abs(q.g - 0.5) * 2.0, mix(60.0, 9.0, k)) + potz(1.0 - abs(q2.b - 0.5) * 2.0, mix(80.0, 16.0, k)); float f = ra * smoothstep(0.02, 0.45, k) * exp(-max(lp.y - 4.0, 0.0) / 3.0); vec3 pv = vec3(0.80, 1.0, 0.36);
	EMISSION = breu_brilho(N, VIEW, wp, q2.r) * 1.5 + pv * den * brilho * 0.12 + mix(pv, vec3(1.0, 0.86, 0.45), 0.5) * f * (0.4 + brilho) * (0.55 + 3.2 * smoothstep(0.72, 0.92, k)); ALBEDO = vec3(0.012, 0.012, 0.015); NORMAL = N; ROUGHNESS = 0.36; SPECULAR = 0.0;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
