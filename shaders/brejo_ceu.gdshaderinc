// O céu do Brejo, dito num lugar só: o céu, a água que o espelha e a névoa usam as mesmas contas.
uniform vec3 lua_dir = vec3(0.30, 0.26, -0.92);
uniform vec3 horizonte : source_color = vec3(0.10, 0.24, 0.22);
uniform vec3 meio : source_color = vec3(0.05, 0.12, 0.12);
uniform vec3 zenite : source_color = vec3(0.01, 0.03, 0.04);
uniform vec3 chao : source_color = vec3(0.01, 0.03, 0.03);
uniform vec3 lua_cor : source_color = vec3(0.86, 0.95, 0.84);
uniform float lua_e = 1.0;
uniform float halo = 1.0;
uniform float energia = 1.0;
uniform float quente = 0.0;
uniform vec3 quente_cor : source_color = vec3(1.0, 0.55, 0.2);
float pt(float a, float b) { return pow(max(a, 0.0), b); }
vec3 ceu_base(vec3 d) {
	float y = d.y; float ml = max(dot(d, lua_dir), 0.0); vec3 c = mix(horizonte, meio, smoothstep(0.0, 0.30, y)); c = mix(c, zenite, smoothstep(0.20, 0.85, y)); c = mix(c, chao, smoothstep(0.02, -0.5, y));
	c += lua_cor * lua_e * halo * (pt(ml, 5.0) * 0.10 + pt(ml, 34.0) * 0.30); return c + quente_cor * quente * smoothstep(0.5, -0.1, y);
}
