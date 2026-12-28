// luz por dentro da casca: na troca (fresta até 0,55) e no sacrifício (fresta e branco até 1). Precisa de heroi_comum e potz() antes.
uniform float fresta = 0.0; uniform float branco = 0.0;
const vec3 LUZ_CHEIA = vec3(3.3, 2.9, 2.25);
vec3 clareia(vec3 e, vec3 q, vec3 w, float c) {
	if (fresta < 0.001 && branco < 0.001) return e;
	vec4 a = tri(racha_tex, q, w); float s = smoothstep(a.g - 0.12, a.g + 0.10, fresta * 1.35); float larg = 0.10 + 0.10 * fresta + 0.9 * branco * branco; float g = 1.0 - smoothstep(larg * 0.35, larg, a.r); float fi = (1.0 - smoothstep(0.04, 0.16 + 0.5 * branco, a.b)) * smoothstep(0.35, 0.9, fresta); float r = max(g, fi * 0.6) * s; float aura = potz(1.0 - a.r, 3.0) * s;
	vec3 quente = mix(vec3(1.0, 0.50, 0.12), vec3(1.0, 0.86, 0.62), clamp(fresta * 0.5 + branco, 0.0, 1.0));
	e += quente * r * (4.2 + 3.0 * branco) + vec3(1.0, 0.34, 0.05) * aura * (0.9 + 0.6 * branco) + vec3(1.0, 0.62, 0.28) * branco * (0.25 + 1.6 * potz(1.0 - c, 2.0));
	return mix(e, LUZ_CHEIA, smoothstep(0.55, 1.0, branco));
}
