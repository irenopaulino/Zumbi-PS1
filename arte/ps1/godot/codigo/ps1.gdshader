shader_type spatial;
render_mode unshaded, cull_disabled;
// Vertice que gruda na grade da tela, textura sem correcao total de perspectiva, luz e neblina calculadas so nos vertices.
uniform sampler2D tex : source_color, filter_nearest, repeat_enable;
uniform vec2 grade = vec2(426., 240.);
uniform float torta = .55;
uniform vec3 neblina : source_color = vec3(.64, .70, .62);
uniform vec2 alcance = vec2(8., 34.);
uniform float apaga = 0.;
uniform vec4 clarao = vec4(0.);      // onde a arma acabou de brilhar, e quanto
varying vec3 v_uv; varying vec3 v_luz; varying float v_nev;
uniform vec4 guia = vec4(0.);
varying vec3 mundo;
void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.); vec4 p = PROJECTION_MATRIX * v;
	p.xy = p.w > .05 ? floor(p.xy / p.w * grade * .5 + .5) / (grade * .5) * p.w : p.xy; POSITION = p;
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz);
	v_luz = COLOR.rgb * mix(vec3(.62, .66, .70), vec3(1.10, 1.08, 1.02), clamp(dot(n, normalize(vec3(.35, .85, .45))) * .6 + .4, 0., 1.));
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz - clarao.xyz; v_luz += vec3(.62, .42, .20) * clarao.w * (.45 + .55 * max(dot(n, -normalize(m + vec3(.001))), 0.)) / (1. + dot(m, m) * .55);
	v_nev = clamp((length(v.xyz) - alcance.x) / (alcance.y - alcance.x), 0., 1.) * .96;
	float w = mix(1., max(p.w, .05), torta); v_uv = vec3(UV * w, w);
}
void fragment() {
	vec4 c = texture(tex, v_uv.xy / v_uv.z);
	if (c.a < .5) discard;
	// Recorte de primeiro plano apenas entre a lente e o protagonista.
	vec3 corpo = vec3(guia.x, .94, guia.y);
	vec3 eixo = normalize(CAMERA_POSITION_WORLD - corpo);
	vec3 rel = mundo - corpo;
	float t = dot(rel, eixo);
	if (mundo.y > .025 && t > .25 && length(rel - eixo*t) < 1.14) discard;
	ALBEDO = mix(c.rgb * v_luz, neblina, v_nev) + vec3(apaga, 0., 0.);

	// Lanterna no piso acompanha a orientação real, inclusive no recuo.
	vec2 raio = mundo.xz - guia.xy;
	float dist = length(raio);
	float cone = smoothstep(.89,.99,dot(raio,guia.zw)/max(.01,dist));
	float feixe = cone*smoothstep(.18,.8,dist)*(1.-smoothstep(1.4,4.2,dist));
	ALBEDO += c.rgb*vec3(.28,.25,.18)*feixe*(1.-smoothstep(.01,.12,mundo.y));
}
