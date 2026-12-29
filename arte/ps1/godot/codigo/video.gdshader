shader_type canvas_item;
// O pontilhado e as 32 cores ja sairam prontos de cada objeto; aqui so o cabo de video. 12 leituras no lugar de 26.
uniform float nitidez = .55; uniform float brilho = .16;
const vec3 Y = vec3(.299, .587, .114);
vec3 curva(vec3 c) { return mix(c, c * c * (3. - 2. * c), .32); }
void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE; vec2 q = UV / px - .5; vec2 b = floor(q); vec2 f = q - b; vec2 g = 1. - f;
	vec2 w0 = g * g * g / 6., w3 = f * f * f / 6., w1 = (4. - 6. * f * f + 3. * f * f * f) / 6., w2 = 1. - w0 - w1 - w3;
	vec2 s0 = w0 + w1, s1 = w2 + w3; vec2 p0 = (b - .5 + w1 / s0) * px, p1 = (b + 1.5 + w3 / s1) * px;
	vec3 c = (texture(TEXTURE, p0).rgb * s0.x + texture(TEXTURE, vec2(p1.x, p0.y)).rgb * s1.x) * s0.y + (texture(TEXTURE, vec2(p0.x, p1.y)).rgb * s0.x + texture(TEXTURE, p1).rgb * s1.x) * s1.y;
	vec2 a = b * px, d = (b + 2.) * px; vec3 largo = (texture(TEXTURE, a).rgb + texture(TEXTURE, d).rgb + texture(TEXTURE, vec2(a.x, d.y)).rgb + texture(TEXTURE, vec2(d.x, a.y)).rgb) * .25;
	c = curva(c); largo = curva(largo); c += (c - largo) * nitidez;
	vec3 cor = c - dot(c, Y), viz = largo - dot(largo, Y); c = dot(c, Y) + mix(cor, viz, .6) * .90;
	vec3 h = max(texture(TEXTURE, UV + vec2(4.5, 1.5) * px).rgb - .55, 0.) + max(texture(TEXTURE, UV + vec2(-1.5, 4.5) * px).rgb - .55, 0.) + max(texture(TEXTURE, UV + vec2(-4.5, -1.5) * px).rgb - .55, 0.) + max(texture(TEXTURE, UV + vec2(1.5, -4.5) * px).rgb - .55, 0.);
	c += h * .25 * brilho; vec2 v = UV - .5; c *= 1. - .26 * smoothstep(.16, .62, dot(v, v) * 1.25);
	COLOR = vec4(c, 1.);
}
