extends SceneTree
# Bala deixa marca no que é duro, e milho, folha e luz não seguram marca. O teto não estoura.
var falhas := 0
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS ", nome)
	else: falhas += 1; push_error(nome)
func _initialize() -> void: ex()
func ex() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); P.teste = true; await process_frame
	var m: Mundo = P.mundo; m.mudo = true; P.inicio(true); m.toque = true; P.tamanho(); m.laco.acordados = false; var M := m.marcas
	for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
	m.zumbis = []
	var rumos := func(b: Vector3) -> Dictionary:
		var vi := {}; var pior := 0; var soma := 0; var n := 0
		for i in 60:
			for a in [-.35, -.1, .12]:
				var t0 := Time.get_ticks_usec(); var r := M.acha(b, Vector3(cos(i * TAU / 60), a, sin(i * TAU / 60)).normalized()); var t := Time.get_ticks_usec() - t0; pior = maxi(pior, t); soma += t; n += 1
				if r: vi[r.nome] = r.tipo
		vi["_us"] = [soma / n, pior]; return vi
	var t0 := Time.get_ticks_msec(); M.malhas.clear(); M.prepara(); print("leitura da fazenda ", Time.get_ticks_msec() - t0, " ms")
	var v: Dictionary = rumos.call(Vector3(199.6, 1.3, -14.0)); print("fazenda ", v); verifica(v.has("tabua") and v.has("campo"), "fazenda: tábua e chão seguram marca")
	verifica(not v.keys().any(func(k): return k in Marcas.PASSA), "milho e capim não seguram marca")
	# tiros de verdade, contra o que estiver na frente
	m.h.p = Vector2(200, -16); m.atual = -1; m.troca_mira(); for k in 40: await physics_frame
	var antes := M.total; for a in [Vector2(.3, .4), Vector2(.5, .45), Vector2(.7, .5)]:
		m.poe_cruz(m.tela * a); for k in 40: await physics_frame
		m.h.tiros = 5; m.h.espera = 0.0; m.atira()
	verifica(M.total > antes, "tiro na fazenda deixa marca (%d)" % (M.total - antes)); m.troca_mira()
	m.dentro.viaja(0, Dentro.SALAS[0].anda.get_center(), PI); for k in 50: await physics_frame
	for i in Dentro.SALAS.size():
		m.dentro.muda(i, Dentro.SALAS[i].anda.get_center()); for k in 3: await physics_frame
		for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
		m.zumbis = []; t0 = Time.get_ticks_msec(); v = rumos.call(Vector3(m.h.p.x, 1.3, m.h.p.y)); print(Dentro.SALAS[i].n, " ", v)
		var a0 := M.total; var esperado := 0; m.h.mirar = false; m.troca_mira(); for k in 40: await physics_frame
		for q in 3:
			m.poe_cruz(m.tela * Vector2(.25 + .25 * q, .45)); for k in 40: await physics_frame
			m.mirado(); esperado += int(not m.marcas.acha(m.cam.project_ray_origin(m.alvo), m.cam.project_ray_normal(m.alvo), 60.0, true).is_empty())      # vão de porta não tem onde marcar
			m.h.tiros = 5; m.h.espera = 0.0; m.atira()
		verifica(esperado >= 2 and M.total - a0 >= esperado, "%s: cada tiro em coisa dura deixa marca (%d de %d)" % [Dentro.SALAS[i].n, M.total - a0, esperado])
	for k in 200: M.poe({p = Vector3.ZERO, n = Vector3.UP, tipo = 0, luz = Color.WHITE, visivel = true}, .1)
	verifica(M.mm.visible_instance_count == Marcas.TETO and M.mm.instance_count == Marcas.TETO, "o teto de marcas segura")
	m.nova(); verifica(M.mm.visible_instance_count == 0, "jogo novo começa limpo")
	print("falhas ", falhas); quit(1 if falhas else 0)
