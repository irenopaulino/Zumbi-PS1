class_name Laco extends Node3D
# O laço de jogo na fazenda: portão com chave, cadeado de três rodas no celeiro, facão, mato e descanso.
const PORTA := Vector2(33.3, -10.2)                     # porta da casa: descansar e salvar
const SENHA := [3, 2, 4]                                # vermelho, branco, amarelo
const CORES := [Color("c4564a"), Color("e4e0d0"), Color("e0b64a")]
const PISTAS := [Vector3(30.5, 1.15, -2.18), Vector3(37.8, 1.55, -10.42), Vector3(38.8, 1.45, -19.72)]     # trator, casa, árvore
const RODAS := [Vector2(43.4, -19.7), Vector2(44.5, -19.7), Vector2(45.6, -19.7)]
const CAIXA := Vector2(47.2, -19.65)
const MATO := Rect2(35.8, -21.8, 9.4, .6)
const PONTOS := [Vector2(43.5, -8.0), Vector2(46.0, -11.0), Vector2(49.0, -7.0), Vector2(30.0, -7.5),     # os que já estavam
	Vector2(36.0, 1.0), Vector2(48.5, -13.0), Vector2(29.0, 4.0)]                                          # os que o barulho chama
var m: Mundo
var rodas := [1, 1, 1]; var aberta := false; var facao := false; var cortado := false; var acordados := false; var caidos := {}
var salvo := {}; var fila := []
var faces: Array = []; var tampa: Node3D; var lamina: Node3D; var mato: MeshInstance3D; var hastes: Array = []

func peca(tam: Vector3, onde: Vector3, tex: String, pai: Node3D = null) -> MeshInstance3D:
	var o := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = tam; o.mesh = b
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mt.albedo_texture = load("res://arte/fazenda/%s.png" % tex); mt.uv1_scale = Vector3(3, 2, 1); mt.albedo_color = Color(.8, .8, .8); o.material_override = mt
	(pai if pai else self).add_child(o); o.position = onde; return o
func numero(n: int, onde: Vector3, cor: Color, lado: float) -> MeshInstance3D:
	var o := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(lado, lado); o.mesh = q
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mt.albedo_texture = load("res://arte/fazenda/n%d.png" % n); mt.albedo_color = cor; o.material_override = mt; add_child(o); o.position = onde; return o
func _ready() -> void:
	for i in 3:
		numero(SENHA[i], PISTAS[i], CORES[i], .62)
		peca(Vector3(.09, .95, .09), Vector3(RODAS[i].x, .47, RODAS[i].y - .12), "ferro")
		faces.append(numero(rodas[i], Vector3(RODAS[i].x, 1.15, RODAS[i].y - .05), CORES[i], .5))
	peca(Vector3(.9, .5, .55), Vector3(CAIXA.x, .25, CAIXA.y - .2), "municao")
	tampa = Node3D.new(); add_child(tampa); tampa.position = Vector3(CAIXA.x, .52, CAIXA.y - .48)
	peca(Vector3(.96, .09, .6), Vector3(0, 0, .29), "ferrugem", tampa)
	lamina = Node3D.new(); add_child(lamina); lamina.position = Vector3(CAIXA.x, .66, CAIXA.y - .12)
	peca(Vector3(.62, .11, .03), Vector3(.1, 0, 0), "curativo", lamina).material_override.albedo_texture = null; peca(Vector3(.24, .08, .05), Vector3(-.32, 0, 0), "casca", lamina)
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var R := RandomNumberGenerator.new(); R.seed = 31
	for i in 150:
		var c := Vector3(R.randf_range(MATO.position.x, MATO.end.x), R.randf_range(.35, 1.45), R.randf_range(MATO.position.y, MATO.end.y))
		var a := R.randf() * PI; var d := Vector3(cos(a), 0, sin(a) * .4) * R.randf_range(.45, .8); var h := Vector3.UP * d.length()
		var P := [c - d + h, c + d + h, c + d - h, c - d - h]; var U := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
		for k in [0, 1, 2, 0, 2, 3]:
			s.set_color(Color(1.05, 1.0, .85)); s.set_normal(Vector3(0, .6, .8)); s.set_uv(U[k]); s.add_vertex(P[k])
	for i in 26:
		var x := MATO.position.x + i * MATO.size.x / 25.0
		var g := peca(Vector3(.07, R.randf_range(1.2, 2.0), .07), Vector3(x, .7, R.randf_range(MATO.position.y, MATO.end.y)), "casca"); g.rotation.z = R.randf_range(-.6, .6); hastes.append(g)
	mato = MeshInstance3D.new(); mato.mesh = s.commit(); mato.material_override = Mundo.material(load("res://arte/fazenda/folhagem.png")); mato.material_override.set_shader_parameter("alcance", Fazenda.NEVOA); add_child(mato)

