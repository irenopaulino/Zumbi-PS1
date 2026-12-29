extends SceneTree
# Dedo solto com o relógio aberto, ou com o jogo em segundo plano, não pode ficar valendo. E o herói parado não dá tranco.
var falhas := 0
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS ", nome)
	else: falhas += 1; push_error(nome)
func _initialize() -> void: executa()
func dedo(P, i: int, onde: Vector2, desce: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = onde; e.pressed = desce; P._input(e)
func executa() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); root.size = Vector2i(1280, 592); P.teste = true; await process_frame
	var m: Mundo = P.mundo; m.mudo = true; P.inicio(true); m.toque = true; P.size = Vector2(1280, 592); P.tamanho(); m.dentro.viaja(0, Dentro.SALAS[0].anda.get_center(), PI); for k in 60: await physics_frame
	var alav: Vector2 = P.area("alavanca").get_center(); var acao: Vector2 = P.area("acao").get_center()
	dedo(P, 0, alav, true); dedo(P, 1, acao, true); verifica(P.alav == 0 and P.dono_acao == 1, "os dois dedos valem")
	m.dentro.ver = {tipo = "relogio"}; dedo(P, 0, alav, false); dedo(P, 1, acao, false)
	verifica(P.alav == -1 and P.alav_v == Vector2.ZERO, "soltou a alavanca com o relógio aberto: ele para")
	verifica(P.dono_acao == -1 and P.botoes_pressionados.is_empty(), "soltou a ação com o relógio aberto: o botão volta a funcionar")
	m.dentro.fecha(); P.alav = -1; P.dono_acao = -1; P.botoes_pressionados.clear(); m.h.soco = 0.0
	dedo(P, 0, alav, true); m.troca_mira(); dedo(P, 2, Vector2(640, 200), true); P._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	verifica(P.alav == -1 and P.dedo == -1, "saiu do jogo com o dedo na tela: nada fica preso")
	P.alav = -1; P.dedo = -1; m.h.mirar = false; m.h.soco = 0.0
	# em pé: o jogo para e só pede para virar; deitado de novo, continua de onde estava
	P._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN); dedo(P, 0, P.area("alavanca").get_center(), true); P.anchor_right = 0; P.anchor_bottom = 0; P.size = Vector2(390, 844); P.tamanho(); var antes_t := m.tempo; for k in 20: await physics_frame
	dedo(P, 4, Vector2(200, 700), true); verifica(P.em_pe and m.tempo == antes_t and P.alav == -1 and P.botoes_pressionados.is_empty(), "em pé o jogo para e os dedos soltam")
	P.size = Vector2(1280, 592); P.tamanho(); for k in 20: await physics_frame
	verifica(not P.em_pe and m.tempo > antes_t, "deitado de novo, o jogo continua")
	for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
	m.zumbis = []
	for mirando in [false, true]:
		if mirando != m.h.mirar: m.troca_mira()
		for k in 90: await physics_frame
		var F: Gente = m.homem; var antes := F.gpos.duplicate(); var vel := []; var pior := 0.0
		for k in 500:
			await physics_frame; var v := []; for o in 17: v.append((F.gpos[o] - antes[o]) * 60.0)
			if vel.size(): for o in 17: pior = maxf(pior, (v[o] - vel[o]).length())
			vel = v; antes = F.gpos.duplicate()
		verifica(pior < .08, "parado%s não dá tranco (%.3f)" % [" mirando" if mirando else "", pior])
	print("falhas ", falhas); quit(1 if falhas else 0)
