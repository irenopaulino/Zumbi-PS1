shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Marca de tiro: colada na parede, na luz do lugar, com o mesmo filtro do cenario.
uniform sampler2D tex : source_color, filter_linear, repeat_disable;
uniform vec2 grade = vec2(780., 360.); uniform vec3 neblina : source_color = vec3(.64, .70, .62); uniform vec2 alcance = vec2(9., 58.); uniform vec4 clarao = vec4(0.);
varying vec3 luz; varying float nev; varying float forca;
void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.); nev = clamp((length(v.xyz) - alcance.x) / (alcance.y - alcance.x), 0., 1.) * .96;
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz - clarao.xyz; luz = COLOR.rgb * 2. + vec3(.9, .6, .3) * clarao.w / (1. + dot(m, m) * .5);
	forca = COLOR.a; v.xyz *= .993; POSITION = PROJECTION_MATRIX * v;      // um tico mais perto do olho: nao briga com a parede
	UV = vec2((UV.x + floor(INSTANCE_CUSTOM.x * 8. + .5)) / 8., UV.y);
}
const float pontos[16] = {-4., 0., -3., 1., 2., -2., 3., -1., -3., 1., -4., 0., 3., -1., 2., -2.};
vec3 console(vec3 c, vec2 f) { ivec2 p = ivec2(f) % 4; c = pow(max(c, 0.), vec3(1. / 2.2)); return pow(floor(min(c * 31. + (pontos[p.y * 4 + p.x] + .5) / 8. + .5, 31.)) / 31., vec3(2.2)); }
void fragment() { vec4 c = texture(tex, UV); ALBEDO = console(mix(c.rgb * luz, neblina, nev), FRAGCOORD.xy); ALPHA = c.a * forca; }
