class_name Mundo extends Node3D
## A mesma cabana, em 3D de poucos polígonos. X = de lado, Z = para a câmera. 1 = 1 metro.
signal morreu(quantos: int)
const PENTE := 12
const RESERVA := 24
const RECARGA := 1.3
const NEBLINA := Color(20 / 31.0, 22 / 31.0, 20 / 31.0)
const CAMERAS := [                                                # [onde fica, para onde olha, abertura, onde o homem tem que estar: x, z, largura, fundura]
	[Vector3(-4.6, 1.8, 9.8), Vector3(-1.0, 1.45, 0), 46.0, Rect2(-10.6, 2.1, 13.2, 5)],
	[Vector3(11.6, 1.0, 5.6), Vector3(5.2, 1.05, 1.0), 46.0, Rect2(2.6, -5, 10, 13)],
	[Vector3(3.9, 2.0, 5.2), Vector3(-1.8, 1.25, .5), 52.0, Rect2(-4.6, -.2, 7.2, 2.3)],
	[Vector3(-12.6, 2.4, 6.4), Vector3(-6.4, 1.1, -.4), 52.0, Rect2(-10.6, -5, 3.4, 7.1)],
	[Vector3(5.2, 3.0, -8.4), Vector3(-2.4, 1.0, -3.8), 52.0, Rect2(-7.2, -5, 9.8, 1.9)],
	[Vector3(-10.2, 2.0, 5.4), Vector3(-4.4, 1.25, .4), 52.0, Rect2(-7.2, -.2, 2.6, 2.3)],
	[Vector3(40.7, 2.6, -13.0), Vector3(40.6, .8, -22.0), 50.0, Rect2(39.4, -21.4, 2.4, 5.6)],
	[Vector3(9.5, 2.6, 9.4), Vector3(17.5, 1.1, 3.0), 48.0, Rect2(12.6, -5, 9.4, 13)],
	[Vector3(21.0, 2.6, 9.0), Vector3(29.5, 1.3, 1.8), 50.0, Rect2(22.0, -5, 10.0, 13)],
	[Vector3(37.0, 2.6, 11.8), Vector3(34.8, 2.2, -10), 54.0, Rect2(32.0, -3.0, 12.0, 13)],
	[Vector3(38.8, 2.9, 2.6), Vector3(33.0, 1.8, -12), 56.0, Rect2(26.0, -10.6, 12.6, 7.6)],
	[Vector3(39.0, 3.2, 1.0), Vector3(45.5, 1.8, -17), 56.0, Rect2(38.6, -10.6, 14.6, 7.6)],
	[Vector3(26.0, 2.6, 5.0), Vector3(33.0, 1.4, -2), 52.0, Rect2(26.0, -3.0, 6.0, 4.4)],
	[Vector3(40.9, 2.5, -5.0), Vector3(40.7, 1.3, -19), 52.0, Rect2(39.0, -21.0, 3.4, 10.4)],
	[Vector3(41.6, 2.4, -17.5), Vector3(40.0, 1.3, -30), 52.0, Rect2(35.0, -32.0, 11.0, 11.0)],
	[Vector3(43.6, 2.3, -43.0), Vector3(41.4, .5, -51.0), 52.0, Rect2(35.0, -53.0, 13.0, 8.0)],
	[Vector3(43.4, 2.7, -50.5), Vector3(40.0, .9, -62.0), 54.0, Rect2(35.0, -74.0, 13.0, 21.0)],
	[Vector3(49.5, 2.7, -76.5), Vector3(39.7, 1.2, -86.5), 50.0, Rect2(35.0, -95.0, 13.0, 21.0)],
	[Vector3(36.8, 2.4, -113.0 + 4.6), Vector3(43.0, .5, -112.0), 72.0, Rect2(35.7, -113.0, 9.6, 5.0)],
	[Vector3(42.0, 2.7, -96.0), Vector3(40.3, 1.6, -109.0), 56.0, Rect2(31.0, -108.0, 22.0, 13.0)],
	[Vector3(48.0, 3.4, -119.0), Vector3(40.0, 1.0, -113.0), 56.0, Rect2(31.0, -118.0, 22.0, 10.0)],
	[Vector3(45.3, 2.5, -13.2), Vector3(45.3, .9, -20.0), 56.0, Rect2(41.8, -20.6, 7.4, 6.6)],
	[Vector3(39.0, 2.6, -121.0), Vector3(36.0, 1.4, -134.0), 52.0, Rect2(30.0, -130.0, 14.0, 13.0)],
	[Vector3(40.6, 2.3, -130.5), Vector3(40.5, 2.0, -138.5), 62.0, Rect2(30.0, -148.0, 22.0, 18.0)],
	[Vector3(94.5, 2.05, -62.6), Vector3(94.5, .8, -68.0), 64.0, Rect2(89.0, -71.0, 11.0, 9.0)],
	[Vector3(39.6, 2.4, -29.0), Vector3(40.6, 1.3, -44), 52.0, Rect2(35.0, -46.0, 11.0, 14.0)]]
const RAIO_HOMEM := .33
const RAIO_ZUMBI := .32
const SOCO := .55
const CHUTE := .88
const MORDIDA := .95
const DIST_MORDIDA := .84                                        # metros; os de cima são segundos
static var materiais_cenario := []
static var lista: Array = []; static var tela := Vector2(426, 240)
var atual := -1
var cam := Camera3D.new(); var quadro := preload("res://codigo/camera_ancorada.gd").new(); var tempo := 0.0; var barreira: Array = []; var redondos: Array = []; var caixas: Array = []; var laser := MeshInstance3D.new(); var risco := ImmediateMesh.new(); var placas: Array = []; var brilho := 0.0
var homem: Gente; var h := {}; var zumbis: Array = []; var gotas: Array = []; var direcao := Vector2.ZERO; var correr := false; var comecou := false; var mudo := false; var alvo := Vector2(260, 130); var fim_tiro := Vector3.ZERO; var ponto_laser := Vector3.ZERO; var sons := {}; var vez := 0; var toque := false
# Mixagem: som do jogador em primeiro plano; fontes inimigas localizadas
# em relação ao personagem, com panorâmica na orientação da câmera.
var audio_espacial: Array[AudioStreamPlayer3D] = []
var audio_ouvinte := AudioListener3D.new()
var audio_licenciado := {}
const DISPARO_REAL := preload("res://som/tiro_real.ogg")
const MIX_DB := {"tiro": -1.5, "passo": -13.0, "capsula": -25.0, "seco": -10.0, "tira": -8.0, "dor": -9.0, "morte_heroi": -10.0, "soco": -8.0, "acerta": -10.0, "cabeca": -11.0, "corpo": -10.0, "mordida": -12.0, "golpe": -19.0, "geme": -15.0, "ataca": -14.0, "ferido": -17.0}
var congela := 0.0; var treme := 0.0; var chute := Vector2.ZERO; var fagulhas: Array = []; var nodoas: Array = []; var claro := 0.0

static func material(t: Texture2D, sh := "ps1") -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://codigo/%s.gdshader" % sh); m.set_shader_parameter("tex", t); m.set_shader_parameter("neblina", NEBLINA); m.set_shader_parameter("grade", tela); lista.append(m)
	if sh == "ps1": materiais_cenario.append(m)
	return m
static func tex(n: String) -> Texture2D: return load("res://arte/%s.png" % n)
func poe(m: Malha, t: String, sh := "ps1") -> MeshInstance3D: var o := MeshInstance3D.new(); o.mesh = m.pronta(); o.material_override = material(tex(t), sh); add_child(o); return o
func escura(m: Malha) -> void: for k in m.c.size(): m.c[k] *= Color(.7, .68, .68)                 # madeira velha, no tom da cabana 2D
func abre() -> void:                                             # o jogo é só deitado; em tela mais quadrada (tablet) a lente abre para não cortar os lados
	var a: float = Dentro.cameras()[maxi(0, atual)][2] if dentro and dentro.ativo() else Pronto.ABERTURA if no_pronto else CAMERAS[maxi(0, atual)][2]
	cam.fov = rad_to_deg(2 * atan(tan(deg_to_rad(a) / 2) * maxf(1.0, LARGO_MINIMO / razao)))
	if not (dentro and dentro.ativo()): cam.far = 110 if no_pronto else 66
const LARGO_MINIMO := 1.5
var razao := 1.78
func tamanho(t: Vector2) -> void:
	tela = t; razao = t.x / t.y; abre(); for m in lista: m.set_shader_parameter("grade", t)

func _ready() -> void:
	lista = []; materiais_cenario = []; cam.near = .08; cam.far = 66; add_child(cam); cam.make_current(); laco = Laco.new(); laco.m = self; add_child(laco); laco.hide(); marcas.m = self; add_child(marcas); pronto = Pronto.new(); add_child(pronto); dentro = Dentro.new(); dentro.m = self; add_child(dentro); caixas.append_array(Pronto.solidos()); redondos.append_array(Pronto.TRATOR)
	var im := Image.create(1, 1, false, Image.FORMAT_RGB8); im.fill(Color("6a2a2a")); tinta_sangue = material(ImageTexture.create_from_image(im)); tinta_sangue.render_priority = 0
	laser.mesh = risco; var ml := StandardMaterial3D.new(); ml.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ml.vertex_color_use_as_albedo = true; ml.vertex_color_is_srgb = true; ml.cull_mode = BaseMaterial3D.CULL_DISABLED; laser.material_override = ml; laser.extra_cull_margin = 90; laser.layers = 1; add_child(laser)
	for n in ["tiro", "seco", "tira", "poe", "acerta", "passo", "golpe", "soco", "cabeca", "capsula", "passo0", "passo1", "passo2", "corpo", "dor", "geme0", "geme1", "geme2"]: sons[n] = load("res://som/%s.wav" % n)
	for _i in 12: var p := AudioStreamPlayer.new(); p.name = "s%d" % _i; add_child(p)
	for n in ["tiro","seco","tira","dor","morte_heroi","soco","acerta","cabeca","corpo","mordida","golpe","geme0","geme1","ataca0","ataca1","ferido0","ferido1","capsula","passo0","passo1","passo2"]:
		var clips := []
		for i in 3:
			var caminho := "res://som/licenciado/%s_%d.ogg" % [n,i]
			if ResourceLoader.exists(caminho): clips.append(load(caminho))
		if not clips.is_empty(): audio_licenciado[n] = clips
	audio_licenciado["tiro"] = [DISPARO_REAL]
	sons["tiro"] = DISPARO_REAL
	for i in 16:
		var fonte := AudioStreamPlayer3D.new()
		fonte.unit_size = 2.5; fonte.max_distance = 18.0
		fonte.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		fonte.attenuation_filter_cutoff_hz = 5200.0; fonte.attenuation_filter_db = -12.0
		add_child(fonte); audio_espacial.append(fonte)
	add_child(audio_ouvinte); audio_ouvinte.make_current()
	var v := AudioStreamPlayer.new(); var w: AudioStreamWAV = load("res://som/vento.wav"); w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = w.data.size() / 2; v.stream = w; v.volume_db = -16; v.name = "Vento"; add_child(v); v.play(); nova()

# ---------- cenário
func chao() -> void:
	var m := Malha.new(); m.quadra([Vector3(-14, 0, -12), Vector3(18, 0, -12), Vector3(18, 0, 20), Vector3(-14, 0, 20)], Vector3.UP, Rect2(0, 0, 1, 1), Vector2i(40, 40), Color(.88, .88, .9), Color(.88, .88, .9)); poe(m, "chao")
	m = Malha.new(); for q in [[-60, -60, 78, 48], [-60, 20, 78, 40], [-60, -12, 46, 32]]: m.quadra([Vector3(q[0], 0, q[1]), Vector3(q[0] + q[2], 0, q[1]), Vector3(q[0] + q[2], 0, q[1] + q[3]), Vector3(q[0], 0, q[1] + q[3])], Vector3.UP, Rect2(.05, .05, .5, .16), Vector2i(12, 12))
	poe(m, "chao")
func cabana() -> void:
	add_child(Casa.new())
	# corpo da casa e a escada encostada do lado
	barreira.append(Rect2(-7.0, -3.3, 9.4, 3.45)); barreira.append(Rect2(2.4, -1.65, .45, .95))
	# beiradas da varanda: só se sobe pela escada da frente
	barreira.append(Rect2(-7.2, 1.36, 4.75, .08)); barreira.append(Rect2(-1.25, 1.36, 3.7, .08))
	barreira.append(Rect2(-7.18, .15, .08, 1.25)); barreira.append(Rect2(2.4, .15, .08, 1.25))
	caixas.append(AABB(Vector3(-6.9, 0, -3.2), Vector3(9.2, 3.6, 3.3))); caixas.append(AABB(Vector3(-7.1, 0, 0), Vector3(9.5, Casa.PISO, 1.44)))
