// Luz de coisa fina: difusa macia na frente, sol que atravessa por trás (BACKLIGHT = cor e quanto passa) e um clarão quando se olha contra o sol.
void light() {
	float nl = dot(NORMAL, LIGHT); float fr = clamp(nl * 0.88 + 0.12, 0.0, 1.0); float tr = clamp(-nl * 0.70 + 0.30, 0.0, 1.0); float con = max(dot(-VIEW, LIGHT), 0.0); vec3 lz = LIGHT_COLOR * ATTENUATION;
	DIFFUSE_LIGHT += lz * (vec3(fr) + BACKLIGHT * (tr * 0.90 + con * con * con * 0.45)) / PI;
	vec3 h = LIGHT + VIEW; float lh2 = dot(h, h); h = lh2 > 1e-8 ? h * inversesqrt(lh2) : NORMAL; float nh = max(dot(NORMAL, h), 0.0), lh = max(dot(LIGHT, h), 0.05); float a = max(ROUGHNESS * ROUGHNESS, 0.01); float a2 = a * a; float d = nh * nh * (a2 - 1.0) + 1.0; float f0 = 0.04; float fs = 1.0 - lh; fs = fs * fs * fs * fs * fs;
	SPECULAR_LIGHT += lz * SPECULAR_AMOUNT * (a2 / max(PI * d * d, 1e-5)) * (f0 + (1.0 - f0) * fs * 0.6) * 0.25 / max(lh * lh * (ROUGHNESS + 0.5), 1e-3) * max(nl, 0.0);
}
