// O céu da Copa dito num lugar só: o céu e o mar de nuvens usam as mesmas contas.
uniform vec3 lua_dir = vec3(-0.28, 0.36, -0.89);
uniform vec3 sol_dir = vec3(0.76, 0.1, -0.64);
uniform vec3 horizonte : source_color = vec3(0.20, 0.26, 0.42);
uniform vec3 meio : source_color = vec3(0.06, 0.09, 0.22);
uniform vec3 zenite : source_color = vec3(0.01, 0.02, 0.08);
uniform vec3 chao : source_color = vec3(0.30, 0.36, 0.52);
uniform vec3 lua_cor : source_color = vec3(0.80, 0.88, 1.0);
uniform vec3 sol_cor : source_color = vec3(1.0, 0.70, 0.40);
uniform vec3 rosa : source_color = vec3(0.98, 0.50, 0.44);
uniform float lua_e = 1.0;
uniform float halo = 1.0;
uniform float sol = 0.0;                    // 0 noite .. 1 sol nascido
uniform float energia = 1.0;
uniform float quente = 0.0;
uniform vec4 raios[4];                      // relâmpagos: x, z, força de agora, acaso
float pt(float a, float b) { return pow(max(a, 0.0), b); }
vec2 rumo(vec2 v) { return v / max(length(v), 1e-4); }
vec3 ceu_base(vec3 d) {
	float y = d.y; float ml = max(dot(d, lua_dir), 0.0), ms = max(dot(d, sol_dir), 0.0); float lado = dot(rumo(d.xz), rumo(sol_dir.xz)) * 0.5 + 0.5;
	vec3 c = mix(horizonte, meio, smoothstep(-0.02, 0.26, y)); c = mix(c, zenite, smoothstep(0.16, 0.80, y)); c += lua_cor * lua_e * halo * (pt(ml, 4.0) * 0.045 + pt(ml, 24.0) * 0.12) * (1.0 - sol);
	// aurora: ouro no sol, rosa em cinta, lilás do lado oposto
	if (sol > 0.001) { float faixa = exp(-pt(max(y + 0.01, 0.0) * 3.6, 1.3)); c += (rosa * faixa * mix(0.16, 0.62, lado * lado) + vec3(0.42, 0.30, 0.55) * exp(-pt(abs(y - 0.16) * 6.0, 2.0)) * (1.0 - lado) * 0.35 + sol_cor * (pt(ms, 5.0) * 0.34 + pt(ms, 28.0) * 0.45)) * sol; }
	return c + vec3(1.0, 0.62, 0.25) * quente * smoothstep(0.35, -0.05, y);
}
