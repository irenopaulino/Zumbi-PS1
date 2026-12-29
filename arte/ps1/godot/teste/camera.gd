extends SceneTree
var falhas := 0
func verificar(ok: bool, nome: String) -> void:
	if not ok:
		falhas += 1
		push_error(nome)
	else: print("PASS ",nome)
func _initialize() -> void:
	call_deferred("testar")
func testar() -> void:
	var cena = load("res://Principal.tscn").instantiate()
	root.add_child(cena)
	await process_frame
	var m: Mundo = cena.mundo
	m.set_physics_process(false)
	var q = m.quadro
	var dt := 1.0/60
	m.mudo=true
	m.comecou=true
	var fixo := m.cam.position
	var rumo: Vector2 = q.movimento(Vector2.RIGHT,dt)
	m.h.p.x=1.8
	m.camera(dt)
	verificar(m.cam.position==fixo,"tripé imóvel no pátio")
	m.h.p.x=4.2
	var reto := true
	for i in 60:
		m.camera(dt)
		if i==4: verificar(q.restante>0,"graça")
		if q.movimento(Vector2.RIGHT,dt).distance_to(rumo)>.001: reto=false
	verificar(reto and q.setor==1 and q.restante==0,"continuidade física")
	verificar(q.movimento(Vector2.ZERO,dt)==Vector2.ZERO,"soltar")
	m.h.p=Vector2(0,3)
	m.h.giro=PI
	m.camera(dt)
	var plano := m.cam.transform
	var fov := m.cam.fov
	m.troca_mira()
	var estavel := true
	for i in 18:
		m.camera(dt)
		estavel = estavel and m.cam.transform.is_equal_approx(plano) and is_equal_approx(m.cam.fov,fov)
	verificar(estavel and m.h.giro==PI,"mira sem movimento de câmera ou giro do jogador")
	m.h.sobe=1.0
	m.atira()
	m.atira()
	verificar(m.h.tiros==11 and m.fim_tiro.z>=0,"um tiro, parede bloqueia")
	m.camera(dt)
	verificar(q.impulso>.015,"recuo")
	for i in 18: m.camera(dt)
	verificar(q.impulso<.002,"recuperação")
	m.troca_mira()
	for i in 18: m.camera(dt)
	verificar(m.cam.position.is_equal_approx(fixo),"retorno ao tripé")
	var inimigo: Dictionary=m.zumbis[0]
	inimigo.p=Vector2(2,3)
	inimigo.g.position=Vector3(2,0,3)
	var cabeca: Vector3=inimigo.g.esq.global_transform*inimigo.g.esq.get_bone_global_pose(Gente.CABECA)*Vector3(0,.10,0)
	var dir := (cabeca-Vector3(0,1.42,3)).normalized()
	m.h.giro=atan2(dir.x,dir.z)
	m.troca_mira()
	q.inclinacao=asin(dir.y)
	m.h.espera=0.0
	for i in 20: m.camera(dt)
	m.riscos()
	verificar(m.risco.get_surface_count()>0 and m.h.quem==inimigo and m.h.parte==Gente.CABECA,"laser no crânio")
	verificar(inimigo.vida==4,"vida cheia")
	m.atira()
	verificar(inimigo.vida<=0 and inimigo.cai>0 and m.h.tiros==10,"um disparo letal")
	m.troca_mira()
	m.h.giro=PI
	m.toque=true
	cena.size=Vector2(844,390)
	cena.tamanho()
	var botao: Vector2=cena.area("mirar").get_center()
	cena.clique(cena.area("alavanca").get_center(),1)
	cena.clique(botao,2)
	var drag:=InputEventScreenDrag.new()
	drag.index=2
	drag.position=botao+Vector2(30,0)
	drag.relative=Vector2(30,0)
	cena._input(drag)
	verificar(cena.alav==1 and m.h.mirar and q.azimute<PI,"movimento e mira simultâneos")
	cena.get_node("Tela").stretch=false
	for tamanho in [Vector2i(422,195),Vector2i(426,240),Vector2i(195,422)]:
		m.get_viewport().size=tamanho
		m.tamanho(Vector2(tamanho))
			# Percurso pelos quatro enquadramentos originais e volta à fachada.
		m.h.mirar=false
		for passo in [[Vector2(0,3),0],[Vector2(2.9,3),0],[Vector2(4,3),1],[Vector2(1,1),2],[Vector2(-8.5,0),3],[Vector2(-4,3),0]]:
			m.h.p=passo[0]
			m.camera(dt)
			var ref: Array=Mundo.CAMERAS[passo[1]]
			var esperado:=Transform3D(Basis.IDENTITY,ref[0]).looking_at(ref[1])
			var f: float=ref[2]
			if m.razao<1.4: f=rad_to_deg(2*atan(tan(deg_to_rad(f)/2)*1.4))
			verificar(m.atual==passo[1] and m.cam.transform.is_equal_approx(esperado) and is_equal_approx(m.cam.fov,f),"câmera original %d em %s"%[passo[1],tamanho])
	cena.queue_free()
	await process_frame
	quit(falhas)
