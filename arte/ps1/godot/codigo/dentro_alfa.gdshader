shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Cenario de dentro da casa: a luz vem pronta na cor de cada canto, como no PS1. O clarao do tiro acende o comodo.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 grade = vec2(1000., 461.); uniform float torta = .06; uniform vec3 neblina : source_color = vec3(.10, .12, .105); uniform float ar = .035; uniform vec4 clarao = vec4(0.);
varying vec3 v_uv; varying vec3 v_luz; varying float v_nev;
void vertex() { vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.); vec4 p = PROJECTION_MATRIX * v; p.xy = p.w > .05 ? floor(p.xy / p.w * grade * .5 + .5) / (grade * .5) * p.w : p.xy; POSITION = p;
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz - clarao.xyz; v_luz = COLOR.rgb * COLOR.rgb * 4. + vec3(.80, .55, .28) * clarao.w / (1. + dot(m, m) * .35);
	v_nev = clamp((length(v.xyz) - 4.) * ar, 0., .3); float w = mix(1., max(p.w, .05), torta); v_uv = vec3(UV * w, w); }
const float pontos[16] = {-4., 0., -3., 1., 2., -2., 3., -1., -3., 1., -4., 0., 3., -1., 2., -2.};
vec3 console(vec3 c, vec2 f) { ivec2 p = ivec2(f) % 4; c = pow(max(c, 0.), vec3(1. / 2.2)); return pow(floor(min(c * 31. + (pontos[p.y * 4 + p.x] + .5) / 8. + .5, 31.)) / 31., vec3(2.2)); }
void fragment() { vec4 c = texture(tex, v_uv.xy / v_uv.z);
	ALBEDO = console(mix(c.rgb * v_luz, neblina, v_nev), FRAGCOORD.xy); ALPHA = c.a;
}
