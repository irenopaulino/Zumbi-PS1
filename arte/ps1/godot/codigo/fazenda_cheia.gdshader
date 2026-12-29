shader_type spatial;
// GERADO de fazenda.gdshader: sem recorte, mais leve no celular.
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 grade = vec2(640., 360.); uniform float torta = .10;
uniform vec3 neblina : source_color = vec3(.64, .70, .62); uniform vec2 alcance = vec2(8., 34.);
uniform vec4 clarao = vec4(0.); uniform vec3 tom = vec3(1.); uniform float fundo = 0.;
varying vec3 v_uv; varying vec3 v_luz; varying float v_nev;
void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.); vec4 p = PROJECTION_MATRIX * v;
	p.xy = p.w > .05 ? floor(p.xy / p.w * grade * .5 + .5) / (grade * .5) * p.w : p.xy; POSITION = p;
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz);
	v_luz = COLOR.rgb * mix(vec3(.50, .54, .58), vec3(1.28, 1.22, 1.08), clamp(dot(n, normalize(vec3(-.55, .62, .55))) * .62 + .38, 0., 1.));
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz - clarao.xyz; v_luz += vec3(1.2, .8, .4) * clarao.w / (1. + dot(m, m) * .55);
	v_nev = clamp((length(v.xyz) - alcance.x) / (alcance.y - alcance.x), 0., 1.) * .96 * (1. - fundo); if (fundo > .5) v_luz = vec3(1.);
	float w = mix(1., max(p.w, .05), torta); v_uv = vec3(UV * w, w);
}
const float pontos[16] = {-4., 0., -3., 1., 2., -2., 3., -1., -3., 1., -4., 0., 3., -1., 2., -2.};
vec3 console(vec3 c, vec2 f) { ivec2 p = ivec2(f) % 4; c = pow(max(c, 0.), vec3(1. / 2.2)); return pow(floor(min(c * 31. + (pontos[p.y * 4 + p.x] + .5) / 8. + .5, 31.)) / 31., vec3(2.2)); }
void fragment() {
	vec4 c = texture(tex, v_uv.xy / v_uv.z);
	if (fundo > .5) { float t = TIME * .012, x = v_uv.x / v_uv.z * 6.2832; float y = v_uv.y / v_uv.z;       // nevoa rastejando no pe da serra
		float n = .5 + .22 * sin(x * 3. + t * 5. + sin(x * 7. - t * 9.) * .8) + .16 * sin(x * 11. - t * 7. + y * 9.) + .10 * sin(x * 19. + t * 11. - y * 14.);
		c.rgb = mix(c.rgb, neblina, smoothstep(.40, .98, y + (n - .5) * .42) * .90); }
	ALBEDO = console(mix(c.rgb * v_luz, neblina, v_nev), FRAGCOORD.xy);
}
