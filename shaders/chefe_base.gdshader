shader_type spatial;
// Corpo por baixo das penas (escuro) com o papo aceso.
uniform float papo = 0.0; uniform float tempo = 0.0; uniform float brilho = 1.0;
varying float m;
void vertex() { m = CUSTOM0.x; }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard; ALBEDO = COLOR.rgb * 0.5; ROUGHNESS = 0.95; SPECULAR = 0.1; EMISSION = vec3(1.0, 0.36, 0.06) * papo * m * m * (2.2 + 0.6 * sin(tempo * 5.0)) * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
