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
	m.troca_mira()
	for i in 18: m.camera(dt)
	verificar(q.zoom>.999 and m.cam.position.z>4 and m.cam.position.x>.3 and m.h.giro==PI,"ombro sem giro")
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
		var fora := 0
		var n := 0
		m.h.mirar=false
		for x in range(-7,11):
			for z in range(-4,7):
				var p:=Vector2(x,z)
				if m.anda_para(p,Vector2.ZERO,Mundo.RAIO_HOMEM).distance_to(p)>.01: continue
				m.h.p=p
				for i in 8: q.atualizar(m.cam,m.h,.1)
				m.abre()
				n+=1
				for y in [0,1.8]:
					var pixel:=m.cam.unproject_position(Vector3(x,y,z))
					if not Rect2(Vector2.ZERO,Mundo.tela).has_point(pixel):
						fora+=1
						if fora<6: print(p," ",q.setor," ",pixel)
		print("amostras ",n," fora ",fora)
		verificar(fora==0,"pés e cabeça no quadro")
	cena.queue_free()
	await process_frame
	quit(falhas)