func carro() -> void:                                            # frente para a esquerda, como no desenho. Medidas em pontos do desenho, 49 por metro
	var X := 4.2; var Z := .1; var m := Malha.new(); var E := [[9, 62, 62, 78, .60, .5], [22, 54, 54, 88, .74, .62], [50, 52, 52, 90, .82, .70], [79, 49, 49, 91, .84, .72], [87, 47, 46, 91, .84, .70], [103, 47, 25, 91, .84, .56], [130, 47, 23, 91, .84, .58], [152, 47, 27, 91, .84, .57], [172, 49, 37, 91, .84, .54], [192, 54, 49, 91, .84, .56], [218, 58, 57, 90, .82, .60], [238, 68, 66, 86, .70, .52], [246, 78, 77, 84, .58, .44]]
	var uv := func(x: float, y: float) -> Vector2: return Vector2(x / 249, y / 105)
	var alto := func(y: float) -> float: return (105 - y) / 49.0
	for k in E.size() - 1:
		var a: Array = E[k]; var b: Array = E[k + 1]; var xa: float = X + a[0] / 49.0; var xb: float = X + b[0] / 49.0
		for l: int in [-1, 1]:
			var P := [[[a[3], .90 * a[4]], [b[3], .90 * b[4]]], [[lerpf(a[1], a[3], .45), a[4]], [lerpf(b[1], b[3], .45), b[4]]], [[a[1], .93 * a[4]], [b[1], .93 * b[4]]], [[a[2], a[5]], [b[2], b[5]]]]; var N := [Vector3(0, -.1, l), Vector3(0, .4, l).normalized(), Vector3(0, .7, l).normalized()]
			for j in 3:
				var z := m.v.size()
				for q in [[a, P[j + 1][0], xa], [b, P[j + 1][1], xb], [b, P[j][1], xb], [a, P[j][0], xa]]: m.canto(Vector3(q[2], alto.call(q[1][0]), Z + l * q[1][1]), N[j], uv.call(q[0][0], minf(q[1][0], 92)), Color.WHITE)
				m.i.append_array([z, z + 1, z + 2, z, z + 2, z + 3])
		var vidro: bool = a[0] == 87 or a[0] == 152 or a[0] == 172; var y0: float = 38.0 if vidro else 27.0; var r := Rect2(118.0 / 249, 36.0 / 105, 12.0 / 249, 8.0 / 105) if vidro else Rect2(110.0 / 249, 60.0 / 105, 26.0 / 249, 10.0 / 105)
		var za: float = a[5]; var zb: float = b[5]; m.quadra([Vector3(xa, alto.call(a[2]), Z - za), Vector3(xb, alto.call(b[2]), Z - zb), Vector3(xb, alto.call(b[2]), Z + zb), Vector3(xa, alto.call(a[2]), Z + za)], Vector3(-.6 if a[0] == 87 else .3, .9, 0).normalized(), r, Vector2i(1, 2), Color(1.12, 1.12, 1.1), Color(1.12, 1.12, 1.1))
	var T := func(x0, y0, x1, y1) -> Rect2: return Rect2(x0 / 249.0, y0 / 105.0, (x1 - x0) / 249.0, (y1 - y0) / 105.0)
	m.quadra([Vector3(X + .18, alto.call(62), Z - .6), Vector3(X + .18, alto.call(62), Z + .6), Vector3(X + .18, alto.call(80), Z + .58), Vector3(X + .18, alto.call(80), Z - .58)], Vector3.LEFT, T.call(24, 58, 50, 68)); m.quadra([Vector3(X + .15, alto.call(66), Z - .24), Vector3(X + .15, alto.call(66), Z + .24), Vector3(X + .15, alto.call(80), Z + .2), Vector3(X + .15, alto.call(80), Z - .2)], Vector3.LEFT, T.call(7, 71, 13, 83))
	for l: float in [-.42, .42]: m.caixa(Vector3(X + .10, alto.call(70), Z + l - .09), Vector3(X + .22, alto.call(60), Z + l + .09), T.call(10, 60, 13, 68))
	for q in [[-.02, .10], [4.9, 5.05]]: m.caixa(Vector3(X + q[0], alto.call(91), Z - .82), Vector3(X + q[1], alto.call(85), Z + .82), T.call(218, 84, 246, 89))
	m.barra(Vector3(X + 1.68, alto.call(48), Z - .02), Vector3(X + .50, alto.call(0), Z - .02), .02, T.call(120, 60, 140, 66)); var g := Vector3(.72, .88, 0).normalized()
	for s: float in [0, .03]: m.quadra([Vector3(X + .50, alto.call(2) + s, Z - .52), Vector3(X + .50, alto.call(2) + s, Z + .52), Vector3(X + 1.68, alto.call(48) + s, Z + .62), Vector3(X + 1.68, alto.call(48) + s, Z - .62)], -g if s == 0 else g, T.call(112, 62, 140, 74) if s else T.call(30, 80, 60, 88), Vector2i(2, 3))
	m.quadra([Vector3(X + .5, alto.call(52) + .02, Z - .6), Vector3(X + 1.65, alto.call(48) + .02, Z - .6), Vector3(X + 1.65, alto.call(48) + .02, Z + .6), Vector3(X + .5, alto.call(52) + .02, Z + .6)], Vector3.UP, T.call(118, 36, 130, 44)); m.caixa(Vector3(X + .75, alto.call(52), Z - .25), Vector3(X + 1.35, alto.call(44), Z + .25), T.call(39, 44, 55, 51))
	m.caixa(Vector3(X + 1.38, 0, Z + .45), Vector3(X + 1.78, .26, Z + .7), T.call(67, 94, 86, 104))
	for q in [[187, 88, 19, .70], [187, 88, 19, -.70], [45, 87, 8, .72], [45, 87, 8, -.72]]:
		var cx: float = X + q[0] / 49.0; var cy: float = maxf(alto.call(q[1]), q[2] / 49.0); var R: float = q[2] / 49.0; var l := signf(q[3]); var c := m.v.size(); var gr := .17 if q[2] > 10 else .03
		for k in 10: var a := TAU * k / 10; m.canto(Vector3(cx + cos(a) * R, cy + sin(a) * R, Z + q[3] + l * gr), Vector3(0, .3, l), uv.call(q[0] + cos(a) * q[2] * .96, q[1] - sin(a) * q[2] * .96))
		for k in range(1, 9): m.i.append_array([c, c + k, c + k + 1])
		for k in 10: var a := TAU * k / 10; var b := TAU * (k + 1) / 10; m.quadra([Vector3(cx + cos(a) * R, cy + sin(a) * R, Z + q[3]), Vector3(cx + cos(b) * R, cy + sin(b) * R, Z + q[3]), Vector3(cx + cos(b) * R, cy + sin(b) * R, Z + q[3] + l * gr), Vector3(cx + cos(a) * R, cy + sin(a) * R, Z + q[3] + l * gr)], Vector3(cos(a), sin(a), 0), T.call(172, 84, 175, 88))
	poe(m, "carro"); mancha(Vector3(X + 2.55, .012, Z), Vector2(5.4, 2.4)); barreira.append(Rect2(X - .15, Z - 1.0, 5.3, 2.0)); caixas.append(AABB(Vector3(X + .1, 0, Z - .84), Vector3(4.9, 1.1, 1.68))); caixas.append(AABB(Vector3(X + 1.9, 1.0, Z - .6), Vector3(1.8, .62, 1.2)))
func poco() -> void:
	var C := Vector3(-9.0, 0, 1.0); var m := Malha.new()
	for k in 10:
		var a := TAU * k / 10; var b := TAU * (k + 1) / 10; var P := func(t, r, y) -> Vector3: return C + Vector3(cos(t) * r, y, sin(t) * r)
		m.quadra([P.call(a, .72, .62), P.call(b, .72, .62), P.call(b, .78, 0), P.call(a, .78, 0)], Vector3(cos(a), .2, sin(a)).normalized(), Rect2(k * .2, .1, .2, .85), Vector2i.ONE, Color.WHITE, Color(.7, .7, .7)); m.quadra([P.call(a, .72, .62), P.call(b, .72, .62), P.call(b, .52, .62), P.call(a, .52, .62)], Vector3.UP, Rect2(k * .2, .2, .2, .25)); m.quadra([P.call(a, .52, .62), P.call(b, .52, .62), P.call(b, .5, .1), P.call(a, .5, .1)], -Vector3(cos(a), 0, sin(a)), Rect2(k * .2, .1, .2, .85), Vector2i.ONE, Color(.4, .4, .45), Color(.05, .05, .08))
		m.quadra([P.call(a, .5, .12), P.call(b, .5, .12), C + Vector3(0, .12, 0), C + Vector3(0, .12, 0)], Vector3.UP, Rect2(0, 0, .1, .1), Vector2i.ONE, Color(.05, .05, .08), Color(.05, .05, .08))
	poe(m, "poco_pedra"); m = Malha.new()
	for x: float in [-.66, .66]: m.barra(C + Vector3(x, 0, 0), C + Vector3(x, 1.95, 0), .055)
	m.barra(C + Vector3(-.8, 1.35, 0), C + Vector3(.8, 1.35, 0), .08); m.barra(C + Vector3(.8, 1.35, 0), C + Vector3(.95, 1.35, 0), .02); m.barra(C + Vector3(.95, 1.35, 0), C + Vector3(.95, 1.08, .1), .02); m.barra(C + Vector3(0, 1.3, 0), C + Vector3(0, .95, 0), .012); m.caixa(C + Vector3(-.12, .72, -.12), C + Vector3(.12, .96, .12)); escura(m); poe(m, "viga")
	m = Malha.new(); for z: int in [-1, 1]: m.quadra([C + Vector3(-.92, 2.35, 0), C + Vector3(.92, 2.35, 0), C + Vector3(1.0, 1.78, .72 * z), C + Vector3(-1.0, 1.78, .72 * z)], Vector3(0, .7, .7 * z), Rect2(0, 0, 1, 1), Vector2i(3, 2))
	poe(m, "poco_telha"); mancha(C + Vector3(0, .012, 0), Vector2(2.2, 2.0)); redondos.append([C.x, C.z, 1.0]); caixas.append(AABB(C - Vector3(.75, 0, .75), Vector3(1.5, .62, 1.5)))
func mancha(p: Vector3, t: Vector2) -> MeshInstance3D: var m := Malha.new(); m.quadra([Vector3(-t.x / 2, 0, -t.y / 2), Vector3(t.x / 2, 0, -t.y / 2), Vector3(t.x / 2, 0, t.y / 2), Vector3(-t.x / 2, 0, t.y / 2)], Vector3.UP, Rect2(0, 0, 1, 1), Vector2i(2, 2)); var o := poe(m, "chao", "ps1_sombra"); o.position = p; return o
func mata() -> void:                                             # pinheiros: placas com o desenho do jogo, viradas para a câmera em cada corte
	var R := RandomNumberGenerator.new(); R.seed = 11; var tam := [Vector2(136, 263), Vector2(165, 291), Vector2(116, 215), Vector2(144, 319)]; var L := [[Vector3(-8.8, 0, -2.8), "seca", Vector2(217, 211)]]
	for _n in 900:
		var p := Vector3(R.randf_range(-34, 40), 0, R.randf_range(-34, 34)); var j := R.randi_range(0, 3)
		if p.x > -10.5 and p.x < 13.5 and p.z > -5.4 and p.z < 10.5 or absf(p.z - 3.5) < 3.2: continue
		if p.x > -9.0 and p.x < 5.0 and p.z > -10.0 and p.z < -3.0: continue                    # vista dos fundos
		if p.x > 13.5 and p.z > -23.0 and p.z < 12.0 or p.x > 17.5 and p.z < 24.0 and p.z > -55.0: continue      # a fazenda e a mata dela
		if L.any(func(q): return Vector2(q[0].x - p.x, q[0].z - p.z).length() < 1.7): continue
		if CAMERAS.any(func(c): return Vector2(c[0].x - p.x, c[0].z - p.z).length() < 3.5): continue
		L.append([p, "pinheiro%d" % (j + 1), tam[j] * R.randf_range(.95, 1.35)])
	var M := {}
	for q in L:
		var t: Vector2 = q[2] / 49.0; var o := MeshInstance3D.new(); var m := Malha.new(); m.quadra([Vector3(-t.x / 2, t.y, 0), Vector3(t.x / 2, t.y, 0), Vector3(t.x / 2, -.04, 0), Vector3(-t.x / 2, -.04, 0)], Vector3(0, .5, .5), Rect2(0, 0, 1, 1), Vector2i(1, 3), Color(1.0, 1.0, 1.0), Color(.86, .88, .9)); o.mesh = m.pronta()
		if not M.has(q[1]): M[q[1]] = material(tex(q[1]))
		o.material_override = M[q[1]]; o.position = q[0]; add_child(o); placas.append(o)
	redondos.append([-8.8, -2.8, .4]); var m := Malha.new()
	for _n in 420:
		var p := Vector3(R.randf_range(-12, 15), 0, R.randf_range(-7, 10)); if absf(p.z - 3.5 - .5 * sin(p.x * .33 + 1)) < 1.9 or barreira.any(func(b): return b.size.x > .2 and b.size.y > .2 and b.grow(-.1).has_point(Vector2(p.x, p.z))) or Casa.VARANDA.has_point(Vector2(p.x, p.z)) or Casa.ESCADA.has_point(Vector2(p.x, p.z)): continue
		var w := R.randf_range(.22, .42); var a := R.randf() * PI
		for k in 2: var d := Vector3(cos(a + k * PI / 2), 0, sin(a + k * PI / 2)) * w; var y := Vector3(0, w * 1.3, 0); m.quadra([p - d + y, p + d + y, p + d, p - d], Vector3(0, .8, .3), Rect2(.02, .02, .96, .96))
	poe(m, "mato")

