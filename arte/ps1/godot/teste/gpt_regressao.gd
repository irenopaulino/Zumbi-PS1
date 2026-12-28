extends SceneTree
# Regression checks run without graphics: godot --headless --path . --script teste/gpt_regressao.gd
var erros := 0
func verifica(ok: bool, descricao: String) -> void:
	if not ok:
		erros += 1
		push_error(descricao)
	else:
		print("PASS: ", descricao)

func _initialize() -> void:
	call_deferred("executa")

func executa() -> void:
	var cena = load("res://Principal.tscn").instantiate()
	root.add_child(cena)
	await process_frame
	var m: Mundo = cena.mundo
	m.set_physics_process(false)
	m.mudo = true
	m.barreira.clear(); m.redondos.clear()
	var h: Dictionary = m.h
	var z: Dictionary = m.zumbis[0]
	h.p = Vector2(0, 3)
	z.p = Vector2(0, 4)
	m.zumbis[1].p = Vector2(-5, 3)
	m.zumbis[2].p = Vector2(5, 3)
	var variantes := []
	for o in m.zumbis:
		var g: Gente = o.g
		variantes.append(g.variante_zumbi)
		verifica(g.corpo.mesh.get_surface_count() == 1 and g.mat.shader != null, "malha e material de variante %d" % g.variante_zumbi)
		for i in 120:
			g.arrasta(i / 75.0, i / 60.0, 0, .3)
			g.aplica(1.0 / 60.0)
		verifica(g.raiz.is_finite() and g.gpos[Gente.CABECA].is_finite(), "pose válida em dois ciclos")
	verifica(variantes == [0, 1, 2], "três perfis no primeiro grupo")
	var p := m.anda_corpo(h.p, Vector2(0, 2.0), Mundo.RAIO_HOMEM)
	verifica(p.distance_to(z.p) >= .647 and p.y < z.p.y, "avanço rápido sem atravessar zumbi")
	var q := m.anda_corpo(z.p, Vector2(0, -2.0), Mundo.RAIO_ZUMBI, z)
	verifica(q.distance_to(h.p) >= .647 and q.y > h.p.y, "avanço do zumbi sem atravessar jogador")
	var desliza := m.anda_corpo(Vector2(0, 3.35), Vector2(.5, .4), Mundo.RAIO_HOMEM)
	verifica(desliza.x > .2 and desliza.distance_to(z.p) >= .647, "deslizamento lateral no contato")
	var F: Gente = m.homem
	for i in 120:
		F.position = Vector3(sin(i * .12) * .7, 0, cos(i * .09) * .7)
		F.corre(i / 60.0)
		F.aplica(1.0 / 60.0)
	var max_ang := 0.0
	for t in F.pano:
		max_ang = maxf(max_ang, F.esq.get_bone_pose_rotation(t.o).get_angle())
	verifica(max_ang <= .25, "barra do casaco limitada a 14 graus")
	var ar := F.corpo.mesh.surface_get_arrays(0)
	var w: PackedFloat32Array = ar[Mesh.ARRAY_WEIGHTS]
	var normalizados := true
	for i in range(0, w.size(), 4):
		if absf(w[i]+w[i+1]+w[i+2]+w[i+3]-1.0) > .005: normalizados = false
	verifica(normalizados, "pesos de skin normalizados")
	for golpe in 2:
		h.p = Vector2(0, 3.15); h.giro = 0.0; h.soco = Mundo.SOCO; h.golpe = golpe; h.bateu = false
		h.v = Vector2.ZERO; h.empurra = Vector2.ZERO; m.congela = 0
		m.comecou = true; z.p = Vector2(0, 3.96); z.v = Vector2.ZERO; z.bote = 0.0; z.dor = 0.0; z.empurra = Vector2.ZERO; z.vida = 4.0
		var vida: float = z.vida
		var menor := 100.0
		for i in 70:
			m._physics_process(1.0 / 60.0)
			menor = minf(menor, h.p.distance_to(z.p))
		verifica(menor >= .644, "golpe %d e reação: corpos não se atravessam (mínimo %.3f m)" % [golpe, menor])
		verifica(z.vida < vida, "golpe %d ainda causa dano" % golpe)
	print("REGRESSÃO GPT: ", "OK" if erros == 0 else "%d ERROS" % erros)
	cena.queue_free()
	await process_frame
	quit(0 if erros == 0 else 1)
