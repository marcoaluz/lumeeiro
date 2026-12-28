shader_type spatial;
// Lombo de terra que anda: a forma viaja, mas a terra fica (textura presa ao mundo).
uniform sampler2D solo : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D solo_n : filter_linear_mipmap_anisotropic, repeat_enable; uniform float tempo = 0.0; uniform float sobe = 1.0; uniform float brilho = 1.0; uniform vec3 tinta : source_color = vec3(0.74, 0.70, 0.56); varying vec3 wp; varying float borda;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado rente à câmera
void vertex() { borda = CUSTOM0.w; float q = sin(tempo * 23.0 + VERTEX.x * 3.0) * sin(tempo * 17.0 + VERTEX.z * 2.0); VERTEX.y = VERTEX.y * sobe + q * 0.10 * sobe * (1.0 - borda) - (1.0 - sobe) * 0.6; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard; if (borda > 0.90 && h(floor(FRAGCOORD.xy)) < (borda - 0.90) * 10.0) discard;
	vec2 u = wp.xz * 0.16 + wp.y * vec2(0.05, 0.09); vec3 c = texture(solo, u).rgb; vec3 c2 = texture(solo, u * 2.7 + 0.3).rgb; vec2 r = texture(solo_n, u).rg - 0.5; vec3 N = nrm(NORMAL); NORMAL = nrm(N + nrm(TANGENT) * r.x * 1.2 + nrm(BINORMAL) * r.y * 1.2);
	ALBEDO = mix(c, c2, 0.45) * tinta * 1.5 * COLOR.r; ROUGHNESS = 0.96; SPECULAR = 0.15; AO = COLOR.a; AO_LIGHT_AFFECT = 0.7; EMISSION = vec3(0.0) * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