var laco: Laco
var dentro: Dentro                                           # a casa por dentro
var fresca := false                                              # acabou de arrumar o jogo e ninguém mexeu ainda
var pronto: Pronto; var no_pronto := true                       # a fazenda nova, em cenário pronto
var serra: Serra
var faz: Fazenda; var porta_fechada := Rect2(16.85, 1.4, .3, 4.8)
func fazenda() -> void:
	faz = Fazenda.new(); add_child(faz)
	barreira.append_array(Fazenda.barreiras()); barreira.append(porta_fechada); redondos.append_array(Fazenda.circulos()); caixas.append_array(Fazenda.solidos())
## Cabana, mata e fazenda antiga: demoram a montar. Só entram quando alguém escolhe o mapa antigo.
func monta_antigo() -> void:
	if faz: return
	chao(); cabana(); carro(); poco(); mata(); fazenda(); serra = Serra.new(); add_child(serra); laco.show()
	for n in ["neblina", "alcance", "tom"]: tinta_sangue.set_shader_parameter(n, NEBLINA if n == "neblina" else null)
# o portão da entrada e os mortos que esperam no milharal
func fazenda_vive(dt: float) -> void:
	var tem: bool = h.get("chave", false)
	if not tem and h.p.distance_to(Fazenda.PORTAO) < 2.0 and h.get("aviso_item", 0.0) <= 0: laco.avisa("Portão trancado")
	if tem and faz and faz.vigia(h.p, dt): barreira.erase(porta_fechada)
	laco.vive()

# ---------- quem anda
# Item de teste no degrau da cabana.
var chave: Node3D
func criar_chave() -> void:
	chave=Node3D.new()
	add_child(chave)
	chave.position=Vector3(-1.85,.12,1.99)
	var metal:=StandardMaterial3D.new()
	metal.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	metal.albedo_color=Color("ffe199")
	for i in 3:
		var parte:=MeshInstance3D.new()
		if i==0:
			var aro:=TorusMesh.new()
			aro.inner_radius=.06
			aro.outer_radius=.115
			parte.mesh=aro
			parte.position.x=-.15
		else:
			var bloco:=BoxMesh.new()
			bloco.size=Vector3(.29,.04,.045) if i==1 else Vector3(.05,.04,.10)
			parte.mesh=bloco
			parte.position=Vector3(.09,0,0) if i==1 else Vector3(.20,0,.05)
		parte.material_override=metal
		chave.add_child(parte)

# munição e curativos espalhados: [tipo, onde, altura]
const ITENS := [["municao", Vector2(38.6, -77.5), .0], ["municao", Vector2(43.3, -111.6), .76], ["curativo", Vector2(43.9, -111.3), .76],
	["municao", Vector2(36.5, -111.6), .53], ["curativo", Vector2(36.5, -110.9), 1.08], ["municao", Vector2(40.6, -111.0), .06],
	["municao", Vector2(94.4, -69.6), .98], ["curativo", Vector2(94.9, -69.6), .38], ["municao", Vector2(98.2, -64.8), .37]]
var itens: Array = []
func criar_itens() -> void:
	for q in ITENS:
		var o := MeshInstance3D.new(); var bx := BoxMesh.new(); bx.size = Vector3(.12, .05, .07) if q[0] == "municao" else Vector3(.24, .08, .16); o.mesh = bx
		var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; mt.albedo_texture = load("res://arte/fazenda/%s.png" % q[0]); mt.uv1_scale = Vector3(3, 2, 1)
		o.material_override = mt; add_child(o); o.position = Vector3(q[1].x, q[2] + bx.size.y * .5, q[1].y); o.set_meta("tipo", q[0]); itens.append(o)
var cintila := 0.0
func brilha_itens(dt: float) -> void:                            # item pequeno solta uma faisca de tempo em tempo
	cintila -= dt; if cintila > 0: return
	cintila = 1.5
	if dentro.ativo():
		for q in Dentro.COISAS:
			if q[1] == dentro.sala and not dentro.tem(q[0]) and q[0] in ["bala1", "bala2", "bala3", "vida1", "vida2", "cx12", "alicate"]: var o := Dentro.origem(q[1]); fagulha(Vector3(o.x + q[2].x, q[3] + .12, q[2].y), Vector3(0, .04, 0), .32, .010, Color("fff6d8"))
	else: for o in itens: if o.visible and h.p.distance_to(Vector2(o.position.x, o.position.z)) < 9.0: fagulha(o.position + Vector3(0, .10, 0), Vector3(0, .04, 0), .32, .012, Color("fff6d8"))
func achado() -> Node3D:
	for o in itens:
		if o.visible and h.p.distance_to(Vector2(o.position.x, o.position.z)) <= .95: return o
	return null

const PORTA_MATA := Vector2(41.95, -137.4)
const PE_DA_ESCADA := Vector2(90.75, -63.7)
func porta_da_fazenda() -> bool: return no_pronto and not dentro.ativo() and h.p.distance_to(Pronto.PORTA) <= 1.5
func perto_de_porta() -> bool: return porta_da_fazenda() or porta_dos_fundos() or (dentro.ativo() and str(dentro.perto().slice(0, 1)) == str(["porta"]))
func porta_dos_fundos() -> bool: return no_pronto and not dentro.ativo() and h.p.distance_to(Pronto.FUNDOS) <= 1.3
func passagem() -> Vector2:                                      # para onde a porta perto leva (zero = nenhuma)
	if h.p.distance_to(PORTA_MATA) <= .9: return Vector2(91.6, -63.8)
	if h.p.distance_to(PE_DA_ESCADA) <= .7: return Vector2(PORTA_MATA.x, -136.9)
	return Vector2.ZERO

func item_perto() -> bool:
	if dentro.ativo(): return not dentro.perto().is_empty()
	if porta_da_fazenda() or porta_dos_fundos(): return true
	if passagem() != Vector2.ZERO or not laco.perto().is_empty(): return true
	return (chave.visible and h.p.distance_to(Vector2(chave.position.x,chave.position.z))<=.68) or achado() != null

func pegar_item() -> bool:
	if not dentro.vez.is_empty() or not dentro.ver.is_empty(): return true
	if not item_perto(): return false
	if dentro.ativo(): return dentro.usa()
	if porta_dos_fundos():
		if dentro.tem("corrente"): dentro.viaja(Dentro.COZINHA, Vector2(4.5, .75), 0.0)
		else: toca("seco"); laco.avisa("Trancada por dentro")
		return true
	if porta_da_fazenda(): dentro.viaja(Dentro.SALA, Vector2(1.55, 4.9), PI); return true
	var vai := passagem()
	if vai != Vector2.ZERO:
		h.p = vai; h.v = Vector2.ZERO; h.empurra = Vector2.ZERO; atual = -1; toca("passo0", 3)
		h.aviso_texto = "Porão" if vai.x > 80.0 else "Lá fora"; h.aviso_item = 1.25
		return true
	if laco.usa(): return true
	var o := achado()
	if o == null:
		chave.hide(); h.chave = true; h.aviso_texto = "Chave coletada"
	elif o.get_meta("tipo") == "municao":
		o.hide(); ganha(0, PENTE); h.aviso_texto = "Munição +%d" % PENTE
	else:
		if h.vida >= 4:
			h.aviso_texto = "Vida cheia"; h.aviso_item = 1.25; return true
		o.hide(); h.vida = mini(4, h.vida + 2); h.aviso_texto = "Curativo usado"
	h.aviso_item=1.25
	return true

func nova() -> void:
	var la_dentro := dentro.antes_de_renascer()
	if not chave: criar_chave()
	chave.show()
	if itens.is_empty(): criar_itens()
	for o in itens: o.show()
	if homem: homem.queue_free(); h.sombra.queue_free()
	for z in zumbis: z.g.queue_free(); z.sombra.queue_free()
	zumbis = []; gotas = []; fagulhas = []; marcas.limpa(); for n in nodoas: n.queue_free()
	nodoas = []
	if faz: faz.aberto = false; faz.abertura = 0.0; if not barreira.has(porta_fechada): barreira.append(porta_fechada)
	homem = Gente.new(); add_child(homem); homem.monta(tex("homem")); h = {p = Vector2(.2, 3.2), v = Vector2.ZERO, giro = 0.0, fase = .25, vida = 4, tiros = PENTE, reserva = RESERVA, rec = 0.0, mira = 0.0, mirar = false, sobe = 0.0, espera = 0.0, coice = 0.0, soco = 0.0, chutando = false, golpe = 0, bateu = false, dor = 0.0, morto = 0.0, empurra = Vector2.ZERO, corre = false, arma = 0, outra = [], sombra = mancha(Vector3.ZERO, Vector2(.95, .7)), alvo3 = Vector3(3, 1, 3), a = Vector3(3, 1, 3), quem = null, mortos = 0}
	quadro = preload("res://codigo/camera_ancorada.gd").new(); atual=-1; camera(0.0); for p in ([] if no_pronto else [Vector2(-6.8, 3.4), Vector2(9.6, 2.6), Vector2(2.4, -4.4)]): nasce(p)
	laco.nova()
	if no_pronto: entra_pronto()
	if la_dentro: dentro.renasce()
	fresca = true
func entra_pronto() -> void:
	h.p = Pronto.COMECO; h.giro = PI; atual = -1; pronto.qual = -1; camera(0.0)
	marcas.prepara()
	for p in Pronto.MORTOS: nasce(p)
	for m in lista:
		if m in Pronto.tintas.values() or m in Dentro.tintas.values(): continue
		# luz e neblina da fazenda nova em quem anda por ela
		m.set_shader_parameter("neblina", NEBLINA); m.set_shader_parameter("alcance", Vector2(10, 62)); m.set_shader_parameter("tom", Vector3.ONE)
		for n in ["gente", "zumbi"]:                             # pele e pano lisos, sem quadradinho
			if m.shader.resource_path.get_file() == n + ".gdshader":
				m.shader = load("res://codigo/%s_fora.gdshader" % n); var t: Texture2D = m.get_shader_parameter("tex")
				for q in ["homem", "zumbi"]: if t and t.resource_path.ends_with("arte/%s.png" % q): m.set_shader_parameter("tex", load("res://arte/dentro/pele_%s.png" % q))
	pronto.mostra(atual)
var fraco := false                                               # o aparelho não segura 50 quadros por segundo (quem mede é a tela)
var nascidos := 0
# a câmera do momento mostra quem está em pé neste ponto?
func no_quadro(p: Vector2) -> bool:
	for y in [.25, 1.0, 1.65]: if cam.is_position_in_frustum(Vector3(p.x, y + Casa.altura(p), p.y)): return true
	return false
func nasce(p: Vector2) -> void: var g := Gente.new(); add_child(g); var tipo := "podre" if FileAccess.file_exists("res://gente/podre.json") and (nascidos % 2 == 0) else "zumbi"; nascidos += 1; g.monta(tex(tipo), .88, false, tipo, [0,4,1,2][(nascidos - 1) % 4]); zumbis.append({g = g, p = p, giro = 0.0, fase = randf(), vida = 4.0, dor = 0.0, bote = 0.0, cai = 0.0, geme = randf_range(1, 5), vel = randf_range(.9, 1.15), manca = 0.0, v = Vector2.ZERO, empurra = Vector2.ZERO, sombra = mancha(Vector3.ZERO, Vector2(.95, .7))})
func anda_para(p: Vector2, d: Vector2, r: float) -> Vector2:     # encosta e escorrega
	p += d
	for b in barreira:
		var q: Rect2 = b.grow(r); if not q.has_point(p): continue
		var f := [p.x - q.position.x, q.end.x - p.x, p.y - q.position.y, q.end.y - p.y]; var k: int = f.find(f.min()); if k < 2: p.x = q.position.x if k == 0 else q.end.x
		else: p.y = q.position.y if k == 2 else q.end.y
	for c in redondos: var e := p - Vector2(c[0], c[1]); if e.length() < c[2] + r: p = Vector2(c[0], c[1]) + e.normalized() * (c[2] + r)
	return Fazenda.prende(p)
