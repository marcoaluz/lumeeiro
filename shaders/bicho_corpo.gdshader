shader_type spatial;
#include "bicho_rig.gdshaderinc"
#include "heroi_comum.gdshaderinc"
// Corpo dos bichos das quatro terras. Cor pintada no vértice; UV = (película, aspereza); UV2.x: 0 corpo, 2 olho composto, 3 olho de lente
uniform float filme_t = 0.45; uniform float escala_poros = 1.8; uniform float relevo_f = 0.6; uniform float verniz = 0.5; uniform float facetas = 15.0; uniform float olho_luz = 0.5; uniform float proprio = 0.05; uniform float molhado = 0.0; uniform float manchas = 0.35; uniform float escala_m = 0.55; uniform float carne = 0.0; uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 contorno : source_color = vec3(0.26, 0.34, 0.37); uniform vec3 cor_calor : source_color = vec3(1.0, 0.30, 0.03);
varying vec3 v_p; varying vec3 v_n; varying mat3 v_m; varying vec3 v_c;
void vertex() { v_p = VERTEX; v_n = NORMAL; v_c = lin(COLOR.rgb); vec3 p = VERTEX; mat3 r = posa(p, CUSTOM0, CUSTOM1, CUSTOM2, TIME); VERTEX = p; NORMAL = r * NORMAL; v_m = mat3(MODELVIEW_MATRIX) * r; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float som = 1.0; if (luz.z > 0.25) { som = texture(racha_tex, v_p.xz * 0.9 + v_p.y).g - (luz.z - 0.3) * 1.15; if (som < 0.0) { discard; } }
	vec3 n = nrm(v_n); vec3 nv = nrm(v_m * n); float ao = clamp(COLOR.a, 0.0, 1.0), calor = luz.x, dano = luz.y, elite = luz.w, aceso = 1.0 - luz.z; vec3 base = v_c; mat3 iv = mat3(INV_VIEW_MATRIX);
	if (UV2.x > 2.5) { // olho de lente: vidro preto, brilho do fundo que segue quem olha, janela de luz
		float c = clamp(dot(nv, VIEW), 0.0, 1.0); vec3 eixo = nrm(v_m * nrm(v_n)); float fundo = smoothstep(0.72, 0.985, c); float anel = smoothstep(0.62, 0.80, c) * smoothstep(0.97, 0.84, c); vec3 h1 = nrm(VIEW + nrm(vec3(-0.55, 0.75, 0.55))), h2 = nrm(VIEW + nrm(vec3(0.65, -0.35, 0.60))); float jan = smoothstep(0.965, 0.985, dot(nv, h1)) + 0.30 * smoothstep(0.975, 0.990, dot(nv, h2));
		NORMAL = nv; ALBEDO = vec3(0.006); ROUGHNESS = 0.06; SPECULAR = 0.8; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.02; vec3 b = mix(base, vec3(1.0, 0.12, 0.04), max(elite * 0.8, calor * 0.7)); EMISSION = (b * (0.05 * potz(fundo, 2.0) + 0.17 * anel) * (olho_luz + 2.2 * calor) + vec3(0.85, 0.95, 1.0) * jan * 0.75) * aceso + mata_em_volta(iv * reflect(-VIEW, nv), 0.1) * (0.10 + 0.8 * potz(1.0 - c, 3.0)) + vec3(1.0, 0.8, 0.55) * dano; AO = 1.0;
	} else if (UV2.x > 1.5) { // olho composto
		vec3 t = nrm(cross(vec3(0.0, 1.0, 0.0), n)), bt = cross(n, t); vec3 h = hexa(UV * facetas); float aa = clamp(1.6 - fwidth(UV.x * facetas) * 2.6, 0.0, 1.0); float bo = mix(1.0, 0.35 + 0.65 * smoothstep(0.0, 0.09, h.z), aa); vec3 nf = nrm(nv + nrm(v_m * t) * h.x * 0.5 * aa + nrm(v_m * bt) * h.y * 0.5 * aa); float c = clamp(dot(nv, VIEW), 0.0, 1.0);
		float pup = smoothstep(0.945, 0.985, c); pup = max(pup, 0.55 * smoothstep(0.030, 0.0, abs(c - 0.90)) * smoothstep(0.55, 0.9, sin(atan(nv.y, nv.x) * 6.0))); vec3 co = mix(base, vec3(1.0, 0.07, 0.03), elite * 0.65); co = mix(co, cor_calor * (0.35 + 0.65 * c), calor * 0.65); co *= 1.0 - 0.8 * pup;
		NORMAL = nf; ALBEDO = co * 0.6 * bo; ROUGHNESS = 0.14; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.04; vec3 h1 = nrm(VIEW + nrm(vec3(-0.5, 0.8, 0.5))); EMISSION = co * bo * olho_luz * (0.35 + 0.65 * potz(c, 1.5)) * aceso * (1.0 + calor * 0.8) + mata_em_volta(iv * reflect(-VIEW, nf), 0.15) * (0.07 + 0.7 * potz(1.0 - c, 4.0)) + vec3(0.7, 0.9, 1.0) * smoothstep(0.972, 0.99, dot(nv, h1)) * 0.35 * aceso + vec3(1.0, 0.8, 0.55) * dano; AO = ao;
	} else {
		vec3 w = pesos(n); float cav, rg; vec3 nr = relevo(v_p * escala_poros, n, w, relevo_f, cav, rg); NORMAL = nrm(v_m * nr); float c = clamp(dot(nrm(NORMAL + nv), VIEW), 0.0, 1.0); float fi = clamp(UV.x, 0.0, 1.0), rug = clamp(UV.y, 0.05, 1.0), hot = clamp(UV2.y, 0.0, 1.0);
		vec4 mu = tri(ruido, v_p * escala_m, w); float mn = mu.g * 0.55 + mu.b * 0.45; base *= 1.0 + manchas * (mn - 0.5) * 2.6; base = mix(base, base * vec3(0.55, 0.42, 0.34), manchas * smoothstep(0.62, 0.74, mu.b)); vec3 f = cor_pelicula(c, filme_t + (rg - 0.5) * 0.12); float met = fi * 0.85; base = mix(base, base * 0.35 + f * mix(vec3(0.45), base * 2.4 + 0.15, 0.55), fi); rug = clamp(rug + 0.22 * (rg - 0.5) + 0.12 * (1.0 - cav), 0.06, 1.0); base *= mix(0.72, 1.0, cav); base *= 1.0 - 0.30 * molhado * (1.0 - cav);
		float fr = potz(1.0 - c, 4.0); float cn = clamp(dot(nv, VIEW), 0.0, 1.0); vec3 am = mata_em_volta(iv * reflect(-VIEW, nrm(mix(NORMAL, nv, molhado * 0.75))), mix(rug, 0.10, molhado)); fr = mix(fr, potz(1.0 - cn, 4.5), molhado); vec3 e = am * mix(vec3(0.04 + (0.45 - 0.08 * molhado) * fr), base * 1.3 + 0.3 * fr, met) * (1.0 - 0.65 * rug) + base * (vec3(0.05, 0.085, 0.095) * (0.6 + fr) + proprio);
		float ferv = 0.6 + 0.4 * sin(v_p.z * 14.0 + v_p.y * 9.0 - TIME * 11.0); vec3 cc = mix(cor_calor, vec3(1.0, 0.05, 0.02), elite * 0.5); 
		BACKLIGHT = base * carne; ALBEDO = base; METALLIC = met; ROUGHNESS = rug; AO = clamp(ao * mix(cav, 1.0, 0.4), 0.0, 1.0); AO_LIGHT_AFFECT = 0.55; CLEARCOAT = clamp(verniz + molhado, 0.0, 1.0) * (1.0 - smoothstep(0.45, 0.75, UV.y)); CLEARCOAT_ROUGHNESS = mix(0.18, 0.05, molhado);
		EMISSION = e * ao + contorno * 0.42 * potz(1.0 - c, 2.6) * (0.35 + 0.65 * ao) * aceso + base * hot * 0.55 * aceso + mix(cc, vec3(1.0, 0.50, 0.12), 0.35 * c * hot) * hot * calor * (0.7 + 1.3 * ferv) * (0.45 + 0.55 * c) * aceso + vec3(1.0, 0.06, 0.03) * elite * (0.012 + 0.42 * fr) * aceso + vec3(1.0, 0.85, 0.62) * dano * (0.30 + 1.3 * fr);
	}
	if (luz.z > 0.25) { EMISSION += vec3(1.0, 0.45, 0.12) * smoothstep(0.09, 0.0, som) * 3.0; }
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
