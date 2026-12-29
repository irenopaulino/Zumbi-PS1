shader_type spatial;
render_mode unshaded, cull_disabled;
// GERADO por ferramentas/casa/sombreadores.py. Gente: igual ao cenario, mas a textura nao entorta e encolhe limpa de longe.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 grade = vec2(426., 240.);
uniform float torta = 0.;
uniform vec3 neblina : source_color = vec3(.64, .70, .62);
uniform vec2 alcance = vec2(40., 90.);
uniform float apaga = 0.;
uniform vec3 tom = vec3(1.);            // luz do lugar
uniform int variante = 0;
uniform bool roupa_extra = false;
uniform vec4 clarao = vec4(0.);      // onde a arma acabou de brilhar, e quanto
varying vec3 v_uv; varying vec3 v_luz; varying float v_nev; varying vec3 corpo_local; varying float peca;
uniform vec3 s_dir[3]; uniform vec3 s_cor[3]; uniform vec3 s_amb = vec3(.27, .30, .27);
vec3 sala(vec3 n) { vec3 c = s_amb; for (int i = 0; i < 3; i++) c += s_cor[i] * max(dot(n, s_dir[i]) * .72 + .28, 0.); return c; }
void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.); vec4 p = PROJECTION_MATRIX * v;
	p.xy = p.w > .05 ? floor(p.xy / p.w * grade * 4. + .5) / (grade * 4.) * p.w : p.xy; POSITION = p;
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz);
	corpo_local = vec3(COLOR.r * 1.3 - .65, COLOR.g * 1.85, COLOR.b * .65 - .2);
	peca = COLOR.a * 8.;
	v_luz = sala(n);
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz - clarao.xyz; v_luz += vec3(.62, .42, .20) * clarao.w * (.45 + .55 * max(dot(n, -normalize(m + vec3(.001))), 0.)) / (1. + dot(m, m) * .55);
	v_nev = clamp((length(v.xyz) - alcance.x) / (alcance.y - alcance.x), 0., 1.) * .96;
	float w = mix(1., max(p.w, .05), torta); v_uv = vec3(UV * w, w);
}
uniform vec3 furo_p[6]; uniform vec3 furo_d[6]; uniform int furos = 0;      // balas que ele levou
float ruido(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}
float mancha(vec3 p, vec3 centro, vec3 raio) {
	return 1. - smoothstep(.68, 1., length((p - centro) / raio));
}
const float pontos[16] = {-4., 0., -3., 1., 2., -2., 3., -1., -3., 1., -4., 0., 3., -1., 2., -2.};
vec3 console(vec3 c, vec2 f) { ivec2 p = ivec2(f) % 4; c = pow(max(c, 0.), vec3(1. / 2.2)); return pow(floor(min(c * 31. + (pontos[p.y * 4 + p.x] + .5) / 8. + .5, 31.)) / 31., vec3(2.2)); }
void fragment() {
	vec4 c = texture(tex, v_uv.xy / v_uv.z);
	if (c.a < .5) discard;
	vec3 p = corpo_local;
	float id = floor(peca + .5);
	float seed = float(variante) * 17.;
	float gran = .5 + .5 * sin(p.x*37. + p.z*24. + p.y*19. + seed);
	float macula = sin(p.x * 27. + p.y * 21. + seed) + sin(p.z * 43. - p.y * 34. - seed);
	vec3 cor = c.rgb;
	bool camisa = id == 5.;
	bool calca = id == 6.;
	bool manga = false;
	if (camisa || calca || manga) {
		float lum = dot(cor, vec3(.299, .587, .114));
		float sangue = smoothstep(.018, .085, cor.r - cor.g);
		vec3 tecido = variante == 0 ? vec3(.93, .92, .83) : variante == 1 ? vec3(.83, .78, .71) : vec3(.87, .86, .78);
		if (calca) tecido = variante == 0 ? vec3(.88,.92,.96) : variante == 1 ? vec3(.83,.83,.78) : vec3(.82,.84,.78);
		if (manga) { lum *= .65; sangue = 0.; }
		vec3 pano = mix(cor * tecido, lum * tecido, manga ? .94 : .46);
		// A camisa xadrez tem faixas cruzadas; a de trabalho, costuras e bolso.
		if (variante == 1 && !calca && !roupa_extra) {
			float f1 = step(.74, fract((p.x + p.z * .5) * 15.));
			float f2 = step(.75, fract(p.y * 16.));
			pano *= 1. - .25 * max(f1, f2) - .11 * min(f1, f2);
		}
		if (variante == 2 && camisa && !roupa_extra) {
			float bolso = step(.065, p.x) * step(p.x, .135) * step(1.25, p.y) * step(p.y, 1.355) * step(.07, p.z);
			pano *= 1. - .23 * bolso;
			if (abs(p.x) < .009 && p.z > .07) pano *= .65;
		}
		float lama = smoothstep(.38, 1.35, macula + gran * .45) * (calca ? .55 : .33);
		pano = mix(pano, pano * vec3(.56,.48,.38), lama);
		// Remendos/abrasões agrupadas, presos às coordenadas de repouso.
		float desgaste = mancha(p, vec3(variante == 1 ? -.15 : .16, calca ? .57 : 1.25, .11), vec3(.085, .12, .095));
		float fibra = smoothstep(.15,.85,gran) * smoothstep(.30,.88,desgaste);
		pano = mix(pano, pano * 1.22, fibra * .30);
		pano = mix(pano, cor * vec3(.75,.63,.58), sangue * .65);
		cor = pano;
	} else if (id == 8.) {
		float lum_pe = dot(cor,vec3(.299,.587,.114));
		cor = vec3(.31,.235,.135) * (.67+lum_pe*2.1);
		float ponta = smoothstep(.16,.22,p.z);
		float sulco = smoothstep(.76,.96,cos(p.x*230.));
		cor *= 1. - .14 * ponta * sulco;
	} else if (id == 2. && variante == 4) {
		float lum_cabelo=dot(cor,vec3(.299,.587,.114));
		cor=mix(cor,vec3(.24,.22,.18)*(1.+lum_cabelo),.67);
	} else if (id == 1. || id == 3. || id == 7.) {
		float lum_pele = dot(cor,vec3(.299,.587,.114));
		float ferida_original = smoothstep(.035,.12,cor.r-cor.g);
		// Pele comum, ocre pálido, com sangue original preservado.
		cor = mix(lum_pele*vec3(1.16,1.06,.82),cor*vec3(.93,.82,.75),ferida_original*.87);
		float palidez = smoothstep(.7, 1.65, macula + gran * .2);
		cor = mix(cor, cor * vec3(.82,.75,.72), palidez * .33);
		if (id == 1. && p.z > .085) {
			float olhos = mancha(vec3(abs(p.x),p.y,p.z), vec3(.031,1.67,.125),vec3(.028,.019,.052));
			float brilho_olho = mancha(vec3(abs(p.x),p.y,p.z),vec3(.029,1.671,.139),vec3(.009,.007,.016));
			cor = mix(cor, cor * vec3(.42,.37,.43), olhos * .64);
			cor = mix(cor, vec3(.47,.49,.41), brilho_olho * .68);
			float lado = (variante == 1 || variante == 3) ? -1. : 1.;
			float lesao = mancha(p, vec3(lado * .054,1.62,.13),vec3(.03,.045,.055));
			cor = mix(cor, vec3(.105,.048,.047), lesao * (.48 + .22 * gran));
			float boca = mancha(p,vec3(.006 * lado,1.585,.145),vec3(.027,.01,.035));
			cor = mix(cor,cor * vec3(.51,.31,.34), boca * .67);
		}
	}
	for (int i = 0; i < furos; i++) {                  // furo de entrada e saida, roda de sangue e o fio que escorre
		vec3 a = p - furo_p[i]; float e = dot(a, furo_d[i]); if (abs(e) > .26) continue;
		vec3 r = a - furo_d[i] * e; float d = length(r) + .009 * sin(p.x * 95. + p.y * 71. + float(i) * 2.) ;
		float fio = (1. - smoothstep(.006, .016, length(r.xz))) * step(r.y, 0.) * (1. - smoothstep(.07, .19, -r.y));
		cor = mix(cor, vec3(.17, .022, .024), max((1. - smoothstep(.022, .072, d)) * .92, fio * .85)); cor = mix(cor, vec3(.025, .004, .004), 1. - smoothstep(.012, .021, d));
	}
	ALBEDO = mix(cor * v_luz * tom, neblina, v_nev) + vec3(apaga, 0., 0.);
	ALBEDO = console(ALBEDO, FRAGCOORD.xy);
}