# Colisão circular contínua no plano. Passos curtos impedem atravessar
# outro corpo ao correr ou dar o avanço de um soco; paredes continuam sólidas.
func anda_corpo(p: Vector2, d: Vector2, raio: float, proprio = null) -> Vector2:
	var outros := []
	if proprio != null and h.morto <= 0: outros.append([h.p, RAIO_HOMEM])
	for z in zumbis:
		if not is_same(z, proprio) and z.vida > 0: outros.append([z.p, DIST_MORDIDA-RAIO_HOMEM if z.bote>0 and proprio==null else RAIO_ZUMBI])
	var n := maxi(1, ceili(d.length() / .055))
	for _i in n:
		var antigo := p
		var novo := anda_para(p, d / n, .24)
		for _j in 3:
			for o in outros:
				var e: Vector2 = novo - o[0]
				var r: float = raio + o[1]
				if e.length_squared() >= r * r: continue
				var normal := e.normalized()
				if e.length_squared() < .000001:
					normal = (antigo - o[0]).normalized()
					if normal == Vector2.ZERO: normal = Vector2.RIGHT
				novo = anda_para(novo, normal * (r - e.length()), .24)
		var livre := true
		for o in outros:
			var r: float = raio + o[1]
			# Permite sair se já existia sobreposição (ex.: nascimento encostado).
			if novo.distance_to(o[0]) < minf(r - .003, antigo.distance_to(o[0]) - .001): livre = false; break
		if livre: p = novo
	return p

# Quem está do outro lado da beirada da varanda vai primeiro até a escada.
func rumo(p: Vector2, direto: Vector2) -> Vector2:
	var escada := Casa.ESCADA; var piso := Casa.PISO; var borda := Casa.VARANDA.end.y
	if h.p.x > 20.0:
		escada = Fazenda.ESCADA2; piso = Fazenda.PISO2; borda = Fazenda.VARANDA2.end.y
	var cima := Casa.altura(p) >= piso - .001; var la := Casa.altura(h.p) >= piso - .001
	if cima == la: return direto
	var meio := escada.position.x + escada.size.x / 2
	var alto := borda - .45; var baixo := escada.end.y + .25
	var perto := Vector2(meio, baixo) if la else Vector2(meio, alto)
	if absf(p.x - meio) < .25 and p.y > alto - .1 and p.y < baixo + .1: perto = Vector2(meio, alto) if la else Vector2(meio, baixo + .1)
	return perto - p
func alvo_soco(olha: Vector2, alcance: float) -> Dictionary:
	var alvo0 := {}; var dist := alcance
	for z in zumbis:
		var e: Vector2 = z.p - h.p
		if z.vida <= 0 or e.length() >= dist or e.normalized().dot(olha) <= .43: continue
		alvo0 = z; dist = e.length()
	return alvo0
func camera_original() -> void:                                           # corte seco quando ele sai da área da câmera
	var CAMERAS: Array = Dentro.cameras() if dentro.ativo() else Pronto.CAMERAS if no_pronto else Mundo.CAMERAS
	if atual >= 0 and (CAMERAS[atual][3] as Rect2).grow(.45).has_point(h.p): return
	var n := maxi(0, atual)
	for k in CAMERAS.size(): if CAMERAS[k][3].has_point(h.p): n = k; break
	if n == atual: return
	atual = n; var c: Array = CAMERAS[n]; cam.position = c[0]; cam.look_at(c[1]); abre()
	if dentro.ativo(): dentro.mostra_paredes(cam.position)
	elif no_pronto: pronto.mostra(atual)
	for o in placas: var d: Vector3 = cam.position - o.position; o.rotation.y = atan2(d.x, d.z)
func camera(dt: float) -> void:
	var anterior := atual
	camera_original()
	if no_pronto and not dentro.ativo(): pronto.segue(cam, atual, h.p, dt, h.mirar, razao)
	if serra: serra.visible = h.p.x < 80.0; serra.segue(cam.position)
	if atual != anterior:
		if anterior >= 0: quadro.restante=.30
		quadro.yaw=atan2(cam.basis.z.x,cam.basis.z.z)
	quadro.atualizar(h,dt)
	if h.mirar:
		if atual != anterior and anterior >= 0:                  # a câmera trocou: a cruz continua no mesmo lugar do mundo
			if not cruz_em(ponto_mira): cruz_a_frente()
		elif toque: poe_cruz(pe_da_cruz() + solta)               # a cruz anda junto com ele
		mao(dt)
		mirado(); ponto_laser = fim_do_fio()
	var luz := Vector4(h.p.x,h.p.y,sin(h.giro),cos(h.giro))
	for mat in materiais_cenario:
		mat.set_shader_parameter("guia",luz)

func toca(n: String, db := 0.0, pos := Vector3.INF) -> void:
	if mudo or (n == "poe" and audio_licenciado.has("tira")): return
	var chave := n
	if n.begins_with("geme"): chave = "geme%d" % (int(n.right(1)) % 2)
	var clips: Array = audio_licenciado.get(chave, [])
	var stream: AudioStream = clips.pick_random() if not clips.is_empty() else sons.get(n,sons.get({"mordida":"acerta","ataca0":"geme0","ataca1":"geme1","ferido0":"geme0","ferido1":"geme1","morte_heroi":"dor"}.get(n,"")))
	if not stream: return
	var categoria := chave.rstrip("0123456789")
	var nivel := db - 4.0
	if not clips.is_empty(): nivel = float(MIX_DB.get(categoria, -12.0)) + clampf(db * .35,-8.0,3.0)
	var pitch := 1.0 if chave in ["tiro","seco","tira","capsula","geme0","geme1","ataca0","ataca1","ferido0","ferido1"] else randf_range(.98,1.02)
	if pos != Vector3.INF:
		var p: AudioStreamPlayer3D = null
		for f in audio_espacial:
			if not f.playing: p = f; break
		if p == null: return # nunca corta um grunhido ou ataque já em reprodução
		p.global_position = pos; p.stream = stream; p.pitch_scale = pitch; p.volume_db = nivel; p.play()
	else:
		var p: AudioStreamPlayer = get_node("s%d" % vez)
		vez = (vez + 1) % 12; p.stream = stream; p.pitch_scale = pitch; p.volume_db = nivel; p.play()
func voz_zumbi(z: Dictionary, evento: String, db := 0.0) -> void:
	var g: Gente = z.g
	var voz := g.jeito % 2
	var pos := Vector3(z.p.x,1.40+Casa.altura(z.p),z.p.y)
	toca("%s%d" % [evento,voz],db,pos)
func audio_atualiza() -> void:
	audio_ouvinte.global_position = Vector3(h.p.x,1.45+Casa.altura(h.p),h.p.y)
	var frente := -cam.global_basis.z; frente.y = 0
	if frente.length_squared() > .01: audio_ouvinte.global_basis = Basis.looking_at(frente.normalized(),Vector3.UP)
	if mudo:
		for f in audio_espacial: f.stop()
		for i in 12: get_node("s%d" % i).stop()

func respinga(p: Vector3, n: int, d: Vector3) -> void: for k in n: var f := randf(); gotas.append([p, d * lerpf(.4, 2.6, f) + Vector3(randf_range(-1, 1), randf_range(-.3, 1.3), randf_range(-1, 1)) * lerpf(.75, .4, f), randf_range(.45, .95), [Color("7b3c3c"), Color("4a1a1c"), Color("5e2426")][k % 3], randf_range(.006, .017)])

# ---------- mira do protótipo "todas as direções". A cruz é presa ao herói e anda num plano da altura da arma:
# ela gira em volta dele e o laser sai reto por ela, então nunca aponta para o teto nem para o chão. Só o zumbi debaixo da cruz muda a altura.
var cruz := Vector2(213, 120)                                    # lugar da cruz na tela, em pontos do quadro
var solta := Vector2.ZERO; var ponto_mira := Vector3.ZERO        # quanto a cruz está longe dele na tela; que ponto do plano ela aponta
var tremor := Vector2(.10, .55); var calmo := 0.0; var balanco := Vector2.ZERO; var recuo := 0.0; var puxada := 0.0; var relogio_mira := 0.0
const ALTURA_ARMA := 1.60
func plano_mira() -> float: var chao := Casa.altura(h.p); return chao + clampf(cam.global_position.y - chao - .65, .5, ALTURA_ARMA)      # câmera baixa: plano mais baixo, senão uma tremida vira um pulo
const PARTES := [[Gente.CABECA, -1, .135], [Gente.PEITO, Gente.PESCOCO, .19], [Gente.PELVE, Gente.PEITO, .17],
	[Gente.BRACO_D, Gente.ANTE_D, .075], [Gente.ANTE_D, Gente.MAO_D, .07], [Gente.BRACO_E, Gente.ANTE_E, .075], [Gente.ANTE_E, Gente.MAO_E, .07],
	[Gente.COXA_D, Gente.CANELA_D, .105], [Gente.CANELA_D, Gente.PE_D, .10], [Gente.COXA_E, Gente.CANELA_E, .105], [Gente.CANELA_E, Gente.PE_E, .10]]
func osso(z: Dictionary, k: int) -> Vector3: return z.g.esq.global_transform * z.g.esq.get_bone_global_pose(k).origin
func trecho(z: Dictionary, q: Array) -> Array: var k := PARTES.find(q) * 2; var p := trechos(z.g); return [p[k], p[k + 1]]
func trechos(g: Gente) -> PackedVector3Array:                    # as duas pontas de cada parte do corpo, na ordem de PARTES. Só refaz a conta quando ele se mexe
	var esq := g.esq; var T := esq.global_transform
	if g.alvos_v == g.versao and g.alvos_T == T: return g.alvos
	var p := PackedVector3Array()
	for q: Array in PARTES:
		var A: Transform3D = T * esq.get_bone_global_pose(q[0])
		if q[1] < 0: p.append(A * Vector3(0, .01, 0)); p.append(A * Vector3(0, .15, 0)); continue
		var b: Vector3 = T * esq.get_bone_global_pose(q[1]).origin
		p.append(A.origin); p.append(A.origin.lerp(b, .45) if q[0] == Gente.PEITO else b)      # o peito acaba no ombro: antes subia até o rosto e roubava o tiro da cabeça
	g.alvos = p; g.alvos_v = g.versao; g.alvos_T = T; return p
func poe_cruz(p: Vector2) -> void: var folga := tela * .02; cruz = p.clamp(folga, tela - folga); solta = cruz - pe_da_cruz()
func pe_da_cruz() -> Vector2: var q := Vector3(h.p.x, plano_mira(), h.p.y); return tela * .5 if cam.is_position_behind(q) else cam.unproject_position(q)
func arrasta_cruz(d: Vector2) -> void: puxada += d.length(); poe_cruz(cruz + d)
func mao(dt: float) -> void:                                     # a mão treme pouco, firma quando ele para e solta quando corre a cruz; o tiro joga a cruz para cima
	relogio_mira += dt; var lado := tela.y; var v := puxada / maxf(dt, .001) / lado; puxada = 0.0; var anda: bool = (h.v as Vector2).length() > .2
	calmo = clampf(calmo + (-2.2 if v > .22 else .1 if v > .07 else (-1.2 if calmo > .45 else .5) if anda else .95) * dt, 0, 1)
	var q := deg_to_rad(tremor.x + tremor.y * pow(1 - calmo, 1.4)) * clampf(solta.length(), lado * .13, lado * .74); var T := relogio_mira
	balanco = q * Vector2(sin(T * 1.6 + 2) * .6 + sin(T * 3.9) * .3, sin(T * 2.1) * .62 + sin(T * 4.7 + 1.3) * .34)
	recuo = move_toward(recuo, 0, (.09 * lado + 9 * recuo) * dt)
func cruz_em(p: Vector3) -> bool:                                # leva a cruz a um ponto do mundo, se ele aparece na tela
	if cam.is_position_behind(p): return false
	var u := cam.unproject_position(p)
	if not Rect2(Vector2.ZERO, tela).grow(-tela.y * .04).has_point(u): return false
	poe_cruz(u); return true
func cruz_a_frente() -> void:                                    # nasce reta na frente dele, o mais longe que couber na tela
	var o := Vector3(h.p.x, plano_mira(), h.p.y); var d := Vector3(sin(h.giro), 0, cos(h.giro)); var longe := minf(3.1, bate(o, d, 3.2) - .02)
	while longe > .35:
		if cruz_em(o + d * longe): return
		longe -= .15
	if not cam.is_position_behind(o + d * .5): poe_cruz(cam.unproject_position(o + d * .5))
