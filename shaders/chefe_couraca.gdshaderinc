// Couraça de inseto dos chefes da mata (Louva e Lacraia): os mesmos poros, película e reflexo da casca do Lumeeiro, na medida deles. Precisa de nrm() e potz() antes.
#include "heroi_comum.gdshaderinc"
// p, n em repouso. Poros miúdos por cima de covas largas; devolve a normal em repouso
vec3 couraca(vec3 p, vec3 n, float esc, float f, out float cav, out float rug) {
	vec3 w = pesos(n); float c2, r2; vec3 a = relevo(p * esc, n, w, f, cav, rug); vec3 b = relevo(p * esc * 0.37 + 3.1, n, w, f * 0.8, c2, r2); cav *= mix(1.0, c2, 0.6); rug = 0.5 * (rug + r2); return nrm(a + b - n); }
// luz da mata devolvida pela casca: rw = reflexo no mundo, nl = normal lisa na tela, nv = normal com relevo · olhar
vec3 espelho(vec3 rw, vec3 nm, vec3 tinta, float rug, float nv) { float fr = potz(1.0 - nv, 5.0); float hor = clamp(1.0 + dot(rw, nm), 0.0, 1.0); return (mata_em_volta(rw, rug * 0.85) * tinta + mata_em_volta(rw, 0.12) * (0.03 + 0.45 * fr)) * hor * hor; }
