// Anéis na água do Brejo: xy = centro (x, z), z = idade em segundos, w = força. Devolve altura e inclinação.
uniform vec4 ondas[12];
#define VEL_ONDA 5.2
vec3 aneis(vec2 p) {
	vec3 s = vec3(0.0);
	for (int i = 0; i < 12; i++) {
		vec4 o = ondas[i]; if (o.w <= 0.0) continue;
		vec2 d = p - o.xy; float r = length(d); float la = 0.75 + 0.55 * o.w; float vel = VEL_ONDA * (0.75 + 0.22 * o.w); float f = vel * o.z; float larg = la * (1.3 + 0.55 * o.z); float x = r - f; if (abs(x + larg) > larg * 3.2) continue;
		float env = exp(-(x + larg * 0.6) * (x + larg * 0.6) / (larg * larg)); float a = 0.055 * o.w / (1.0 + 0.10 * r / max(o.w, 0.2)) * exp(-o.z * (0.95 / (0.6 + 0.5 * o.w))) * smoothstep(0.0, 0.12, o.z); float k = 6.2832 / la;
		s.x += a * env * cos(k * x); s.yz += (r > 0.001 ? d / r : vec2(0.0)) * (-a * env * k * sin(k * x));
	}
	return s;
}
