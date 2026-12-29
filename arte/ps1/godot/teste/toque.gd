extends SceneTree
func _initialize():
	call_deferred("teste")
func teste():
	var c=load("res://Principal.tscn").instantiate()
	root.add_child(c)
	await process_frame
	c.mundo.toque=true
	for tamanho in [Vector2(320,568),Vector2(390,844),Vector2(844,390),Vector2(800,600),Vector2(2340,1080),Vector2(720,720)]:
		c.size=tamanho
		c.tamanho()
		var anteriores=[]
		for nome in ["alavanca","som","cheia","atira","mirar","soca","chuta","recarrega"]:
			var r:Rect2=c.area(nome)
			assert(Rect2(Vector2.ZERO,tamanho).encloses(r))
			for outro in anteriores:
				assert(r.get_center().distance_to(outro.get_center()) >= (r.size.x+outro.size.x)*.5)
			anteriores.append(r)
			if anteriores.size()>3:
				for i in 32:
					assert(c.acao_em(r.get_center()+Vector2.RIGHT.rotated(i*TAU/32)*r.size.x*.49)==nome)
		print(tamanho," mira ",c.area("mirar").size.x," tiro ",c.area("atira").size.x)
	quit()
