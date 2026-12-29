extends SceneTree
# Zumbi e câmera: ninguém nasce dentro do quadro e ninguém morde de fora dele sem gemer antes.
var falhas := 0
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS ", nome)
	else: falhas += 1; push_error(nome)
func _initialize() -> void: executa()
func executa() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); root.size = Vector2i(1280, 592); P.teste = true
	await process_frame
	var m: Mundo = P.mundo; P.inicio(); m.h.chave = true
	var antes := m.zumbis.size(); var visto := 0; var nascidos := 0
	for k in 220:                                           # da cabana até dentro da fazenda
		m.h.p = Vector2(.2 + k * .15, 3.6); m.h.vida = 4; m.h.dor = 0.0
		await physics_frame
		for i in range(antes, m.zumbis.size()): nascidos += 1; if m.no_quadro(Laco.PONTOS[m.zumbis[i].id]): visto += 1
		antes = m.zumbis.size()
	verifica(nascidos == 4, "os quatro da fazenda nasceram (%d)" % nascidos); verifica(visto == 0, "nenhum nasceu dentro do quadro")
	m.h.p = Vector2(44.5, -19.2); m.atual = -1; await physics_frame; antes = m.zumbis.size(); nascidos = 0; visto = 0
	m.laco.fila.append_array([4, 5, 6])
	for k in 20:
		m.h.p = Vector2(44.5, -19.2); m.h.vida = 4
		await physics_frame
		for i in range(antes, m.zumbis.size()): nascidos += 1; if m.no_quadro(Laco.PONTOS[m.zumbis[i].id]): visto += 1
		antes = m.zumbis.size()
	verifica(nascidos == 3 and visto == 0, "o barulho do cadeado chama três, fora do quadro (%d, %d vistos)" % [nascidos, visto])
	# colado nele e fora do quadro: só morde depois do aviso
	for z in m.zumbis.slice(1): z.g.queue_free(); z.sombra.queue_free()
	m.zumbis = [m.zumbis[0]]; var z: Dictionary = m.zumbis[0]; var achou := false
	for c in Mundo.CAMERAS:
		var r: Rect2 = c[3]
		for a in 49:
			var p := r.position + r.size * Vector2(a % 7 + .5, a / 7 + .5) / 7.0; m.h.p = p; m.atual = -1; m.camera(0.0)
			for t in 8:
				var q := p + Vector2.from_angle(TAU * t / 8) * .9
				if m.no_quadro(p) and not m.no_quadro(q) and m.anda_para(q, Vector2.ZERO, .24).distance_to(q) < .01 and m.anda_para(p, Vector2.ZERO, .24).distance_to(p) < .01: m.h.p = p; z.p = q; achou = true; break
			if achou: break
		if achou: break
	verifica(achou, "há lugar fora do quadro perto dele")
	var onde := [m.h.p, z.p]; z.giro = atan2(onde[0].x - onde[1].x, onde[0].y - onde[1].y); z.oculto = 0.0; z.bote = 0.0; z.pausa = 0.0; z.dor = 0.0; m.h.dor = 0.0; m.h.vida = 4; var quadros := -1
	for k in 300:
		m.h.p = onde[0]; z.p = onde[1]
		await physics_frame
		if z.bote > 0: quadros = k; break
	verifica(quadros > 90, "fora do quadro só morde depois do aviso (%d quadros)" % quadros)
	print("falhas ", falhas); quit(1 if falhas else 0)