func bate(o: Vector3, d: Vector3, longe: float) -> float:        # até onde um raio vai antes de parede ou chão
	for c: AABB in caixas:
		var hit = c.intersects_segment(o, o + d * longe)
		if hit != null and not c.has_point(o): longe = minf(longe, o.distance_to(hit))
	if d.y >= 0 and o.y >= Casa.CHAO_ALTO: return longe             # para cima ou reto na altura da arma nunca acha chão
	var t := .1; var antes := 0.0
	while t < longe:
		var y := o.y + d.y * t
		if y < Casa.CHAO_ALTO and y < Casa.altura(Vector2(o.x + d.x * t, o.z + d.z * t)):
			for _i in 9: var meio := (antes + t) * .5; var w := o + d * meio; if w.y < Casa.altura(Vector2(w.x, w.z)): t = meio
			else: antes = meio
			return t
		antes = t; t += .12 + t * .02
	return longe
func mirado() -> void:
	h.quem = null; h.barrado = false; h.desvio = false
	if not h.mirar: h.alvo3 = Vector3(h.p.x + sin(h.giro) * 3, 1.2 + Casa.altura(h.p), h.p.y + cos(h.giro) * 3); return
	alvo = (cruz + balanco - Vector2(0, recuo)).clamp(Vector2.ZERO, tela)
	var o := cam.project_ray_origin(alvo); var d := cam.project_ray_normal(alvo)
	var fundo := bate(o, d, 60.0); var folga := 2 * tan(deg_to_rad(cam.fov) / 2) * .012; var melhor := INF; var rente := INF      # rente: a cruz passou do lado do zumbi, sem estar nele
	var fim := o + d * 60.0
	for z: Dictionary in zumbis:
		if z.vida <= 0: continue
		var v: Vector3 = z.g.global_position - o; var s := v.dot(d)
		if s < -1.0: continue
		v.y += .9; s = v.dot(d); if (v - d * s).length() > 1.9 + folga * maxf(0, s + 2.0): continue      # a cruz passa longe dele: nem olha parte por parte
		var nota := INF; var onde_t := 0.0; var parte := 0; var pontas := trechos(z.g)
		for k in PARTES.size():
			var par := Geometry3D.get_closest_points_between_segments(o, fim, pontas[k * 2], pontas[k * 2 + 1])
			var t := (par[0] - o).dot(d); var r: float = par[0].distance_to(par[1]) / (PARTES[k][2] + folga * t)
			if t > .2 and r < nota: nota = r; onde_t = t; parte = PARTES[k][0]
		var pe := Vector3(z.p.x, Casa.altura(z.p), z.p.y); var eixo := Geometry3D.get_closest_points_between_segments(o, o + d * 60.0, pe, pe + Vector3(0, 1.75, 0)); var te := (eixo[0] - o).dot(d)
		if eixo[0].distance_to(eixo[1]) < .45 and te < fundo + .05 and te < rente: rente = te
		if nota < 1.0 and onde_t < fundo + .05 and onde_t < melhor: melhor = onde_t; h.quem = z; h.parte = parte
	var cano: Vector3 = homem.boca(); var pronta: bool = h.sobe > .85; var peito := Vector3(h.p.x, plano_mira(), h.p.y)
	if h.quem:
		h.alvo3 = o + d * melhor; ponto_mira = h.alvo3; var para: Vector2 = Vector2(h.alvo3.x, h.alvo3.z) - h.p
		if para.length() > .33: quadro.azimute = atan2(para.x, para.y)
	elif rente < INF and Vector2(o.x + d.x * rente - h.p.x, o.z + d.z * rente - h.p.y).length() > .45:      # do lado do zumbi a arma fica na altura da cruz: escapar do joelho não joga a mira para o peito. Não puxa para ele: passa raspando
		ponto_mira = o + d * rente; var para := Vector2(ponto_mira.x - h.p.x, ponto_mira.z - h.p.y); quadro.azimute = atan2(para.x, para.y)
		var de := cano if pronta and ponto_mira.distance_to(cano) > .25 else peito; var r := (ponto_mira - de).normalized(); h.alvo3 = de + r * bate(de, r, 18.0)
	else:                                                        # onde o olhar cruza o plano da arma; olhando acima dele, é só o rumo, bem longe
		var t := (peito.y - o.y) / d.y if absf(d.y) > .001 else -1.0; var plano := Vector3(d.x, 0, d.z).normalized()
		ponto_mira = o + d * t if t > 0 and t < 60 else Vector3(o.x, peito.y, o.z) + plano * 60
		var para := Vector2(ponto_mira.x - peito.x, ponto_mira.z - peito.z)
		if para.length() > .33: quadro.azimute = atan2(para.x, para.y)
		var reto := Vector3(sin(quadro.azimute), 0, cos(quadro.azimute)); var ate := bate(peito, reto, 18.0); h.alvo3 = peito + reto * ate
		if pronta and para.length() > .33:                       # o laser sai do cano e passa bem no meio da cruz
			var r := (ponto_mira - cano).normalized()
			if ponto_mira.distance_to(cano) > .25 and r.dot(reto) > .9 and absf(r.y) < .6: h.alvo3 = cano + r * bate(cano, r, 18.0)
		var visto := o + d * fundo; visto.y = clampf(visto.y, peito.y - .45, peito.y + .45)
		if fundo < 60 and ate < para.length() - .02 and (t < 0 or fundo < t):      # a cruz está em cima de uma parede: a bala bate nela ali, sem subir para o teto
			var v: Vector2 = Vector2(visto.x, visto.z) - h.p; ponto_mira = visto; h.alvo3 = visto
			if v.length() > .33: quadro.azimute = atan2(v.x, v.y)
	# Zumbi no caminho da bala: é ele que leva, mesmo com a cruz no de trás.
	if h.sobe > .8:
		var b := homem.boca(); var r: Vector3 = h.alvo3 - b; var cheio := r.length(); var chega := cheio - .30
		if cheio > .5:
			for z in zumbis:
				if z.vida <= 0 or is_same(z, h.quem): continue
				var w: Vector3 = z.g.global_position + Vector3(0, .9, 0) - b; if (w - r * (w.dot(r) / (cheio * cheio))).length() > 1.9: continue
				var pontas := trechos(z.g)
				for k in PARTES.size():
					var par := Geometry3D.get_closest_points_between_segments(b, h.alvo3, pontas[k * 2], pontas[k * 2 + 1]); var t := b.distance_to(par[0])
					if t < chega and par[0].distance_to(par[1]) < PARTES[k][2]: chega = t; h.quem = z; h.parte = PARTES[k][0]
			if chega < cheio - .30: h.alvo3 = b + r / cheio * chega; h.desvio = true
	# Parede entre a arma e o ponto: a bala para nela, e a cruz avisa.
	if h.sobe > .8:
		var boca := homem.boca(); var meio := Vector3(h.p.x, boca.y, h.p.y)
		for c in caixas:
			var hit = c.intersects_segment(meio, h.alvo3)
			if hit != null and not c.has_point(meio) and hit.distance_to(h.alvo3) > .12: h.alvo3 = hit; h.quem = null; h.barrado = true
## O que se vê debaixo da cruz: é ali que a bala marca. A mira não muda; só a parede sólida no meio do caminho impede.
func debaixo_da_cruz() -> Dictionary:
	if h.quem or h.barrado: return {}
	var r := marcas.acha(cam.project_ray_origin(alvo), cam.project_ray_normal(alvo), 60.0, true); if r.is_empty(): return {}
	var b := Vector3(h.p.x, plano_mira(), h.p.y); var p: Vector3 = r.p + r.n * .1
	for c: AABB in caixas:
		if maxf(c.size.x, c.size.z) < 1.5: continue                 # cadeira e coisa pequena não tapam
		if not c.grow(.3).has_point(p) and not c.has_point(b) and c.grow(-minf(.1, minf(c.size.x, minf(c.size.y, c.size.z)) * .4)).intersects_segment(b, p) != null: return {}
	return r
func fim_do_fio() -> Vector3:                                    # o laser termina na cruz quando há parede, chão ou coisa debaixo dela
	var b := homem.boca(); return ponto_mira if ponto_mira.distance_to(b) < h.alvo3.distance_to(b) and debaixo_da_cruz() else h.alvo3
func livre(a: Vector3, b: Vector3) -> bool:                    # nada sólido entre os dois pontos
	return not caixas.any(func(c): return c.intersects_segment(a, b) != null)

func troca_mira() -> void:
	if h.morto > 0: return
	h.mirar = not h.mirar
	h.pede = false
	if h.mirar:
		quadro.azimute = h.giro; calmo = 0.0; recuo = 0.0; puxada = 0.0; cruz_a_frente()      # nada automático: quem mira é o jogador
		mirado()
## Tudo que faz o golpe pesar: o tempo prende um instante, a câmera sacode, o aparelho vibra.
var marcas := Marcas.new()
func impacto(para: float, sacode: float, vibra := 0) -> void:
	congela = maxf(congela, para); treme = minf(1, treme + sacode); if vibra > 0 and toque and not mudo: Input.vibrate_handheld(vibra)
func fagulha(p: Vector3, v: Vector3, vida: float, tam: float, cor: Color, tipo := 0) -> void: if fagulhas.size() < 90: fagulhas.append([p, v, vida, tam, cor, tipo, vida])      # tipo 0 fumaça e poeira, 1 cápsula
func poeira(p: Vector3, n: int, f: float) -> void: for k in n: fagulha(p + Vector3(randf_range(-.1, .1), .03, randf_range(-.1, .1)), Vector3(randf_range(-f, f), randf_range(.15, .5) * f, randf_range(-f, f)), randf_range(.25, .5), randf_range(.03, .06), [Color("a98a66"), Color("c4a57c"), Color("8f7355")][k % 3])
func suja(p: Vector3, t: float) -> void:                         # sangue que fica no chão
	var m := Malha.new(); var c := Vector3(p.x, Casa.altura(Vector2(p.x, p.z)) + .013 + randf() * .004, p.z); var g := randf() * TAU; var R := []
	for k in 9: var a := g + TAU * k / 9; R.append(c + Vector3(cos(a), 0, sin(a)) * t * randf_range(.45, 1.0))
	for k in 9: m.quadra([c, c, R[k], R[(k + 1) % 9]], Vector3.UP, Rect2(0, 0, 1, 1))
	var o := MeshInstance3D.new(); o.mesh = m.pronta(); o.material_override = tinta_sangue; add_child(o); nodoas.append(o); if nodoas.size() > 36: nodoas.pop_front().queue_free()
var tinta_sangue: ShaderMaterial; var pouso := Vector3.ZERO
func chumbo(b: Vector3, d: Vector3) -> void:                     # a 12: de perto derruba, e o chumbo abre e pega quem esta colado
	var longe := b.distance_to(h.alvo3); var q = h.quem
	if q != null:
		var parte: int = h.parte; reacao_tiro(q, parte); fere(q, q.vida if parte == Gente.CABECA or (longe < 4.5 and parte in [Gente.PEITO, Gente.PELVE]) else 3.0 if longe < 7.0 else 1.5, h.alvo3, 4.2 if longe < 4.5 else 2.4, parte); toca("cabeca" if parte == Gente.CABECA else "acerta", 0, h.alvo3); impacto(.06, .2, 0)
	for k in 7:                                                   # cada chumbo abre um pouco e deixa a sua marca
		var abre_ := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * (.055 if k else 0.0); var r := (d + abre_).normalized()
		var bateu := marcas.acha(cam.global_position, (pouso + abre_ * b.distance_to(pouso) - cam.global_position).normalized(), 60.0, true) if q == null else {}
		if q == null: marcas.impacto(bateu, r, 1.0 if k == 0 else .3)
		elif k > 0 and k < 5: q.g.fura(h.alvo3 + (r - d) * longe, d, h.parte)
	for z in zumbis:
		if is_same(z, q) or z.vida <= 0: continue
		var c := osso(z, Gente.PEITO); var t := (c - b).dot(d)
		if t > .3 and t < minf(6.0, longe + .6) and (b + d * t).distance_to(c) < .22 + t * .07 and livre(b, c): reacao_tiro(z, Gente.PEITO); fere(z, 1.6, c, 2.2, Gente.PEITO)
