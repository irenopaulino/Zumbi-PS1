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
uniform vec4 clarao = vec4(0.);      // onde a arma acabou de brilhar, e quanto
varying vec3 v_uv; varying vec3 v_luz; varying float v_nev;
uniform vec3 s_dir[3]; uniform vec3 s_cor[3]; uniform vec3 s_amb = vec3(.27, .30, .27);
vec3 sala(vec3 n) { vec3 c = s_amb; for (int i = 0; i < 3; i++) c += s_cor[i] * max(dot(n, s_dir[i]) * .72 + .28, 0.); return c; }
void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.); vec4 p = PROJECTION_MATRIX * v;
	p.xy = p.w > .05 ? floor(p.xy / p.w * grade * 4. + .5) / (grade * 4.) * p.w : p.xy; POSITION = p;
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz);
	v_luz = COLOR.rgb * sala(n);
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz - clarao.xyz; v_luz += vec3(.62, .42, .20) * clarao.w * (.45 + .55 * max(dot(n, -normalize(m + vec3(.001))), 0.)) / (1. + dot(m, m) * .55);
	v_nev = clamp((length(v.xyz) - alcance.x) / (alcance.y - alcance.x), 0., 1.) * .96;
	float w = mix(1., max(p.w, .05), torta); v_uv = vec3(UV * w, w);
}
const float pontos[16] = {-4., 0., -3., 1., 2., -2., 3., -1., -3., 1., -4., 0., 3., -1., 2., -2.};
vec3 console(vec3 c, vec2 f) { ivec2 p = ivec2(f) % 4; c = pow(max(c, 0.), vec3(1. / 2.2)); return pow(floor(min(c * 31. + (pontos[p.y * 4 + p.x] + .5) / 8. + .5, 31.)) / 31., vec3(2.2)); }
void fragment() {
	vec4 c = texture(tex, v_uv.xy / v_uv.z);
	if (c.a < .5) discard; ALBEDO = mix(c.rgb * v_luz * tom, neblina, v_nev) + vec3(apaga, 0., 0.);
	ALBEDO = console(ALBEDO, FRAGCOORD.xy);
}
