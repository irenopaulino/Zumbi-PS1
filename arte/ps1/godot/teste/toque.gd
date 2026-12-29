extends SceneTree
func _initialize():
	call_deferred("teste")
func teste():
	var c=load("res://Principal.tscn").instantiate()
	root.add_child(c)
	await process_frame
	c.mundo.toque=true
	c.mundo.h.mirar=true
	c.mundo.h.tiros=5
	for tamanho in [Vector2(320,568),Vector2(390,844),Vector2(844,390),Vector2(800,600),Vector2(2340,1080),Vector2(720,720)]:
		c.size=tamanho
		c.tamanho()
		var tiro:Rect2=c.area("atira")
		var mira:Rect2=c.area("mirar")
		var acao:Rect2=c.area("acao")
		assert(tiro.size.x>acao.size.x and acao.size.x>mira.size.x)
		assert(is_equal_approx(mira.get_center().x,tiro.get_center().x) and mira.end.y<tiro.position.y)
		assert(acao.end.x<tiro.position.x and is_equal_approx(acao.get_center().y,tiro.get_center().y))
		var anteriores=[]
		for nome in ["alavanca","som","cheia","atira","mirar","acao","recarrega"]:
			var r:Rect2=c.area(nome)
			assert(Rect2(Vector2.ZERO,tamanho).encloses(r))
			for outro in anteriores:
				assert(r.get_center().distance_to(outro.get_center()) >= (r.size.x+outro.size.x)*.5)
			anteriores.append(r)
			if anteriores.size()>3:
				for i in 32:
					assert(c.acao_em(r.get_center()+Vector2.RIGHT.rotated(i*TAU/32)*r.size.x*.49)==nome)
		print(tamanho," mira ",c.area("mirar").size.x," tiro ",c.area("atira").size.x)
	var m=c.mundo
	m.h.mirar=false
	c.iniciar_acao(3)
	c.avaliar_acao(true)
	assert(m.h.soco>0 and not m.h.chutando)
	m.h.soco=0
	c.iniciar_acao(4)
	c.inicio_acao-=310
	c.avaliar_acao()
	assert(m.h.chutando and m.h.soco>0)
	m.h.soco=0
	c.avaliar_acao(true)
	assert(m.h.soco==0)
	m.h.p=Vector2(.90,.86)
	c.iniciar_acao(5)
	c.inicio_acao-=400
	c.avaliar_acao(true)
	assert(m.h.chave and not m.item_perto() and m.h.soco==0)
	print("PASS soco, chute único e coleta sem ataque")
	quit()
