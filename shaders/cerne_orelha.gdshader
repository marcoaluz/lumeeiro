shader_type spatial;
render_mode cull_disabled;
// Orelhas-de-pau grandes: COR rgb, a = quanto acende (os poros de baixo); UV2 = (1 embaixo, liso).
#include "res://shaders/cerne_comum.gdshaderinc"
uniform float some = 0.0; varying vec3 wp; varying float ac0;
void vertex() { ac0 = INSTANCE_CUSTOM.x; if (some > 0.0) VERTEX *= smoothstep(some, some * 0.75, distance(MODEL_MATRIX[3].xyz, olho)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 e2 = vec3(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz), dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz)); NORMAL = nrm(inverse(mat3(MODEL_MATRIX)) * nrm(mat3(MODEL_MATRIX) * (NORMAL / max(e2, vec3(1e-6))))); }
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec3 c = pow(cv.rgb, vec3(2.2)); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; float baixo = UV2.x; vec4 q = texture(ruido_t, wp.xz * 0.11 + ac0), q2 = texture(ruido_t, wp.xz * 0.55 + wp.y * 0.2); vec4 q3 = texture(ruido_t, wp.xz * 1.9); vec2 a = acorda(wp); vec2 sv = seiva_em(wp); float viva = max(a.x, sv.x); float hd = distance(wp, heroi);
	vec2 ce = UV * vec2(9.0); vec2 fc = fract(ce + vec2(0.0, 0.5 * step(1.0, mod(ce.x, 2.0)))) - 0.5; float poro = smoothstep(0.38, 0.20, length(fc)) * baixo * smoothstep(40.0, 14.0, distance(wp, olho)); c *= mix(0.65, 1.20, q2.r) * mix(0.75, 1.15, q.g); c = mix(c, c * 0.35, poro); c = desbota(c, clamp(0.3 + viva, 0.0, 1.0));
	float rz = q.r * 0.75 + q2.g * 0.5 - 0.78 - 1.2 * viva; float wr = smoothstep(0.0, 0.05, rz) * (1.0 - baixo); c = mix(c, vec3(0.010, 0.011, 0.014), wr); vec3 g = vec3(q3.r - 0.5, q3.g - 0.5, q3.b - 0.5); N = nrm(N + g * 0.35 * (1.0 - wr)); float p = pulsa(ac0);
	vec3 em = FOGO_FATUO * cv.a * baixo * (0.03 + 0.22 * poro) * mix(0.55, 1.2, viva) * p * (1.0 + 1.0 * smoothstep(9.0, 2.0, hd)) * (1.0 - 0.6 * sv.x) + OURO * cv.a * (0.35 + poro) * sv.x * 1.1 + OURO * a.y * 0.4 + vec3(1.0, 0.8, 0.45) * sv.y * 0.4; em += breu_brilho(N, VIEW, wp, q2.r) * wr; em *= 1.0 - 0.75 * breu;
	EMISSION = em; ALBEDO = c; NORMAL = N; ROUGHNESS = mix(mix(0.72, 0.88, baixo) - 0.12 * q2.b, 0.36, wr); SPECULAR = mix(0.32, 0.0, wr); BACKLIGHT = c * 0.25 * (1.0 - wr); AO = mix(1.0, 0.7, baixo);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
