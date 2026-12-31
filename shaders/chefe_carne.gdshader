shader_type spatial;
// A carne entre um gomo e outro da lacraia: escura, úmida, com pregas em volta. Fecha o vão quando o corpo dobra ou se ergue.
uniform float tempo = 0.0; uniform float brasa = 0.4; uniform vec3 cor = vec3(0.10, 0.022, 0.016); varying vec3 rp;
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado rente à câmera
void vertex() { rp = VERTEX; float a = atan(VERTEX.y, VERTEX.x); VERTEX += NORMAL * vec3(1.0, 1.0, 0.0) * (0.030 * sin(VERTEX.z * 34.0 + 0.5 * sin(a * 3.0))); }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float a = atan(rp.y, rp.x); float pr = 0.5 + 0.5 * sin(rp.z * 34.0 + 0.5 * sin(a * 3.0)); float fundo = 1.0 - pr; float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = cor * mix(0.25, 0.70, pr); ROUGHNESS = 0.42; SPECULAR = 0.55; CLEARCOAT = 0.4; CLEARCOAT_ROUGHNESS = 0.25; AO = mix(0.45, 1.0, pr); AO_LIGHT_AFFECT = 0.5;
	EMISSION = vec3(1.0, 0.24, 0.03) * fundo * fundo * brasa * 0.05 * (0.8 + 0.2 * sin(tempo * 5.0 + rp.z * 3.0)) * (0.4 + 0.6 * nv);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