func avisa(t: String) -> void: m.h.aviso_texto = t; m.h.aviso_item = 2.2
func nasce(i: int) -> void:
	if caidos.has(i): return
	m.nasce(PONTOS[i]); m.zumbis.back().id = i
func vive() -> void:
	for z in m.zumbis:
		if z.has("id") and z.vida <= 0: caidos[z.id] = true
	if not acordados and m.h.p.x > 9.0 and m.h.p.x < 80.0:        # ainda na cabana: quando a câmera virar para a fazenda, já estão lá
		acordados = true; fila.append_array([0, 1, 2, 3])
	for i in fila.duplicate():                                    # ninguém aparece do nada: só nasce fora do quadro e longe dele
		if not m.no_quadro(PONTOS[i]) and m.h.p.distance_to(PONTOS[i]) > 6.0: fila.erase(i); nasce(i)

# o que há para fazer onde ele está: [tipo, índice] ou vazio
func perto() -> Array:
	var p: Vector2 = m.h.p
	for i in 3:
		if not aberta and p.distance_to(RODAS[i]) <= .55: return ["roda", i]
	if aberta and not facao and p.distance_to(CAIXA) <= .95: return ["facao", 0]
	if not cortado and MATO.grow(.75).has_point(p): return ["mato", 0]
	if p.distance_to(PORTA) <= .9: return ["porta", 0]
	return []
func usa() -> bool:
	var q := perto()
	if q.is_empty(): return false
	match q[0]:
		"roda":
			var i: int = q[1]; rodas[i] = rodas[i] % 4 + 1; mostra(); m.toca("poe")
			if rodas == SENHA:
				aberta = true; mostra(); m.toca("tira", 3); avisa("O cadeado abriu... e algo ouviu")
				fila.append_array([4, 5, 6])
		"facao":
			facao = true; mostra(); m.toca("tira"); avisa("Facão")
		"mato":
			if facao:
				cortado = true; mostra(); m.toca("soco", 3); avisa("Caminho aberto")
			else: avisa("Mato fechado. Falta algo para cortar")
		"porta":
			if not m.zumbis.any(func(z): return z.vida > 0 and z.p.distance_to(m.h.p) < 10.0): m.h.vida = 4; salva(); avisa("Descansou. Progresso salvo")
			m.dentro.viaja(Dentro.SALA, Vector2(1.55, 4.9), PI)
	return true
func mostra() -> void:
	for i in 3:
		(faces[i] as MeshInstance3D).material_override.albedo_texture = load("res://arte/fazenda/n%d.png" % rodas[i])
	tampa.rotation.x = -1.9 if aberta else 0.0
	lamina.visible = aberta and not facao
	mato.visible = not cortado
	for g in hastes: g.visible = not cortado
	if cortado: m.barreira.erase(MATO)
	elif not m.barreira.has(MATO): m.barreira.append(MATO)

func salva() -> void:
	salvo = {tiros = m.h.tiros, reserva = m.h.reserva, chave = m.h.get("chave", false), rodas = rodas.duplicate(), aberta = aberta, facao = facao, cortado = cortado,
		caidos = caidos.duplicate(), itens = m.itens.map(func(o): return o.visible), chave_no_chao = m.chave.visible}
# chamada no começo e depois da morte: volta ao último descanso, se houve um
func nova() -> void:
	acordados = false; fila = []
	if salvo.is_empty():
		rodas = [1, 1, 1]; aberta = false; facao = false; cortado = false; caidos = {}; mostra(); return
	rodas = salvo.rodas.duplicate(); aberta = salvo.aberta; facao = salvo.facao; cortado = salvo.cortado; caidos = salvo.caidos.duplicate(); mostra()
	m.h.p = PORTA + Vector2(0, .3); m.h.tiros = salvo.tiros; m.h.reserva = maxi(salvo.reserva, Mundo.PENTE); m.h.chave = salvo.chave
	m.chave.visible = salvo.chave_no_chao
	for i in m.itens.size(): m.itens[i].visible = salvo.itens[i]
	m.atual = -1; m.camera(0.0)

func objetivo() -> String:
	var p: Vector2 = m.h.p
	if m.dentro.ativo(): return m.dentro.objetivo()
	if m.no_pronto: return "Abra a porta" if m.porta_da_fazenda() or m.porta_dos_fundos() else "" if m.dentro.tem("corrente") else "Entre na casa pela varanda"
	if p.x > 80.0 or (p.x >= 18.0 and p.y < -23.0): return ""
	if not m.h.get("chave", false): return "Ache a chave do portão na cabana"
	if p.x < 18.0: return "Vá até a fazenda"
	if not aberta: return "Abra o cadeado do celeiro"
	if not facao: return "Pegue o facão"
	if not cortado: return "Corte o mato atrás do celeiro"
	return "Siga para o morro"
