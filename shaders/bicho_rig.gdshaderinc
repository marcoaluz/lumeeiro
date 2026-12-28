// Esqueleto dos bichos das quatro terras: peça, pivôs e eixos vêm nos atributos (ver ferramentas/terras/bichos_base.py); a pose vem por instância.
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
instance uniform vec4 perna1 : instance_index(0) = vec4(0.0); // quadril, joelho, avanço, passo
instance uniform vec4 perna2 : instance_index(1) = vec4(0.0);
instance uniform vec4 perna3 : instance_index(2) = vec4(0.0);
instance uniform vec4 perna4 : instance_index(3) = vec4(0.0);
instance uniform vec4 tronco : instance_index(4) = vec4(0.0); // abdômen (sobe, vira), cabeça (sobe, vira)
instance uniform vec4 abre : instance_index(5) = vec4(0.0);   // dobradiças 7, 8, 9; pelo arrepiado
instance uniform vec4 luz : instance_index(6) = vec4(0.0);    // calor, dano, morre, elite
instance uniform vec4 vivo : instance_index(7) = vec4(0.0);   // tremor, fase, relógio do passo, fitas ao vento
instance uniform vec4 asa : instance_index(8) = vec4(0.6, 0.15, 0.0, 1.0);  // amplitude, ângulo médio, zumbido visível, alfa
instance uniform vec4 asa2 : instance_index(9) = vec4(0.0, 0.0, 0.25, 0.0); // recolhe a da frente, recolhe a de trás, torção, rastro
mat3 giro(vec3 e, float a) { float s = sin(a), c = cos(a), k = 1.0 - c; return mat3(vec3(e.x * e.x * k + c, e.y * e.x * k + e.z * s, e.z * e.x * k - e.y * s), vec3(e.x * e.y * k - e.z * s, e.y * e.y * k + c, e.z * e.y * k + e.x * s), vec3(e.x * e.z * k + e.y * s, e.y * e.z * k - e.x * s, e.z * e.z * k + c)); }
mat3 posa(inout vec3 p, vec4 k0, vec4 k1, vec4 k2, float relogio) {
	mat3 r = mat3(1.0); int cod = int(k0.w + 0.5); vec3 piv = k0.xyz; float lado = piv.x < 0.0 ? -1.0 : 1.0;
	if (cod >= 1 && cod <= 4) {
		vec4 q = cod == 1 ? perna1 : (cod == 2 ? perna2 : (cod == 3 ? perna3 : perna4)); float f = vivo.z + float(cod) * 3.1416 + (lado > 0.0 ? 0.0 : 3.1416) + float(cod) * 0.35; float sobe = max(0.0, cos(f)); float bal = 0.05 * sin(relogio * 3.1 + float(cod) * 1.9 + lado + vivo.y);
		float morto = luz.z; vec3 ex = nrm(k2.xyz); mat3 a = giro(ex, (q.y + q.w * sobe * 0.5 + morto * 1.0 + bal) * k1.w); p = a * (p - k1.xyz) + k1.xyz; mat3 b = giro(vec3(0.0, 1.0, 0.0), lado * (q.z + q.w * sin(f) * 0.45)) * giro(ex, q.x - q.w * sobe * 0.45 + bal * 0.6 + morto * 0.5); p = b * (p - piv) + piv; r = b * a;
	} else if (cod == 5) { r = giro(vec3(0.0, 1.0, 0.0), tronco.w) * giro(vec3(1.0, 0.0, 0.0), tronco.z); p = r * (p - piv) + piv; }
	else if (cod == 6 || cod == 10) { // arco: abdômen e fitas
		vec2 d = tronco.xy; float w = k2.w; if (cod == 10) { float o = relogio * 5.0 + k1.w * 21.0; d = vec2(sin(o - w * 3.0), cos(o * 0.8 - w * 2.6)) * 0.55 * (1.0 - 0.6 * vivo.w) + tronco.xy; }
		float an = length(d), L = k1.z; if (an > 0.0005) { vec3 e = vec3(d / an, 0.0); vec3 lat = cross(e, vec3(0.0, 0.0, 1.0)); float x = an * w; vec3 cen = vec3(0.0, 0.0, L * w); vec3 off = p - piv - cen; r = giro(e, x); p = piv + vec3(0.0, 0.0, L * sin(x) / an) + lat * (L * (1.0 - cos(x)) / an) + r * off; } if (cod == 10) { p.z = mix(p.z, p.z * 1.25, vivo.w); }
	} else if (cod >= 7 && cod <= 9) { float a = (cod == 7 ? abre.x : (cod == 8 ? abre.y : abre.z)) * k1.w; r = giro(nrm(k2.xyz), a); p = r * (p - piv) + piv; }
	else if (cod == 11) { float w = k2.w; mat3 h = giro(vec3(0.0, 1.0, 0.0), tronco.w) * giro(vec3(1.0, 0.0, 0.0), tronco.z); r = giro(vec3(1.0, 0.0, 0.0), (0.10 * sin(relogio * 4.3 + vivo.y + lado) - 0.35 * luz.x) * w) * giro(vec3(0.0, 1.0, 0.0), 0.09 * sin(relogio * 3.1 + lado * 1.7 + vivo.y) * w); p = h * r * (p - piv) + piv; r = h * r; }
	if (vivo.x > 0.0) { p += vec3(sin(relogio * 131.0 + p.z * 9.0), cos(relogio * 117.0 + p.z * 7.0), 0.0) * vivo.x * 0.022; }
	return r;
}
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
vec3 lin(vec3 c) { return c * c * (c * 0.305306 + 0.682171) + c * 0.0125228; } // sRGB -> linear
