# Gera os sombreadores de dentro da casa a partir dos de fora (gente e zumbi) e do modelo de cenario.
import re, os; C=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../codigo/')
CONSOLE='''const float pontos[16] = {-4., 0., -3., 1., 2., -2., 3., -1., -3., 1., -4., 0., 3., -1., 2., -2.};
vec3 console(vec3 c, vec2 f) { ivec2 p = ivec2(f) % 4; c = pow(max(c, 0.), vec3(1. / 2.2)); return pow(floor(min(c * 31. + (pontos[p.y * 4 + p.x] + .5) / 8. + .5, 31.)) / 31., vec3(2.2)); }
'''
base='''shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Cenario de dentro da casa: a luz vem pronta na cor de cada canto, como no PS1. O clarao do tiro acende o comodo.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 grade = vec2(1000., 461.); uniform float torta = .06; uniform vec3 neblina : source_color = vec3(.10, .12, .105); uniform float ar = .035; uniform vec4 clarao = vec4(0.);
varying vec3 v_uv; varying vec3 v_luz; varying float v_nev;
void vertex() { vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.); vec4 p = PROJECTION_MATRIX * v; p.xy = p.w > .05 ? floor(p.xy / p.w * grade * .5 + .5) / (grade * .5) * p.w : p.xy; POSITION = p;
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz - clarao.xyz; v_luz = COLOR.rgb * COLOR.rgb * 4. + vec3(.80, .55, .28) * clarao.w / (1. + dot(m, m) * .35);
	v_nev = clamp((length(v.xyz) - 4.) * ar, 0., .3); float w = mix(1., max(p.w, .05), torta); v_uv = vec3(UV * w, w); }
//CONSOLE
void fragment() { vec4 c = texture(tex, v_uv.xy / v_uv.z);
	ALBEDO = console(mix(c.rgb * v_luz, neblina, v_nev), FRAGCOORD.xy); //ALFA
}
'''.replace('//CONSOLE\n',CONSOLE)
open(C+'dentro.gdshader','w').write(base); open(C+'dentro_alfa.gdshader','w').write(base.replace('//ALFA','ALPHA = c.a;'))
open(C+'dentro_soma.gdshader','w').write(base.replace('render_mode ','render_mode blend_add, ').replace('ALBEDO = console(mix(c.rgb * v_luz, neblina, v_nev), FRAGCOORD.xy); //ALFA','ALBEDO = c.rgb * v_luz; ALPHA = c.a;'))
for n in('gente','zumbi'):
    s=open(C+n+'.gdshader').read().replace('filter_nearest_mipmap','filter_linear_mipmap'); a=s.index('mix(vec3(',s.index('v_luz = ')); b=s.index(';',a)
    s=s[:a]+'sala(n)'+s[b:]
    s=s.replace('void vertex()','uniform vec3 s_dir[3]; uniform vec3 s_cor[3]; uniform vec3 s_amb = vec3(.27, .30, .27);\nvec3 sala(vec3 n) { vec3 c = s_amb; for (int i = 0; i < 3; i++) c += s_cor[i] * max(dot(n, s_dir[i]) * .72 + .28, 0.); return c; }\nvoid vertex()',1)
    s=s.replace('void fragment()',CONSOLE+'void fragment()',1); k=s.rindex('}'); s=s[:k]+'\tALBEDO = console(ALBEDO, FRAGCOORD.xy);\n}\n'
    s=re.sub(r'alcance = vec2\([^;]*;','alcance = vec2(40., 90.);',s); s=s.replace('// Gente: igual ao cenario','// GERADO por ferramentas/casa/sombreadores.py. Gente: igual ao cenario'); open(C+n+'_dentro.gdshader','w').write(s)
# ---- fora: a fazenda nova e quem anda por ela
CEN=open(C+'fazenda.gdshader').read(); open(C+'fazenda_cheia.gdshader','w').write(CEN.replace(' if (c.a < .45) discard;','').replace('shader_type spatial;','shader_type spatial;\n// GERADO de fazenda.gdshader: sem recorte, mais leve no celular.'))
for n in('gente','zumbi'):
    s=open(C+n+'.gdshader').read().replace('filter_nearest_mipmap','filter_linear_mipmap').replace('void fragment()',CONSOLE+'void fragment()',1); k=s.rindex('}'); s=s[:k]+'\tALBEDO = console(ALBEDO, FRAGCOORD.xy);\n}\n'
    open(C+n+'_fora.gdshader','w').write(s.replace('shader_type spatial;','shader_type spatial;\n// GERADO por ferramentas/casa/sombreadores.py',1))
