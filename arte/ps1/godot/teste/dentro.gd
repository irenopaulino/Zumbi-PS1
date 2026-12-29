extends SceneTree
# A casa por dentro: dá para andar em todos os cômodos, as câmeras sempre mostram o herói, e o caminho inteiro funciona.
var falhas := 0; var P; var m: Mundo; var D: Dentro
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS ", nome)
	else: falhas += 1; push_error(nome)
func _initialize() -> void: executa()
func espera(n: int) -> void: for k in n: await physics_frame
func vai(alvo: Vector2) -> bool:                                       # anda desviando dos móveis (busca em grade) até chegar perto
	var o := Dentro.origem(D.sala); var ini := m.h.p - o as Vector2; var G := .15; var de := Vector2i((ini / G).round()); var fila := [de]; var pai := {de: de}; var fim = null
	while not fila.is_empty():
		var c: Vector2i = fila.pop_front(); var p := Vector2(c) * G
		if p.distance_to(alvo) < .22 or (fim == null and p.distance_to(alvo) < .55 and fila.is_empty()): fim = c; break
		for d in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
			var n: Vector2i = c + d; if pai.has(n): continue
			var q := Vector2(n) * G; if m.anda_para(o + p, q - p, .24).distance_to(o + q) > .03: continue
			pai[n] = c; fila.append(n)
	if fim == null:
		var melhor := 9.0
		for c in pai: var d: float = (Vector2(c) * G).distance_to(alvo); if d < melhor: melhor = d; fim = c
		if melhor > .95: return false
	m.h.p = o + Vector2(fim) * G; m.h.v = Vector2.ZERO; m.camera(0.0); return true
func faz_(nome: String) -> bool:
	for q in Dentro.COISAS: if q[0] == nome: if not vai(q[2]): print("nao chega em ", nome); return false
	var a := D.perto(); if a.is_empty() or str(a[1]) != nome: print("perto de ", nome, " acha ", a, " em ", m.h.p - Dentro.origem(D.sala)); return false
	return m.pegar_item()
func porta(i: int) -> bool:
	var s := D.sala; if not vai(Dentro.SALAS[s].portas[i][0]): print("nao chega na porta ", i, " de ", s); return false
	var a := D.perto(); if a != ["porta", i]: print("porta ", i, " da sala ", s, " acha ", a); return false
	m.pegar_item(); await espera(50); return D.sala != s or not D.ativo()
func limpa() -> void:
	for z in m.zumbis: z.g.queue_free(); z.sombra.queue_free()
	m.zumbis = []
