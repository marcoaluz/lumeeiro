shader_type spatial;
uniform sampler2D casca : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D casca_n : filter_linear_mipmap_anisotropic; uniform float sobe = 1.0; varying vec3 pl;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { pl = VERTEX; VERTEX.y -= (1.0 - sobe) * 8.5; }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec4 a = texture(casca, UV); vec3 n = texture(casca_n, UV).rgb; vec3 c = a.rgb * vec3(0.92, 0.88, 0.82); vec3 lenho = vec3(0.30, 0.215, 0.14) * (0.45 + 0.8 * texture(casca, UV * vec2(3.0, 3.0)).a); c = mix(c, lenho, COLOR.b);
	float tufo = h(floor(pl.xz * 9.0 + pl.y * 7.0)); float m = smoothstep(0.35, 0.75, COLOR.g + (a.a - 0.4) * 0.7); c = mix(c, mix(vec3(0.035, 0.06, 0.02), vec3(0.12, 0.17, 0.05), tufo * a.a * 1.6), m * 0.85);
	ALBEDO = c * mix(0.3, 1.0, COLOR.r) * 1.05; ROUGHNESS = 0.93; SPECULAR = 0.2; AO = COLOR.r * mix(0.5, 1.0, a.a); AO_LIGHT_AFFECT = 0.4; NORMAL_MAP = n; NORMAL_MAP_DEPTH = 1.6;
	if (sobe < 0.999) { float q = h(floor(FRAGCOORD.xy)); if (q > sobe * 1.3) discard; }
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
