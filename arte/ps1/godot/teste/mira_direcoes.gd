extends SceneTree
# A mira em todas as direções: a cruz em 16 rumos em volta do herói vira o corpo para lá e a arma fica reta. Depois, o dedo de verdade na tela.
var falhas := 0
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS ", nome)
	else: falhas += 1; push_error(nome)
func _initialize() -> void: executa()
func executa() -> void:
	RenderingServer.render_loop_enabled = false                   # precisa de --fixed-fps
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); P.teste = true; await process_frame
	var m: Mundo = P.mundo; m.mudo = true; P.inicio(true); m.toque = true; P.tamanho(); m.laco.acordados = false
	for i in range(-1, Dentro.SALAS.size()):
		var nome: String = "fazenda" if i < 0 else str(Dentro.SALAS[i].n); var c := Vector2(201, -12)
		if i == 0: m.dentro.viaja(0, Dentro.SALAS[0].anda.get_center(), PI)
		elif i > 0: m.dentro.muda(i, Dentro.SALAS[i].anda.get_center())
		for k in 50: await physics_frame
		if i >= 0: c = Dentro.origem(i) + Dentro.SALAS[i].anda.get_center()
		c = m.anda_para(c, Vector2.ZERO, .24); var pior := 0.0; var torta := 0.0; var fez := 0; var fora := 0.0
		for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
		m.zumbis = []; m.h.p = c; m.h.mirar = false; m.atual = -1; await physics_frame; m.troca_mira()
		for n in 16:
			var a := TAU * n / 16; m.h.p = c; var posta := false
			var parede := m.bate(Vector3(c.x, Casa.altura(c) + Mundo.ALTURA_ARMA, c.y), Vector3(sin(a), 0, cos(a)), 9.0) - .05
			for longe in [1.6, 1.2, .8, .6]: if longe < parede and m.cruz_em(Vector3(c.x + sin(a) * longe, Casa.altura(c) + Mundo.ALTURA_ARMA, c.y + cos(a) * longe)): posta = true; break
			if not posta: continue
			for k in 30: m.h.p = c; m.h.vida = 4; await physics_frame
			if not m.h.barrado and Vector2(m.ponto_mira.x, m.ponto_mira.z).distance_to(c) > .8 and not m.cam.is_position_behind(m.h.alvo3):      # o fio vermelho cruza o meio da cruz
				var u := m.cam.unproject_position(m.homem.boca()); var w := m.cam.unproject_position(m.h.alvo3); fora = maxf(fora, Geometry2D.get_closest_point_to_segment(m.alvo, u, w).distance_to(m.alvo) / m.tela.y * 100)
			fez += 1; pior = maxf(pior, absf(angle_difference(m.h.giro, a))); torta = maxf(torta, absf(m.h.alvo3.y - Casa.altura(c) - Mundo.ALTURA_ARMA) if m.h.alvo3.distance_to(m.homem.boca()) < 6 else 0.0)
		verifica(fez >= 14 and pior < .12 and torta < .5 and fora < 1.0, "%s: %d rumos, laser a %.2f%% da tela do meio da cruz, corpo no máximo %.1f graus fora, arma no máximo %.2f m fora da altura" % [nome, fez, fora, rad_to_deg(pior), torta])
		m.troca_mira()
	# dedo na tela: aperta mirar, solta, arrasta devagar e depois ligeiro
	m.troca_mira(); await physics_frame; var andou := []
	for passo in [1.0, 12.0]:
		m.poe_cruz(m.tela * .5)
		var e := InputEventScreenTouch.new(); e.index = 3; e.pressed = true; e.position = Vector2(root.size) * Vector2(.55, .4); P._input(e); var antes := m.cruz
		for k in 6: var d := InputEventScreenDrag.new(); d.index = 3; d.relative = Vector2(-passo, 0); d.position = e.position - Vector2(passo * k, 0); OS.delay_msec(16); P._input(d)
		andou.append((antes.x - m.cruz.x) * float(P.fator) / (6 * passo)); var f := InputEventScreenTouch.new(); f.index = 3; f.position = e.position; P._input(f); await physics_frame
	verifica(andou[0] > .6 and andou[0] < 1.0 and andou[1] > andou[0] * 1.4, "dedo devagar é fino, dedo ligeiro vai longe (%.2f e %.2f)" % andou)
	print("falhas ", falhas); quit(1 if falhas else 0)