func atira() -> void:
	if not h.mirar or h.morto > 0 or h.rec > 0 or h.soco > 0: return
	if h.espera > 0 or h.sobe < .85 or quadro.preparo<.96 or absf(angle_difference(h.giro,quadro.azimute))>.17: h.pede = true; return
	h.pede = false
	if h.tiros <= 0:
		toca("seco")
		if h.reserva <= 0: laco.avisa("Sem munição")
		recarrega(); return
	h.tiros -= 1; h.espera = .85 if h.arma == 1 else .24; h.coice = 1.0; h.fuma = .7; brilho = .05; giro_fogo = randf() * TAU; rastro = .035; claro = 1.0; toca("tiro", 4); mirado(); fim_tiro = h.alvo3; recuo = clampf(alvo.distance_to(cam.unproject_position(homem.boca())) * .1, .02 * tela.y, .055 * tela.y); calmo = 0.0; impacto(0, .30 if h.arma == 1 else .10, 60 if h.arma == 1 else 32)
	var b := homem.boca(); var d: Vector3 = (h.alvo3 - b).normalized(); var lado := d.cross(Vector3.UP).normalized(); homem.tiro(); homem.vazia = h.tiros <= 0;  h.empurra -= Vector2(d.x, d.z) * .35
	fagulha(b - d * .14 + Vector3(0, .03, 0), lado * randf_range(1.0, 1.7) + Vector3(0, randf_range(1.0, 1.6), 0) - d * .4, 1.6, .011, Color("d3a85a"), 1)
	for k in 4: fagulha(b + d * .06 * k, d * (1.1 - k * .2) + Vector3(0, .25 + .1 * k, 0), randf_range(.14, .32), .012 + .006 * k, Color("b9beb4") if k % 2 else Color("98a19a"))
	var cruz_ := debaixo_da_cruz(); var bateu_ := cruz_ if cruz_ else marcas.acha(b, d)
	fim_tiro = fim_do_fio(); if h.quem == null and bateu_: pouso = bateu_.p; d = (pouso - b).normalized()
	for z in zumbis:                                              # morto no chão também leva
		if z.vida > 0 or h.quem: continue
		for q in PARTES:
			var ab := trecho(z, q); var par := Geometry3D.get_closest_points_between_segments(b, b + d * 25.0, ab[0], ab[1])
			if par[0].distance_to(par[1]) < q[2] and (not bateu_ or b.distance_to(par[0]) < b.distance_to(bateu_.p) + .1): z.g.fura(par[0], d, q[0]); respinga(par[0], 12, -d * .8 + Vector3(0, .8, 0)); break
	if h.quem:                                                    # a bala entra no corpo; o sangue vai na parede de trás
		h.quem.g.fura(h.alvo3, d, h.parte)
		if bateu_ and (bateu_.p - h.alvo3).dot(d) > 0 and h.alvo3.distance_to(bateu_.p) < 3.0: marcas.poe(bateu_, randf_range(.55, .85) * (1.35 if h.parte == Gente.CABECA else 1.0), Marcas.SANGUE); marcas.poe(bateu_, .14)
		for k in 5: fagulha(h.alvo3, d * randf_range(.3, 1.6) + Vector3(randf_range(-.3, .3), randf_range(0, .5), randf_range(-.3, .3)), randf_range(.18, .36), randf_range(.03, .055), Color("5e2426") if k % 2 else Color("7b3c3c"))
	if h.arma == 1: chumbo(b, d)
	elif h.quem:
		reacao_tiro(h.quem,h.parte)
		fere(h.quem, h.quem.vida if h.parte == Gente.CABECA else 2.0 if h.parte == Gente.PEITO or h.parte == Gente.PELVE else .7, h.alvo3, 1.8, h.parte); toca("cabeca" if h.parte == Gente.CABECA else "acerta", 0,h.alvo3)
	else: marcas.impacto(bateu_, d)
	if h.tiros <= 0: recarrega()
var giro_fogo := 0.0; var rastro := 0.0
func pente() -> int: return 5 if h.get("arma", 0) == 1 else PENTE
func demora() -> float: return 2.1 if h.get("arma", 0) == 1 else RECARGA
func ganha(arma: int, n: int) -> void:                           # municao vai para a arma certa, esteja na mao ou nao
	if arma == h.get("arma", 0): h.reserva += n
	elif not h.outra.is_empty(): h.outra[1] += n
	else: h.outra = [0, n]
func tem_doze() -> bool: return dentro != null and dentro.tem("doze")
func troca_arma() -> void:
	if not tem_doze() or h.morto > 0 or h.rec > 0 or h.soco > 0: return
	if h.outra.is_empty(): h.outra = [0, 0]
	var o: Array = h.outra; h.outra = [h.tiros, h.reserva]; h.tiros = o[0]; h.reserva = o[1]; h.arma = 1 - int(h.arma); h.pede = false; h.sobe = minf(h.sobe, .3); homem.segura(h.arma); if dentro.ativo(): dentro.veste(homem)
	toca("tira")
func recarrega() -> void: if h.rec <= 0 and h.tiros < pente() and h.reserva > 0 and h.morto <= 0 and h.soco <= 0: h.rec = demora(); toca("tira")
func vira_para_ameaca(alcance: float) -> void:
	var m = null; var k := alcance
	for z in zumbis:
		if z.vida > 0 and z.p.distance_to(h.p) < k: k=z.p.distance_to(h.p); m=z
	if m: h.giro=atan2(m.p.x-h.p.x,m.p.y-h.p.y)

func soca() -> void:
	if h.morto > 0 or h.rec > 0 or h.soco > 0: return
	h.soco=SOCO; h.chutando=false; h.bateu=false; h.golpe=1-h.golpe; h.pede=false
	h.v *= .35; toca("golpe",-3); vira_para_ameaca(1.9)

func chuta() -> void:
	if h.morto > 0 or h.rec > 0 or h.soco > 0: return
	h.soco=CHUTE; h.chutando=true; h.bateu=false; h.pede=false; h.chute_raiz=Vector2.ZERO
	h.v=Vector2.ZERO; h.mirar=false; toca("golpe",0); vira_para_ameaca(1.55)
func reacao_tiro(z: Dictionary,osso: int) -> void:
	z.membro=osso; z.v=Vector2.ZERO
	# perna: dobra o joelho no chão e demora a levantar; resto: vai para trás na hora
	z.dura=1.0 if osso>=Gente.COXA_D else .68
	z.reacao=z.dura; z.dor=maxf(z.dor,z.dura)
	var l: Vector3=z.g.global_transform.affine_inverse()*h.alvo3 if h.has("alvo3") else Vector3.ZERO
	z.lado_tiro=clampf(l.x/.14,-1,1)
	if osso>=Gente.COXA_D: z.manca=maxf(z.manca,3.2)
	elif osso in [Gente.BRACO_D,Gente.BRACO_E,Gente.ANTE_D,Gente.ANTE_E]: z.braco_ferido=maxf(z.braco_ferido,2.5)

func pose_ferido(z: Dictionary,g: Gente,dt: float) -> void:
	z.braco_ferido=maxf(0,z.get("braco_ferido",0.0)-dt)
	z.reacao=maxf(0,z.get("reacao",0.0)-dt)
	var osso: int=z.get("membro",Gente.PEITO)
	var direito: bool=osso in [Gente.BRACO_D,Gente.ANTE_D,Gente.COXA_D,Gente.CANELA_D]
	var lado := -1.0 if direito else 1.0
	var dura: float=z.get("dura",.68); var passou: float=dura-z.reacao
	var peso := smoothstep(0.0,.07,passou)*(1.0-smoothstep(dura*.25,dura,passou)) if z.reacao>0 else 0.0      # a bala chega de uma vez; o corpo volta devagar
	if osso>=Gente.COXA_D:
		var joelho := smoothstep(0.0,.16,passou)*(1.0-smoothstep(dura*.55,dura,passou)) if z.reacao>0 else 0.0
		var manco := .28*smoothstep(0,.4,z.manca)*maxf(0,sin(z.fase*TAU)*lado)*(1.0-joelho)
		var ferida := Gente.COXA_D if direito else Gente.COXA_E; var boa := Gente.COXA_E if direito else Gente.COXA_D
		g.alto-=.11*manco+.40*joelho
		g.soma(ferida,-27*manco); g.soma(ferida+1,42*manco)
		if joelho>.01:                                             # um joelho no chão, o outro pé plantado na frente
			var a := -1 if direito else 1
			g.raiz.y=g.alto; g.perna(a,Vector3(.10*a,.09,-.36),Vector3(0,-.4,1),Quaternion.from_euler(Vector3(1.0,0,0)),joelho)
			g.perna(-a,Vector3(-.12*a,.08,.26),Vector3(0,.3,1),Quaternion.IDENTITY,joelho)
		g.soma(Gente.BARRIGA,14*joelho); g.soma(Gente.PEITO,17*manco+12*joelho,0,10*lado*(manco+joelho))
	elif osso in [Gente.BRACO_D,Gente.BRACO_E,Gente.ANTE_D,Gente.ANTE_E]:
		var solto := smoothstep(0,.45,z.braco_ferido)
		g.soma(Gente.BRACO_D if direito else Gente.BRACO_E,38*solto+34*peso,0,16*lado*peso)
		g.soma(Gente.ANTE_D if direito else Gente.ANTE_E,-22*solto)
		g.soma(Gente.BARRIGA,-4*peso,12*lado*-1.0*peso); g.soma(Gente.PEITO,-8*peso,-26*lado*peso)
		g.soma(Gente.CABECA,6*peso,14*lado*peso)
	else:
		var l: float=z.get("lado_tiro",0.0)
		g.alto-=.03*peso
		g.soma(Gente.BARRIGA,-4*peso,-8*l*peso); g.soma(Gente.PEITO,-8*peso,-20*l*peso,5*l*peso)
		g.soma(Gente.CABECA,16*peso,10*l*peso)
		g.soma(Gente.BRACO_D,-6*peso,0,-10*peso); g.soma(Gente.BRACO_E,-6*peso,0,10*peso)      # os braços ficam para trás do tronco

func cai_livre(z: Dictionary, d: Vector3) -> Vector3:            # cai para onde a bala empurra; se ali tem parede, para o lado que tem espaço
	var b := Vector3(z.p.x, Casa.altura(z.p) + .5, z.p.y)
	for a: float in [0.0, .5, -.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3, PI]:
		var q := d.rotated(Vector3.UP, a); if livre(b, b + Vector3(q.x, 0, q.z).normalized() * 1.75): return q
	return d
func fere(z: Dictionary, quanto: float, onde: Vector3, forca: float, parte := Gente.PEITO) -> void:
	var d: Vector2 = (z.p - h.p).normalized(); var d3 := Vector3(d.x, .12, d.y); var testa := parte == Gente.CABECA; z.vida -= quanto; z.dor = maxf(z.dor, .55); z.bote = 0; z.empurra = d * minf(forca,6.8) * 1.7
	respinga(onde, 40 if testa else 24, d3 * 1.8 + Vector3(0, .5 if testa else .2, 0)); respinga(onde, 8, -d3 * .6); suja(Vector3(z.p.x + d.x * randf_range(.3, .9), 0, z.p.y + d.y * randf_range(.3, .9)), randf_range(.14, .28)); h.acertou = .14
	var ombro: int = parte; if parte == Gente.PEITO: var l: Vector3 = z.g.global_transform.affine_inverse() * onde; ombro = Gente.BRACO_D if l.x < -.05 else Gente.BRACO_E if l.x > .05 else Gente.PEITO
	z.g.tranco(Gente.PEITO, d3, 4.2 * forca); z.g.tranco(ombro if ombro < Gente.COXA_D else Gente.PELVE, d3, 4.5 * forca); z.g.tranco(Gente.CABECA, -d3 if parte != Gente.CABECA else d3, 5.0); z.g.torce((-1.0 if ombro == Gente.BRACO_D else 1.0 if ombro == Gente.BRACO_E else 0.0) * -9.0 * forca)
	if parte >= Gente.COXA_D: z.manca = maxf(z.manca,1.6); z.g.assenta(2.2)
	if z.vida <= 0: h.mortos += 1; z.cai = .001; z.g.morre(cai_livre(z, d3), 2.7 if testa else minf(3.4,1.5*forca), parte); impacto(.05, .3, 45)
	else:
		impacto(.025, .1, 20)
		if z.get("voz_ferido",0.0) <= 0.0:
			voz_zumbi(z,"ferido",-3); z.voz_ferido = 1.25; z.geme = randf_range(4.5,8.5)

func sacode(dt: float) -> void:                                   # tremor em pontos inteiros da tela: parado, a imagem fica limpa
	treme = maxf(0, treme - dt * 2.6); chute *= exp(-13 * dt); var f := treme * treme * 9; var s := Vector2(sin(Time.get_ticks_msec() * .071) + sin(Time.get_ticks_msec() * .113), sin(Time.get_ticks_msec() * .089) + sin(Time.get_ticks_msec() * .131)) * f * .5 + chute
	var u := 2 * tan(deg_to_rad(cam.fov) / 2) * cam.near / tela.y; cam.h_offset = roundf(s.x) * u * 40; cam.v_offset = roundf(s.y) * u * 40
