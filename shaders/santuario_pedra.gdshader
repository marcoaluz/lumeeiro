shader_type spatial;
render_mode cull_back;
// Pedra do santuário: a rocha e o musgo da própria terra, projetados dos três lados. COLOR.r escurece os cantos; COLOR.g é o veio de âmbar que corre pela pedra.
uniform sampler2D pedra_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D musgo_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D pedra_rel : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 tinta = vec3(1.0); uniform vec3 tinta_musgo = vec3(1.0); uniform float musgo = 1.0; uniform float vivo = 0.0; uniform float tempo = 0.0;
varying vec3 p0; varying vec3 n0;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); }
void vertex() { p0 = VERTEX; n0 = NORMAL; }
vec3 tri(sampler2D t, vec3 p, vec3 w) { return texture(t, p.zy).rgb * w.x + texture(t, p.xz).rgb * w.y + texture(t, p.xy).rgb * w.z; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 n = nrm(n0); vec3 w = n * n; w *= w; w /= max(w.x + w.y + w.z, 1e-4); vec3 p = p0 * 0.34; vec3 c = tri(pedra_cor, p, w) * tinta; vec3 r = tri(pedra_rel, p, w); float alto = dot(c, vec3(0.33));
	float m = smoothstep(0.30, 0.72, n.y + (0.45 - alto) * 0.7 + (r.x - 0.5) * 0.5) * musgo; vec3 mc = tri(musgo_cor, p * 1.7, w) * tinta_musgo; c = mix(c, mc, m);
	vec3 pv = p0 * 0.13; float ve = abs(texture(ruido, pv.xy + pv.zz * 0.7).r - 0.5); float veia = smoothstep(0.028, 0.004, ve) * COLOR.g * (1.0 - m * 0.8);
	ALBEDO = c * mix(0.35, 1.0, COLOR.r); ROUGHNESS = mix(0.82, 0.95, m); SPECULAR = 0.3; NORMAL = nrm(NORMAL + (VIEW_MATRIX * vec4((r.x - 0.5) * 0.55, 0.0, (r.y - 0.5) * 0.55, 0.0)).xyz); AO = COLOR.r; AO_LIGHT_AFFECT = 0.4;
	EMISSION = vec3(1.0, 0.42, 0.07) * veia * (0.12 + vivo * 0.62) * (0.85 + 0.15 * sin(tempo * 2.0 + p0.y * 3.0));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