func executa() -> void:
	P = load("res://Principal.tscn").instantiate(); root.add_child(P); root.size = Vector2i(1280, 592); P.teste = true
	await process_frame
	m = P.mundo; m.mudo = true; P.inicio(true); D = m.dentro; await espera(2)
	m.h.p = Fazenda.prende(Pronto.PORTA); verifica(m.item_perto() and m.pegar_item(), "a porta da frente abre"); await espera(50)
	verifica(D.sala == Dentro.SALA, "entrou na sala")
	# câmeras: em todo lugar onde ele pisa, corpo inteiro na tela
	for i in Dentro.SALAS.size():
		if D.sala != i: D.muda(i, Dentro.SALAS[i].anda.get_center())
		limpa(); var r: Rect2 = Dentro.SALAS[i].anda; var o := Dentro.origem(i); var tot := 0; var ruim := []; var cobre := []; var x := r.position.x
		while x <= r.end.x:
			var z := r.position.y
			while z <= r.end.y:
				var p := o + Vector2(x, z)
				if m.anda_para(p, Vector2.ZERO, .24).distance_to(p) < .02:
					tot += 1; m.h.p = p; m.atual = -1; m.camera_original(); var v := 0
					for y in [.35, .95, 1.70]: var w := Vector3(p.x, y, p.y); if not m.cam.is_position_behind(w) and Rect2(Vector2.ZERO, m.tela).grow(4).has_point(m.cam.unproject_position(w)): v += 1
					if v < 3: ruim.append(Vector2(snappedf(x, .1), snappedf(z, .1)))
				z += .3
			x += .3
		print(Dentro.SALAS[i].n, " pontos ", tot, " cortados ", ruim.size(), " ", ruim.slice(0, 14)); verifica(ruim.size() <= tot * .04, "câmera mostra o herói inteiro em %s (%d de %d cortados)" % [Dentro.SALAS[i].n, ruim.size(), tot])
	# zumbis: longe da porta por onde ele entra
	for i in Dentro.SALAS.size():
		for z in Dentro.SALAS[i].mortos:
			var perto := 9.0
			for s in i: for a in Dentro.SALAS[s].portas: if a[1] == i: perto = minf(perto, (a[2] as Vector2).distance_to(z))
			verifica(perto > 1.7, "zumbi de %s longe da entrada (%.1f m)" % [Dentro.SALAS[i].n, perto])
	# o caminho inteiro
	D.recomeca(); P.inicio(true); await espera(2); m.h.p = Fazenda.prende(Pronto.PORTA); m.pegar_item(); await espera(50); limpa()
	verifica(faz_("cartaz") and not D.ver.is_empty(), "lê o cartaz"); D.fecha()
	verifica(faz_("desmina") and not D.ver.is_empty(), "vê o desenho da mina"); D.fecha()
	verifica(faz_("armario") and not D.tem("doze"), "armário trancado sem a chave")
	m.h.vida = 1; verifica(faz_("vida1") and m.h.vida == 3, "usa a maleta"); var r0: int = m.h.reserva; verifica(faz_("bala1") and m.h.reserva == r0 + 24, "pega as balas")
	verifica(await porta(0), "sala para o corredor"); verifica(m.zumbis.size() == 1, "zumbi no corredor"); limpa()
	verifica(await porta(1), "corredor para a cozinha"); limpa()
	verifica(faz_("bala2"), "balas na pia"); var a := D.sala; vai(Vector2(4.5, .34)); m.pegar_item(); await espera(3); verifica(D.sala == a and D.viu_corrente, "porta dos fundos acorrentada")
	verifica(await porta(0), "volta ao corredor"); limpa(); verifica(await porta(2), "corredor para o banheiro"); m.h.vida = 2; verifica(faz_("vida2"), "maleta do banheiro"); verifica(await porta(0), "sai do banheiro")
	verifica(await porta(3), "sobe a escada"); verifica(D.sala == Dentro.PATAMAR, "chegou em cima"); limpa()
	verifica(await porta(1), "quarto dos pais"); limpa(); verifica(faz_("alicate"), "pega o corta-corrente"); verifica(faz_("bala3"), "balas da cômoda"); verifica(await porta(0), "sai do quarto")
	verifica(await porta(2), "quarto da menina"); verifica(m.zumbis.is_empty(), "ninguém no quarto dela"); verifica(faz_("cx12"), "cartuchos ao lado da cama"); verifica(faz_("desrelogio"), "vê o desenho do relógio"); D.fecha(); verifica(faz_("desfamilia"), "vê o desenho da casa"); D.fecha(); verifica(faz_("janela"), "olha a janela")
	verifica(await porta(0) and await porta(0) and await porta(0), "volta até a sala")
	verifica(faz_("relogio") and D.ver.get("tipo", "") == "relogio", "abre o relógio"); verifica(not D.confere(), "hora errada não abre")
	# move os ponteiros com o dedo, na tela
	m.toque = true; var q: Rect2 = P.mostrador(); var c := q.get_center()
	for k in 2:
		var h0: float = (D.hora + D.minuto / 60.0) / 12.0 if k == 0 else D.minuto / 60.0; var raio := q.size.x * (.20 if k == 0 else .31); var h1 := (4.0 + D.minuto / 60.0) / 12.0 if k == 0 else 10.0 / 60.0
		var e := InputEventScreenTouch.new(); e.index = 0; e.pressed = true; e.position = c + Vector2(sin(h0 * TAU), -cos(h0 * TAU)) * raio; P._input(e)
		var g := InputEventScreenDrag.new(); g.index = 0; g.position = c + Vector2(sin(h1 * TAU), -cos(h1 * TAU)) * raio; P._input(g); e = e.duplicate(); e.pressed = false; e.position = g.position; P._input(e)
	verifica(D.tem("chave12") and D.ver.is_empty(), "4:10 no dedo abre o relógio (%s:%s)" % [D.hora, D.minuto])
	verifica(faz_("armario") and D.tem("doze") and m.h.arma == 1 and m.h.tiros == 5, "pega a 12")
	# a 12 derruba de perto
	m.nasce(m.h.p + Vector2(-.2, 2.6)); var z: Dictionary = m.zumbis[0]; z.pausa = 9.0; m.h.giro = atan2(z.p.x - m.h.p.x, z.p.y - m.h.p.y); m.troca_mira()
	for k in 30: z.pausa = 9.0; m.cruz_em(m.osso(z, Gente.PEITO)); await physics_frame
	m.atira(); verifica(z.vida <= 0 and m.h.tiros == 4, "um tiro de 12 no peito, de perto, derruba"); m.troca_mira(); var bb: Vector3 = m.homem.boca(); print("boca da 12 ", bb - Vector3(m.h.p.x, 0, m.h.p.y)); await espera(20)
	m.troca_arma(); verifica(m.h.arma == 0, "volta para a pistola"); limpa()
	# morrer lá dentro
	m.h.vida = 0; m.h.morto = .01; await espera(200); m.nova(); P.fim = -1; await espera(2); verifica(D.sala == Dentro.SALA and m.h.vida == 4 and D.tem("doze") and D.tem("alicate"), "morreu: volta na porta da sala com o que achou"); limpa()
	verifica(await porta(0) and await porta(1), "volta à cozinha"); limpa(); vai(Vector2(4.5, .34)); m.pegar_item(); verifica(D.tem("corrente"), "corta a corrente"); m.pegar_item(); await espera(50)
	verifica(not D.ativo() and m.h.p.distance_to(Pronto.FUNDOS) < .6 and m.no_pronto and m.pronto.tela.visible, "sai pela porta da cozinha, do lado da casa"); verifica(m.porta_dos_fundos() and m.pegar_item(), "e pode voltar por ela"); await espera(50); verifica(D.sala == Dentro.COZINHA, "de novo na cozinha"); m.pegar_item(); await espera(50); verifica(Fazenda.prende(m.h.p).distance_to(m.h.p) < .3, "lá fora tudo no lugar")
	print("falhas ", falhas); quit(1 if falhas else 0)