func _physics_process(dt: float) -> void:
	if comecou: fresca = false
	if dentro.passo(dt): riscos(); return
	h.aviso_item=maxf(0,h.get("aviso_item",0.0)-dt)
	var dt_camera := dt
	sacode(dt); if congela > 0: congela -= dt; dt *= .04
	var luz := claro; claro = maxf(0, claro - dt * 14); if luz > 0: var b := homem.boca(); for m in lista: m.set_shader_parameter("clarao", Vector4(b.x, b.y, b.z, claro))
	tempo += dt; brilho -= dt; rastro -= dt; h.acertou = maxf(0, h.get("acertou", 0.0) - dt); var F := homem; h.espera -= dt; h.dor -= dt; h.coice = maxf(0, h.coice - dt / .15); h.mira = 1.0 if h.mirar else 0.0
	if h.morto > 0:
		if not F.morto: F.morre(Vector3(h.empurra.x, 0, h.empurra.y).normalized(), 1.6); impacto(.12, .5, 120)
		h.morto += dt; F.aplica(dt); if F.caiu and not h.get("tombou", false): h.tombou = true; toca("corpo", 2); toca("morte_heroi",-3); poeira(Vector3(h.p.x, Casa.altura(h.p), h.p.y), 10, 1.0); impacto(0, .25)
		if h.morto > 2.2 and h.morto - dt <= 2.2: morreu.emit(h.mortos)
	else:
		var dir := direcao.limit_length(1)
		var quer := quadro.movimento(dir,dt_camera)
		var corre: bool = correr and h.soco <= 0 and not h.mirar and dir.length() > .15
		h.v = h.v.move_toward(quer * (4.0 if corre else .95 if h.mira > 0 else 1.45) * (.2 if h.soco > 0 else 1.0), dt * (13.0 if corre or h.v.length() > 1.9 else 9.0)); F.folego = move_toward(F.folego, 1.0 if h.corre else 0.0, dt * (.22 if h.corre else .10)); h.empurra *= exp(-9 * dt); var antes: Vector2 = h.p; h.p = anda_corpo(h.p, (h.v + h.empurra) * dt, RAIO_HOMEM)
		var fez: float = (h.p - antes - h.empurra * dt).length()
		# a parede tira a velocidade: contra ela o corpo para de verdade; de lado, escorrega. Nada de correr no lugar
		if dt > .004 and fez < h.v.length() * dt * .97:
			h.v = ((h.p - antes) / dt - h.empurra).limit_length(h.v.length())
			var topo: float = 4.0 if corre else .95 if h.mira > 0 else 1.45      # empurrando quase de frente a parede segura: não fica se arrastando
			if h.v.length() < topo * .32 and h.v.normalized().dot(quer.normalized()) < .33 and h.empurra.length() < .05: h.v = Vector2.ZERO; h.p = antes; fez = 0.0
		var real: float = fez / maxf(dt, .0001); h.ritmo = lerpf(h.get("ritmo", 0.0), real, 1 - exp(-14 * dt))
		h.andando = h.ritmo > (.10 if h.get("andando", false) else .22); var andando: bool = h.andando
		h.corre = andando and h.mira <= 0 and h.ritmo > (1.3 if h.corre else 1.9)
		mirado(); var para: Vector2 = Vector2(h.alvo3.x, h.alvo3.z) - h.p
		if h.mira > 0 and h.soco <= 0: h.giro = rotate_toward(h.giro, quadro.azimute, 19.0 * dt)
		elif andando and h.soco <= 0: h.giro = lerp_angle(h.giro, atan2(quer.x, quer.y) if quer.length() > .1 else atan2(h.v.x, h.v.y) if h.v.length() > .3 else h.giro, 1 - exp(-(9.0 if h.corre else 11.0) * dt))
		h.gira = lerpf(h.get("gira", 0.0), absf(angle_difference(h.get("giro0", h.giro), h.giro)) / maxf(dt, .001), 1 - exp(-12 * dt)); h.giro0 = h.giro; var olha := Vector2(sin(h.giro), cos(h.giro)); var pisou := floori(h.fase * 2)
		if andando: h.fase += fez / F.passada("corre" if h.corre else "devagar" if h.mira > 0 else "anda") * (-1.0 if h.v.dot(olha) < -.2 and h.mira > 0 else 1.0)
		if andando and floori(h.fase * 2) != pisou:
			toca("passo%d" % (randi() % 3), -2 if h.corre else -9); F.assenta(.42 if h.corre else .14)
			if h.corre: poeira(Vector3(h.p.x, Casa.altura(h.p), h.p.y) - Vector3(olha.x, 0, olha.y) * .25, 4, .55); treme = maxf(treme, .16)
		if h.corre: F.corre(h.fase)
		elif andando and h.mira > 0: var l: Vector2 = h.v if h.v.dot(olha) >= -.2 else -h.v; F.ronda(h.fase, clampf(angle_difference(h.giro, atan2(l.x, l.y)), -1.2, 1.2))
		elif andando: F.anda(h.fase)
		elif h.mira > 0 and h.soco <= 0 and h.gira > .9: h.fase += h.gira * dt * .22; F.ronda(h.fase, 0)      # girou no lugar: os pés acompanham
		elif h.mira > 0 and h.soco <= 0: F.firma(tempo); h.fase = .25
		else: F.parado(tempo); h.fase = .25
		h.sobe = clampf(h.sobe + (dt / .24 if (h.mira > 0 or h.rec > 0) and h.soco <= 0 else -dt / .30), 0, 1); if h.get("pede", false) and h.sobe >= .85 and h.espera <= 0: atira()
		if h.sobe > .01 and h.soco <= 0:
			var p := Vector3(h.p.x, Casa.altura(h.p), h.p.y); var baixo := p + Vector3(olha.x * .5, .1, olha.y * .5); var a: Vector3 = h.alvo3 if para.length() > .5 else p + Vector3(olha.x * 2, 1.2, olha.y * 2); if h.mira <= 0: a = p + Vector3(olha.x * 2, 1.0, olha.y * 2)
			h.a = a if h.sobe < .1 or (h.a as Vector3).distance_to(a) > 9 else (h.a as Vector3).lerp(a, 1 - exp(-24 * dt)); F.aponta(baixo.lerp(h.a, smoothstep(0, 1, h.sobe)), 1 - h.rec / demora() if h.rec > 0 else 0.0, h.sobe)      # a mão persegue a mira, não gruda nela
		if h.soco > 0:
			var chute_frontal: bool=h.chutando
			var duracao := CHUTE if chute_frontal else SOCO
			h.soco=maxf(0,h.soco-dt); var u: float=1-h.soco/duracao
			if chute_frontal:
				var r := F.chuta(u)
				var dr: Vector2 = r-h.get("chute_raiz",Vector2.ZERO)
				h.chute_raiz=r
				h.p = anda_corpo(h.p,Vector2(olha.y*dr.x+olha.x*dr.y,-olha.x*dr.x+olha.y*dr.y),RAIO_HOMEM)
			else: F.soco(u,h.golpe)
			if not chute_frontal and u>.15 and u<.43: h.p=anda_corpo(h.p,olha*2.55*dt,RAIO_HOMEM)
			var atingido := alvo_soco(olha,1.26 if chute_frontal else 1.13)
			if not atingido.is_empty():
				var centro: Vector2=atingido.p
				if not chute_frontal: F.contato_soco=Vector3(centro.x,1.32,centro.y)
			var contato_real := false
			if chute_frontal and not atingido.is_empty() and u>.34 and u<.57:
				var pe := F.ponta_chute()
				var alvo_local: Vector2 = atingido.p-h.p
				var lado := Vector2(olha.y,-olha.x)
				contato_real = pe.y>.25 and alvo_local.dot(olha)<=pe.z+.34 and absf(alvo_local.dot(lado)-pe.x)<.42
			if (contato_real if chute_frontal else u>.42) and not h.bateu:
				h.bateu=true
				if not atingido.is_empty():
					var e: Vector2=atingido.p-h.p
					var ponto: Vector2=atingido.p-e.normalized()*.29
					if chute_frontal:
						fere(atingido,.65,Vector3(ponto.x,.98,ponto.y),1.0,Gente.PELVE)
						var alcance_pe := F.ponta_chute().z+.34
						var separa := maxf(0.0,alcance_pe-e.length())
						atingido.p=anda_corpo(atingido.p,e.normalized()*separa,RAIO_ZUMBI,atingido)
						atingido.empurra=e.normalized()*10.5; atingido.dor=1.05; atingido.bote=0.0
						atingido.v=Vector2.ZERO; atingido.g.tranco(Gente.PEITO,Vector3(e.x,.04,e.y),5.0)
						atingido.g.assenta(.65); toca("soco",4,Vector3(ponto.x,.98,ponto.y)); impacto(.095,.35,55); F.assenta(.35)
					else:
						fere(atingido,1.0+.8*h.golpe,Vector3(ponto.x,1.40,ponto.y),2.15+h.golpe*.45)
						toca("soco",3,Vector3(ponto.x,1.40,ponto.y)); impacto(.08,.30,42)
						F.tranco(Gente.PEITO,-Vector3(e.x,0,e.y).normalized(),2.4)
			if h.soco<=0: h.chutando=false
		if h.rec > 0: var r: float = h.rec; h.rec -= dt; if r > .45 and h.rec <= .45: toca("poe"); F.coice_v -= 9; F.vazia = false; F.ferrolho = 1.0
		if h.rec <= 0 and h.rec + dt > 0 and h.tiros < pente() and h.get("rr", false): var leva := mini(pente() - h.tiros, h.reserva); h.tiros += leva; h.reserva -= leva
		h.rr = h.rec > 0
		h.fuma = maxf(0, h.get("fuma", 0.0) - dt); if h.fuma > 0 and h.sobe > .5 and randf() < dt * 26: fagulha(F.boca(), Vector3(randf_range(-.06, .06), randf_range(.25, .4), 0), randf_range(.4, .7), (.008 + .007 * h.fuma), Color("b9beb4"))      # o cano fica soltando fumaça
		F.position = Vector3(h.p.x, Casa.altura(h.p), h.p.y); F.rotation.y = h.giro
		h.reacao=maxf(0,h.get("reacao",0.0)-dt)
		if h.reacao>0 and h.soco<=0:
			var peso := sin(h.reacao/.28*PI)
			F.soma(Gente.BARRIGA,10*peso,0,-9*h.lado_dor*peso)
			F.soma(Gente.PEITO,6*peso,12*h.lado_dor*peso)
			F.soma(Gente.CABECA,-9*peso)
		F.aplica(dt); camera(dt_camera)
	F.position = Vector3(h.p.x, Casa.altura(h.p), h.p.y); F.rotation.y = h.giro; h.sombra.position = Vector3(h.p.x, Casa.altura(h.p) + .014, h.p.y); F.mat.set_shader_parameter("apaga", .25 if h.dor > .75 else 0.0)
	if dentro.ativo(): dentro.luz_na_gente()
	else: fazenda_vive(dt)
	brilha_itens(dt)
	for z in zumbis.duplicate(): zumbi(z, dt)
	for k in range(gotas.size() - 1, -1, -1): var g: Array = gotas[k]; g[1].y -= 9.8 * dt; g[0] += g[1] * dt; g[2] -= dt; var piso := Casa.altura(Vector2(g[0].x, g[0].z)) + .02; if g[0].y < piso: g[0].y = piso; g[1] = Vector3.ZERO
	gotas = gotas.filter(func(g): return g[2] > 0)
	for g in fagulhas:
		g[2] -= dt; g[0] += g[1] * dt
		if g[5] == 1:                                              # cápsula quica e tilinta
			var piso := Casa.altura(Vector2(g[0].x, g[0].z)) + .02; g[1].y -= 9.8 * dt; if g[0].y < piso and g[1].y < -.4: g[1] = Vector3(g[1].x * .5, -g[1].y * .35, g[1].z * .5); toca("capsula", -8)
			g[0].y = maxf(g[0].y, piso)
		else: g[1] *= exp(-3.5 * dt)
	fagulhas = fagulhas.filter(func(g): return g[2] > 0); audio_atualiza(); riscos()
