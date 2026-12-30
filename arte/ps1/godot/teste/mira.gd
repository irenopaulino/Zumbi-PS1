extends SceneTree
# A cruz manda: onde ela está na tela, é ali que o tiro pega. Cabeça, braço, perna, zumbi de trás, em todas as câmeras.
var falhas := 0
func verifica(ok: bool, nome: String) -> void:
	if ok: print("PASS ", nome)
	else: falhas += 1; push_error(nome)
func _initialize() -> void: executa()
func limpo(m: Mundo, a: Vector2, b: Vector2) -> bool:
	for k in 30:
		var q := a.lerp(b, k / 29.0)
		if m.anda_para(q, Vector2.ZERO, .24).distance_to(q) > .02: return false
	return true
func executa() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); root.size = Vector2i(1280, 592); P.teste = true
	await process_frame
	var m: Mundo = P.mundo; m.mudo = true
	for novo in [false, true]:
		P.inicio(novo)
		# sempre os mesmos dois: o da frente em pé. Com o curvado na frente a bala passa por cima da cabeça dele e pega o de trás, e está certo.
		while m.zumbis.size() > 0: m.zumbis[0].g.queue_free(); m.zumbis[0].sombra.queue_free(); m.zumbis.remove_at(0)
		seed(7); m.nascidos = 0; m.nasce(Vector2(2, 3)); m.nasce(Vector2(3, 3))
		m.comecou = true; m.laco.acordados = true; m.laco.fila = []; await physics_frame
		while m.zumbis.size() > 2: var u: Dictionary = m.zumbis.pop_back(); u.g.queue_free(); u.sombra.queue_free()
		var C: Array = Pronto.CAMERAS if novo else Mundo.CAMERAS; var R := RandomNumberGenerator.new(); R.seed = 11
		var n := 0; var parte := 0; var certo := 0; var pior := 0.0; var rumo := 0.0; var errou := {}; var fora := 0; var vazio := 0; var tras := 0; var tras_ok := 0; var sem := []; var na_frente := 0; var injusto := 0; var fila_ok := 0; var fila_n := 0
		for c in C.size():
			var r: Rect2 = C[c][3]; var ok := false; var p := Vector2.ZERO; var q := Vector2.ZERO; var A: Dictionary = m.zumbis[0]; var B: Dictionary = m.zumbis[1]
			for t in 400:
				p = r.position + r.size * Vector2(R.randf(), R.randf()); q = p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(2.0, 6.0)
				if not limpo(m, p, q): continue
				m.h.p = p; m.atual = -1; m.camera_original()
				if m.no_quadro(q) and m.cam.is_position_in_frustum(Vector3(q.x, 1.0 + Casa.altura(q), q.y)): ok = true; break
			if not ok: sem.append(c); continue
			var d := q - p; var a2: Vector2 = q + d.normalized() * 1.3 + d.normalized().orthogonal() * .5       # o de trás, meio metro para o lado
			for z in [A, B]: z.vida = 4.0; z.v = Vector2.ZERO; z.pausa = 9.0; z.dor = 0.0; z.bote = 0.0
			A.p = q; B.p = a2; m.h.v = Vector2.ZERO; m.h.giro = atan2(d.x, d.y); m.h.mirar = false; m.h.rec = 0.0; m.h.soco = 0.0
			m.troca_mira()
			for z in [A, B]: for i in Mundo.PARTES.size():
				if z == B and (not limpo(m, p, a2) or i > 1): continue
				for k in 14:                                         # tempo de o braço chegar
					m.h.p = p; m.h.vida = 4; m.h.dor = 0.0; m.h.empurra = Vector2.ZERO; A.p = q; B.p = a2; for y in [A, B]: y.pausa = 9.0; y.bote = 0.0
					var ab := m.trecho(z, Mundo.PARTES[i]); m.cruz_em(ab[0].lerp(ab[1], .5))
					await physics_frame
				var ab := m.trecho(z, Mundo.PARTES[i]); if not m.cruz_em(ab[0].lerp(ab[1], .5)): fora += 1; continue
				m.mirado(); if m.h.barrado or m.bate(m.cam.position, m.cam.position.direction_to(ab[0].lerp(ab[1], .5)), 60.0) < m.cam.position.distance_to(ab[0]) - .3: fora += 1; continue
				var tapa: bool = m.h.quem != z and m.h.quem != null         # o outro está na frente, na tela
				if m.h.quem == z and not m.h.desvio: pior = maxf(pior, m.cam.unproject_position(m.h.alvo3).distance_to(m.alvo)); var ate: Vector2 = Vector2(m.h.alvo3.x, m.h.alvo3.z) - m.h.p; rumo = maxf(rumo, absf(angle_difference(m.h.giro, atan2(ate.x, ate.y))))
				if tapa:                                             # só pode ser outro se ele está mesmo na linha da bala
					var bb: Vector3 = m.homem.boca(); var la := Vector2(bb.x, bb.z); var alvo2 := z.p as Vector2; var outro: Vector2 = m.h.quem.p
					if Geometry2D.get_closest_point_to_segment(outro, la, alvo2).distance_to(outro) < .8 or not m.h.desvio: na_frente += 1
					else: injusto += 1
					continue
				if z == B: tras += 1; tras_ok += int(m.h.quem == B); continue
				n += 1; certo += int(m.h.quem == z)
				var mesma: bool = m.h.parte == Mundo.PARTES[i][0]; parte += int(mesma); if not mesma: errou[[i, m.h.parte]] = errou.get([i, m.h.parte], 0) + 1
			# um exatamente atrás do outro: a cruz na cabeça do de trás, a bala fica no da frente
			var c2 := q + d.normalized() * 1.2
			if limpo(m, p, c2):
				for k in 16:
					m.h.p = p; m.h.vida = 4; m.h.dor = 0.0; m.h.empurra = Vector2.ZERO; A.p = q; B.p = c2; for y in [A, B]: y.pausa = 9.0; y.bote = 0.0
					m.cruz_em(m.osso(B, Gente.PEITO)); await physics_frame
				m.cruz_em(m.osso(B, Gente.PEITO)); m.mirado()
				if not m.h.barrado and m.no_quadro(c2): fila_n += 1; fila_ok += int(m.h.quem == A)
			B.p = a2; await physics_frame
			# cruz ao lado do zumbi, no ar: não pode acertar
			m.cruz_em(m.osso(A, Gente.PEITO)); m.cruz.x += m.tela.y * .16; m.mirado(); var bo: Vector3 = m.homem.boca(); vazio += int(m.h.quem == A and Geometry2D.get_closest_point_to_segment(A.p, Vector2(bo.x, bo.z), m.h.p + Vector2(sin(m.quadro.azimute), cos(m.quadro.azimute)) * 30).distance_to(A.p) > .8)
		print("novo " if novo else "antigo ", "câmeras ", C.size(), " sem lugar ", sem, " partes testadas ", n, " pegou o zumbi ", certo, " a parte exata ", parte, " o de trás ", tras_ok, "/", tras, " tapados ", fora, " erro da cruz em pontos ", pior, " na linha ", na_frente, " injusto ", injusto, " fila ", fila_ok, "/", fila_n, " rumo do corpo ", rumo, " trocas ", errou)
		verifica(certo == n, "a cruz em cima do zumbi acerta o zumbi (%d de %d)" % [certo, n])
		verifica(parte >= n * .9, "acerta a parte apontada (%d de %d)" % [parte, n])
		verifica(tras_ok == tras, "acerta o de trás, meio metro ao lado (%d de %d)" % [tras_ok, tras])
		verifica(pior < .6, "o tiro cai debaixo da cruz (erro %.3f ponto)" % pior)
		verifica(vazio == 0, "cruz ao lado do zumbi não acerta (%d)" % vazio)
		verifica(injusto == 0, "zumbi fora da linha da bala não rouba o tiro (%d)" % injusto)
		verifica(fila_ok >= fila_n * .85, "zumbi bem na frente leva o tiro do de trás (%d de %d)" % [fila_ok, fila_n])
		# tiro de verdade na perna e na cabeça
		var z: Dictionary = m.zumbis[0]; m.h.tiros = 12; m.h.espera = 0.0
		m.h.mirar = false
	print("falhas ", falhas); quit(1 if falhas else 0)
