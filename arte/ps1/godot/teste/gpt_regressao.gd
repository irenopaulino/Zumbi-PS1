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
	var mapa: Mundo = cena.mundo; mapa.no_pronto = false; mapa.monta_antigo(); mapa.nascidos = 0; cena.tamanho(); mapa.nova()      # estes testes são do mapa antigo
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
	m.nasce(Vector2(-6,1)); m.nasce(Vector2(6,1))
	for o in m.zumbis:
		var g: Gente = o.g
		variantes.append(g.variante_zumbi)
		verifica(g.corpo.mesh.get_surface_count() == (1 if g.variante_zumbi==0 else 2) and g.mat.shader != null, "malha e material de variante %d" % g.variante_zumbi)
		for i in 120:
			g.arrasta(i / 75.0, i / 60.0, 0, .3)
			g.aplica(1.0 / 60.0)
		verifica(g.raiz.is_finite() and g.gpos[Gente.CABECA].is_finite(), "pose válida em dois ciclos")
	verifica(variantes == [0, 4, 1, 2, 0], "quatro perfis sem variante feminina, ciclo de respawn")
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
		h.p = Vector2(0, 3.15); h.giro = 0.0; h.soco = Mundo.SOCO; h.chutando = false; h.golpe = golpe; h.bateu = false
		h.v = Vector2.ZERO; h.empurra = Vector2.ZERO; m.congela = 0
		m.comecou = true; z.p = Vector2(0, 3.96); z.v = Vector2.ZERO; z.bote = 0.0; z.dor = 0.0; z.empurra = Vector2.ZERO; z.vida = 4.0
		var vida: float = z.vida
		var menor := 100.0
		for i in 70:
			m._physics_process(1.0 / 60.0)
			menor = minf(menor, h.p.distance_to(z.p))
		verifica(menor >= .644, "golpe %d e reação: corpos não se atravessam (mínimo %.3f m)" % [golpe, menor])
		verifica(z.vida < vida, "golpe %d ainda causa dano" % golpe)
	# Chute deve interromper mordida, manter distância e empurrar mais de um metro.
	m.comecou=true; h.p=Vector2(0,3); h.giro=0.0; h.soco=0.0; h.vida=4; h.morto=0.0; h.dor=0.0
	h.v=Vector2.ZERO; h.empurra=Vector2.ZERO; m.congela=0
	z.p=Vector2(0,3.85); z.v=Vector2.ZERO; z.bote=Mundo.MORDIDA; z.dor=0.0; z.empurra=Vector2.ZERO; z.vida=4.0
	m.chuta()
	verifica(h.chutando and h.soco==Mundo.CHUTE,"chute frontal inicia")
	var maior := 0.0
	var esticou := 0.0
	var separacao_chute := 10.0
	var ossos_chute := true
	var apoio_inicial := Vector3.INF
	var deriva := 0.0
	var joelho_recolhido := false
	var extensao_diagonal := false
	for i in 110:
		m._physics_process(1.0/60.0)
		maior=maxf(maior,h.p.distance_to(z.p))
		esticou=maxf(esticou,F.gpos[Gente.PE_D].z)
		separacao_chute=minf(separacao_chute,h.p.distance_to(z.p))
		if F.nome=="chuta":
			var coxa: Vector3 = F.gpos[Gente.CANELA_D]-F.gpos[Gente.COXA_D]
			var canela: Vector3 = F.gpos[Gente.PE_D]-F.gpos[Gente.CANELA_D]
			if coxa.y > .06 and coxa.z > .30 and canela.y < -.30: joelho_recolhido = true
			if h.soco/Mundo.CHUTE>.32 and h.soco/Mundo.CHUTE<.70:
				var base: Vector3 = F.global_transform*F.gpos[Gente.PE_E]
				if not apoio_inicial.is_finite(): apoio_inicial=base
				deriva=maxf(deriva,base.distance_to(apoio_inicial))
			var pe: Vector3 = F.ggiro[Gente.PE_D] * Vector3.BACK
			if joelho_recolhido and coxa.normalized().dot(canela.normalized()) > .96 and coxa.z > .30 and canela.z > .30 and pe.y > .50 and pe.z > .35:
				extensao_diagonal=true
			for k in range(1,17):
				var pai:int=Gente.PAI[k]
				if absf(F.gpos[k].distance_to(F.gpos[pai])-F.lugar[k].distance_to(F.lugar[pai]))>.001: ossos_chute=false
	verifica(maior>=1.65,"chute afasta o zumbi (distância máxima %.2f m)"%maior)
	verifica(z.vida<4.0,"chute acerta o zumbi")
	verifica(esticou>.35,"perna estende à frente (%.2f m)"%esticou)
	verifica(apoio_inicial.is_finite() and deriva<.025,"pé de apoio durante a extensão: %.3f m"%deriva)
	verifica(ossos_chute,"chute mantém todos os comprimentos dos ossos")
	verifica(joelho_recolhido and extensao_diagonal,"joelho sobe e dobra antes da extensão; pé diagonal")
	verifica(separacao_chute>=.644,"chute não atravessa o corpo (%.3f m)"%separacao_chute)
	# Mordida: aproximação limitada, contato da cabeça e do tronco, dano único.
	m.comecou=true; h.p=Vector2(0,3); h.dor=0.0; h.vida=4; h.morto=0.0; h.empurra=Vector2.ZERO
	z.p=Vector2(0,3.90); z.giro=PI; z.v=Vector2.ZERO; z.bote=Mundo.MORDIDA; z.dor=0.0; z.empurra=Vector2.ZERO; z.vida=4.0
	var min_corpo := 10.0; var min_cabeca := 10.0; var min_peito := 10.0; var min_boca := 10.0
	for i in 60:
		m.zumbi(z,1.0/60.0)
		var g: Gente=z.g
		var cab: Vector3=g.global_transform*g.gpos[Gente.CABECA]; var peito: Vector3=g.global_transform*g.gpos[Gente.PEITO]
		var boca: Vector3=g.global_transform*(g.gpos[Gente.CABECA]+g.ggiro[Gente.CABECA]*Vector3(0,-.048,.104))
		min_boca=minf(min_boca,h.p.distance_to(Vector2(boca.x,boca.z)))
		min_corpo=minf(min_corpo,h.p.distance_to(z.p))
		min_cabeca=minf(min_cabeca,h.p.distance_to(Vector2(cab.x,cab.z)))
		min_peito=minf(min_peito,h.p.distance_to(Vector2(peito.x,peito.z)))
	verifica(min_corpo>=.82,"mordida mantém corpos afastados (%.3f m)"%min_corpo)
	verifica(min_peito>=.45 and min_cabeca>=.29,"tronco e cabeça não atravessam alvo (%.3f / %.3f m)"%[min_peito,min_cabeca])
	verifica(min_boca<=.37 and min_boca>=.16,"boca alcança superfície sem penetrar (%.3f m)"%min_boca)
	verifica(h.vida==3,"mordida causa exatamente um ponto de dano")
	verifica(h.get("reacao",0.0)>0 and h.empurra.length()>0,"protagonista reage ao contato")
	h.dor=0; z.bote=Mundo.MORDIDA; z.p=Vector2(0,3.9)
	for i in 40:
		if i==18: h.p=Vector2(2,3)
		m.zumbi(z,1.0/60)
	verifica(h.vida==3,"desvio durante mordida evita dano")
	m.reacao_tiro(z,Gente.BRACO_E)
	m.fere(z,.7,Vector3(0,1.4,3.9),1.3,Gente.BRACO_E)
	verifica(z.bote==0 and z.braco_ferido>0,"tiro no braço interrompe bote")
	m.reacao_tiro(z,Gente.CANELA_D)
	m.fere(z,.7,Vector3(0,.5,3.9),1.3,Gente.CANELA_D)
	verifica(z.manca>3 and z.membro==Gente.CANELA_D,"lesão localizada na perna")
	# Morte intacta: todos os ossos mantêm comprimento de repouso e pose finita.
	for g: Gente in [F,z.g,m.zumbis[1].g,m.zumbis[2].g]:
		g.morre(Vector3(.3,0,-1),3.0)
		var ossos_ok := true
		for i in 100:
			g.aplica(1.0/60.0)
			for j in range(1,17):
				var pai: int=Gente.PAI[j]
				if not g.gpos[j].is_finite() or absf(g.gpos[j].distance_to(g.gpos[pai])-g.lugar[j].distance_to(g.lugar[pai]))>.001: ossos_ok=false
		verifica(ossos_ok and g.caiu and g.gpos[Gente.PEITO].y<.50,"morte articulada intacta e deitada, variante %d (peito %.3f m)"%[g.variante_zumbi,g.gpos[Gente.PEITO].y])
	print("REGRESSÃO GPT: ", "OK" if erros == 0 else "%d ERROS" % erros)
	cena.queue_free()
	await process_frame
	quit(0 if erros == 0 else 1)
