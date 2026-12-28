shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// O olhar do Urutau riscando a névoa: cone macio, quase invisível.
uniform float forca = 0.0; uniform float tempo = 0.0; uniform sampler2D fundo : hint_depth_texture, filter_nearest; varying vec3 pl; varying vec3 cl;
float h(vec3 p) { return fract(sin(dot(p, vec3(12.9, 78.2, 37.7))) * 43758.5); }
float rd(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y), mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z); }
void vertex() { pl = VERTEX; cl = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
void fragment() {
	// cone de comprimento 1 (z de 0 a -1) e raio 1 na boca: integra a densidade ao longo do raio da câmera
	vec3 d = pl - cl; float L = length(d); d /= L; float z = texture(fundo, SCREEN_UV).r; vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); float lim = length(vp.xyz / vp.w) / max(length(VERTEX), 0.001) * L; float fim = min(L, lim); float s = 0.0; float qa = d.x * d.x + d.y * d.y - d.z * d.z, qb = cl.x * d.x + cl.y * d.y - cl.z * d.z, qc = cl.x * cl.x + cl.y * cl.y - cl.z * cl.z; float ds = sqrt(max(qb * qb - qa * qc, 0.0)); float ini = qa > 0.0 ? clamp((-qb - ds) / qa, 0.0, L) : max(0.0, L - 0.8); fim = max(fim, ini); float j = h(vec3(FRAGCOORD.xy, 1.0));
	for (int i = 0; i < 14; i++) { float u = mix(ini, fim, (float(i) + j) / 14.0); vec3 p = cl + d * u; float e = -p.z; float r = length(p.xy) / max(e, 0.004); s += smoothstep(1.0, 0.15, r) * step(0.0, e) * step(e, 1.0) * potz(1.0 - e, 1.4) * smoothstep(0.0, 0.05, e) * (0.45 + 0.9 * rd(p * vec3(5.0, 5.0, 14.0) + vec3(0.0, tempo * 0.12, tempo * 0.2))); }
	ALBEDO = vec3(1.0, 0.68, 0.20) * s / 14.0 * min(fim - ini, 0.7) * forca;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