func zumbi(z: Dictionary, dt: float) -> void:
	var g: Gente = z.g; g.position = Vector3(z.p.x, Casa.altura(z.p), z.p.y); g.rotation.y = z.giro; z.sombra.position = Vector3(z.p.x, Casa.altura(z.p) + .013, z.p.y)
	if z.cai > 0:
		var antes: float = z.cai; z.cai += dt; g.aplica(dt); var pe: Vector3 = g.global_transform * g.raiz; z.sombra.position = Vector3(pe.x, Casa.altura(Vector2(pe.x, pe.z)) + .013, pe.z)
		if g.caiu and not z.get("tombou", false): z.tombou = true; toca("corpo", 0,pe); poeira(Vector3(pe.x, 0, pe.z), 9, .9); treme = maxf(treme, .22)
		if antes < 1.4 and z.cai >= 1.4: var c: Vector3 = g.global_transform * g.gpos[Gente.PEITO]; suja(c, .42)
		if z.cai > 14: g.queue_free(); z.sombra.queue_free(); for k in zumbis.size(): if is_same(zumbis[k], z): zumbis.remove_at(k); break
		return
	var e: Vector2 = h.p - z.p
	z.voz_ferido = maxf(0.0,z.get("voz_ferido",0.0)-dt)
	z.geme -= dt
	if z.geme < 0:
		z.geme = randf_range(7.0,13.0)
		if comecou and h.morto <= 0 and z.bote <= 0 and z.dor <= 0 and e.length() < 11.0: voz_zumbi(z,"geme")
	z.empurra *= exp(-(5.0 if z.dor>.6 else 7.0) * dt)
	if z.empurra.length_squared() > .000001 or z.v.length() < .05: z.p = anda_corpo(z.p, z.empurra * dt, RAIO_ZUMBI, z)      # andando, o passo lá embaixo já separa os corpos
	z.manca = maxf(0, z.manca - dt); var quer := Vector2.ZERO
	z.quieto = z.get("quieto", 1.0) + dt if z.v.length() < .06 and z.dor <= 0 and z.bote <= 0 else 0.0      # só vira parado depois de parar de verdade: não fica trocando de pose
	var visto := no_quadro(z.p)
	# De perto, ferido ou mordendo, o corpo é refeito em todo passo. De longe basta o ritmo da gravação (30 por segundo), menos na hora de mirar; fora da tela, 10.
	z.espera = z.get("espera", 0.0) + dt; z.turno = z.get("turno", zumbis.size()) + 1
	var calmo: bool = z.dor <= 0 and z.bote <= 0 and z.get("reacao", 0.0) <= 0 and z.empurra.length_squared() < .0025
	var posa: bool = not calmo or z.turno % (6 if not visto else 2 if fraco or (e.length() > 4.0 and not h.mirar) else 1) == 0
	if posa:
		g.arrasta(z.fase, tempo + z.vel * 40, 0.0, smoothstep(3.4, 1.3, e.length()) if comecou and h.morto <= 0 else 0.0, z.quieto > .3)
		pose_ferido(z,g,z.espera)
	# fora do quadro ele geme antes e só morde depois: o jogador tem como saber
	if visto: z.oculto = 0.0
	elif e.length() < 3.0:
		if z.get("oculto", 0.0) <= 0.0 and comecou and h.morto <= 0: voz_zumbi(z, "geme"); z.geme = randf_range(7.0, 13.0)
		z.oculto = z.get("oculto", 0.0) + dt
	var avisou: bool = z.get("oculto", 0.0) <= 0.0 or z.oculto > 1.8
	z.pausa=maxf(0,z.get("pausa",0.0)-dt)
	if z.dor > 0: z.dor -= dt; z.fase -= z.empurra.length() * dt / g.passada("zumbi%d" % g.jeito)
	elif z.bote > 0:
		var antes: float=z.bote; z.bote=maxf(0,z.bote-dt)
		var u: float=1-z.bote/MORDIDA
		# Separação maior para a inclinação do tronco, sem atravessar jogador.
		if u>.20 and u<.47 and e.length()>.001:
			var avanço := clampf(e.length()-DIST_MORDIDA,-.10,.12)
			z.p=anda_corpo(z.p,e.normalized()*avanço*minf(1,dt*13),DIST_MORDIDA-RAIO_HOMEM,z)
		e=h.p-z.p
		var dist := e.length()
		var dir := e.normalized()
		var giro_alvo := atan2(dir.x,dir.y)
		if u<.29: z.giro=rotate_toward(z.giro,giro_alvo,dt*5.0)
		if z.bote<=0: z.pausa=.38
		g.rotation.y=z.giro; g.position=Vector3(z.p.x,Casa.altura(z.p),z.p.y)
		g.morde(u,tempo,Vector3(h.p.x,1.43+Casa.altura(h.p),h.p.y))
		# O dano acontece uma única vez, no contato da mordida.
		if antes>MORDIDA*.51 and z.bote<=MORDIDA*.51 and dist<=.96 and absf(angle_difference(z.giro,giro_alvo))<.45 and h.morto<=0 and h.dor<=0:
			h.vida-=1; h.dor=1.05; h.empurra=dir*2.35
			h.v*=.25
			h.pede=false
			h.reacao=.28
			h.lado_dor=dir.dot(Vector2(cos(h.giro),-sin(h.giro)))
			toca("dor"); toca("mordida",-2,Vector3(h.p.x,1.43+Casa.altura(h.p),h.p.y)); impacto(.065,.21,35)
			homem.tranco(Gente.PEITO,Vector3(dir.x,0,dir.y),3.5)
			homem.tranco(Gente.CABECA,Vector3(dir.x,0,dir.y),2.8)
			respinga(Vector3(h.p.x-dir.x*.18,1.48+Casa.altura(h.p),h.p.y-dir.y*.18),5,Vector3(dir.x,.2,dir.y))
			if h.vida<=0: h.morto=.001
	elif not comecou or h.morto>0 or e.length()>18.0: pass
	elif e.length()<.98 and avisou and quadro.restante<=0 and z.pausa<=0 and h.dor<=0 and absf(angle_difference(z.giro,atan2(e.x,e.y)))<.5 and (z.braco_ferido<=0 or e.length()<.82):
		z.bote=MORDIDA; z.v=Vector2.ZERO
		voz_zumbi(z,"ataca"); z.geme=randf_range(5.0,9.0)
	elif e.length()<.84: quer=Vector2.ZERO
	else:
		var d := e.normalized(); for o in zumbis: if not is_same(o, z) and o.vida > 0 and o.p.distance_to(z.p) < 1.1: d += (z.p - o.p).normalized() * (1.1 - o.p.distance_to(z.p)) * 3.5
		var cadencia := 1.0 + .13 * sin(z.fase * TAU + g.lado_manca * 1.2) + .05 * cos(z.fase * TAU * 2.0)
		d = rumo(z.p, d)
		var pressa: float = z.vel * g.ritmo() * cadencia * (.80 if g.variante_zumbi==4 else 1.0) * (.45 if z.manca > 0 else 1.0); quer = d.normalized() * pressa
	z.v = z.v.lerp(quer, 1 - exp(-(4.0 if quer != Vector2.ZERO else 7.0) * dt)) if z.dor <= 0 and z.bote <= 0 else z.v * exp(-8 * dt)      # pega e perde embalo como corpo pesado
	if quer != Vector2.ZERO or z.v.length() > .02:
		var novo := anda_corpo(z.p, z.v * dt, RAIO_ZUMBI, z); if novo.distance_to(z.p) < z.v.length() * dt * .4: novo = anda_corpo(z.p, Vector2(-z.v.y, z.v.x) * dt * (1.0 if z.vel > 1 else -1.0), RAIO_ZUMBI, z)
		var passo_anterior := floori(z.fase*2.0)
		z.fase += novo.distance_to(z.p) / g.passada("zumbi%d" % g.jeito); z.p = novo
		if floori(z.fase*2.0) != passo_anterior and e.length() < 10.0:
			toca("passo%d" % (randi()%3),-14,Vector3(z.p.x,.07,z.p.y))
	if e.length() > .1 and z.bote<=0: z.giro = lerp_angle(z.giro, atan2(e.x, e.y), 1 - exp(-3.5 * dt))
	g.position = Vector3(z.p.x, Casa.altura(z.p), z.p.y); g.rotation.y = z.giro; z.sombra.position = Vector3(z.p.x, Casa.altura(z.p) + .013, z.p.y)
	if posa: g.aplica(z.espera); z.espera = 0.0
func riscos() -> void:                                           # laser, clarão e sangue
	risco.clear_surfaces(); var arma: bool = h.mirar and h.sobe >= .85 and h.rec <= 0 and h.morto <= 0 and h.soco <= 0 and comecou
	if arma:
		var b := homem.boca(); var ate: Vector3 = ponto_laser
		# laser com a mesma grossura na tela, de perto ou de longe
		var ponto := 2 * tan(deg_to_rad(cam.fov) / 2) / tela.y * .75; var c := cam.global_position; var n := (ate - b).cross(c - b).normalized() * ponto * c.distance_to(b); var m2 := (ate - b).cross(c - ate).normalized() * ponto * c.distance_to(ate)
		risco.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for v in [b - n, b + n, ate + m2, b - n, ate + m2, ate - m2]: risco.surface_set_color(Color("ff2020")); risco.surface_add_vertex(v)
		risco.surface_end()
	if rastro > 0: risco.surface_begin(Mesh.PRIMITIVE_LINES); for v in [homem.boca(), fim_tiro]: risco.surface_set_color(Color("fff3d0")); risco.surface_add_vertex(v)
	if rastro > 0: risco.surface_end()
	marcas.nuvens(fagulhas)
	if gotas.is_empty() and brilho <= 0 and not fagulhas.any(func(g): return g[5] == 1): return
	risco.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var x := cam.global_transform.basis.x; var y := cam.global_transform.basis.y; var L := []
	for g in gotas:                                              # gota no ar é um risco fino no rumo em que voa; no chão, um pingo
		var eu: Vector3 = (cam.global_position - (g[0] as Vector3)).normalized(); var r: Vector3 = (g[1] as Vector3) * .016; var w: Vector3 = r.cross(eu).normalized() * g[4]
		if r.length() < g[4]: L.append([g[0], g[4], g[3]]); continue
		for q in [-r - w, r - w * .5, r + w * .5, -r - w, r + w * .5, -r + w]: risco.surface_set_color(g[3]); risco.surface_add_vertex(g[0] + q)
	for g in fagulhas: if g[5] == 1: L.append([g[0], g[3], g[4]])
	if brilho > 0:                                               # clarão em ponta de estrela, um jeito a cada tiro
		var b := homem.boca() + homem.para_onde() * .01; var d := homem.para_onde()
		var u := Vector3.UP.cross(d).normalized(); var w := d.cross(u); var eu := (cam.global_position - b).normalized(); var l := d.cross(eu).normalized()
		for c in [[1.0, Color("d98f45")], [.62, Color("f6dfa6")]]:      # língua de fogo para a frente e duas curtas de lado, como sai de uma pistola
			for t in [[d, .17, .030], [(d + l * .9).normalized(), .085, .020], [(d - l * .9).normalized(), .075, .020], [(d * .5 + w * cos(giro_fogo) + u * sin(giro_fogo)).normalized(), .07, .018]]:
				var n: Vector3 = (t[0] as Vector3).cross(eu).normalized() * t[2] * c[0]; for q in [b - n, b + n, b + t[0] * t[1] * c[0]]: risco.surface_set_color(c[1]); risco.surface_add_vertex(q)
	for g in L:
		for q in [-x - y, x - y, x + y, -x - y, x + y, -x + y]: risco.surface_set_color(g[2]); risco.surface_add_vertex(g[0] + q * g[1])
	risco.surface_end()

# ---------- preparo atrás do menu
## A placa de vídeo só monta uma tinta na primeira vez que ela aparece, e isso trava o jogo: o primeiro tiro, o primeiro sangue, a primeira porta.
## Aqui cada tinta aparece uma vez, menor que um ponto, enquanto o menu está na tela; depois as salas da casa são lidas uma a uma. Apertou Jogar, para.
func aquece() -> void:
	for k in 3: await get_tree().process_frame
	var q := QuadMesh.new(); q.size = Vector2.ONE * .0004; var L := [laser.material_override, tinta_sangue]
	for n in ["dentro", "dentro_alfa", "dentro_soma", "gente_dentro", "zumbi_dentro"]: var mt := ShaderMaterial.new(); mt.shader = load("res://codigo/%s.gdshader" % n); mt.set_shader_parameter("tex", tinta_sangue.get_shader_parameter("tex")); L.append(mt)
	marcas.mm.set_instance_transform(0, Transform3D(Basis().scaled(Vector3.ONE * .0004), cam.global_transform * Vector3(0, 0, -.5))); marcas.mm.visible_instance_count = 1
	for mt: Material in L:
		var o := MeshInstance3D.new(); o.mesh = q; o.material_override = mt; o.position = Vector3(0, 0, -.5); cam.add_child(o)
		await get_tree().process_frame; await get_tree().process_frame; o.queue_free()
	if marcas.total == 0: marcas.mm.visible_instance_count = 0
	for i in Dentro.SALAS.size():
		for k in 3: await get_tree().process_frame
		if comecou: return
		if not dentro.nos.has(i): dentro.carrega(i); dentro.nos[i].pai.visible = false
