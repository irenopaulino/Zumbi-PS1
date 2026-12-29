shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
// Cenário pronto: a imagem da câmera cobre a tela e a distância guardada de cada ponto
// esconde quem passa atrás do milho, do trator ou da casa.
uniform sampler2D tex : source_color, filter_nearest, repeat_disable;
uniform sampler2D longe : filter_nearest, repeat_disable;   // distância até a câmera: R*256+G, em 1/655 de metro
uniform float proporcao = 2.4;                              // largura / altura da imagem
uniform float meia = .365;                                  // tangente de meia abertura vertical
uniform vec4 clarao = vec4(0.);
void vertex() { POSITION = vec4(VERTEX.xy * 2., .5, 1.); }
void fragment() {
	vec2 t = SCREEN_UV * 2. - 1.; t.y = -t.y; float lado = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	vec2 uv = vec2(t.x * lado / proporcao, -t.y) * .5 + .5;
	vec3 c = texture(tex, uv).rgb;
	vec2 g = texture(longe, uv).rg; float d = floor(g.r * 255. + .5) * 256. + floor(g.g * 255. + .5); d = d < 1. ? 400. : d / 655.35;
	vec3 raio = vec3(t.x * lado * meia, t.y * meia, -1.); float z = d / length(raio);
	vec3 p = (INV_VIEW_MATRIX * vec4(raio * z, 1.)).xyz;
	vec2 q = uv * vec2(3.2, 5.) + vec2(TIME * .018, 0.);     // bruma que passa devagar
	float b = .5 + .25 * sin(q.x * 2.1 + sin(q.y * 1.7 + TIME * .05)) + .25 * sin(q.x * 3.7 - q.y * 2.3);
	c = mix(c, vec3(.37, .46, .37), b * .16 * smoothstep(10., 45., d) * step(d, 200.));
	vec3 m = p - clarao.xyz; c += c * vec3(5., 3.4, 1.7) * clarao.w / (1. + dot(m, m) * .9);
	ALBEDO = c;
	vec4 k = PROJECTION_MATRIX * vec4(0., 0., -min(z, 65.), 1.);
	DEPTH = k.z / k.w * .5 + .5;
}
