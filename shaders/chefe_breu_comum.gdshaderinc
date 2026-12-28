#include "chefe_aranha_comum.gdshaderinc"
// Comum às peças do Breu. A luz: `luz` 0..1 (quanta bate nele), `foco` (de onde vem, no mundo). A luz chega primeiro de quem a carrega: veias e juntas, depois os grãos, depois a casca.
uniform float tempo = 0.0; uniform float luz = 0.0; uniform vec3 foco = vec3(0.0); uniform float pisca = 0.0; uniform float some = 0.0; uniform float morte = -1.0; uniform float forca_luz = 1.0;
vec3 quadro(vec3 n) { float a = 1.0 / max(1.0 + n.y, 1e-3); return nrm(vec3(1.0 - n.x * n.x * a, -n.x, -n.x * n.z * a)); } // a mesma conta de esculpe.quadro()
vec4 tres(sampler2D s, vec3 u, vec3 w) { return texture(s, u.zy) * w.x + texture(s, u.xz + 0.37) * w.y + texture(s, u.xy + 0.71) * w.z; }
// Cor da casca acesa: azul fundo onde é pouca, ciano no meio, quase branca no grão
vec3 ciano(float q) { vec3 c = mix(vec3(0.0, 0.110, 0.420), vec3(0.0, 0.440, 0.680), smoothstep(0.0, 0.40, q)); c = mix(c, vec3(0.01, 0.900, 0.880), smoothstep(0.30, 1.10, q)); return mix(c, vec3(0.55, 1.0, 0.95), smoothstep(1.1, 2.8, q)) * q; }
// Quanto a luz já tomou este ponto (0..1) e o lado: x = tomada, y = lado de lá
vec2 chega(vec3 wp, vec3 nw, float mancha) {
	vec3 l = foco - wp; float d = length(l); float t = clamp(luz * 1.45 - clamp(d / 34.0, 0.0, 1.0) * 0.42 * (1.0 - luz * luz * 0.75) - (1.0 - mancha) * 0.26 * (1.0 - luz * 0.6), 0.0, 1.0) * smoothstep(0.0, 0.03, luz);
	float lado = dot(nw, nrm(l)); return vec2(t, mix(0.09, 1.0, smoothstep(-0.55, 0.95, lado)) * (0.85 + 0.45 * exp(-d * d * 0.0055))); }
