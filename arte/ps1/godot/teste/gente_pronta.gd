extends SceneTree
# Os zumbis e as poses guardados prontos têm que ser iguais aos calculados na hora, número por número.
const Prontos := preload("res://ferramentas/gente/prontos.gd")
func _initialize() -> void:
	var falhas := 0
	for n in ["homem", "zumbi"]: Gente.guardado[n] = JSON.parse_string(FileAccess.get_file_as_string("res://gente/%s.json" % n))
	for n in ["homem", "zumbi", "movimento", "chute_cmu"]:
		var certo: Dictionary = Prontos.corpo(n) if Prontos.VARIANTES.has(n) else Prontos.movimento(n)
		var f := FileAccess.open("res://gente/%s.dat" % n, FileAccess.READ); var tem = f.get_var() if f else null
		if tem is Dictionary and var_to_bytes(tem) == var_to_bytes(certo): print("PASS %s pronto igual ao calculado" % n)
		else: falhas += 1; push_error("%s.dat velho: rode ferramentas/gente/prontos.gd" % n)
	# juntar vértice repetido não pode mudar nenhum triângulo
	for quem: String in Prontos.VARIANTES: for v: int in Prontos.VARIANTES[quem]:
		var m := Gente.malha(Gente.guardado[quem], v, quem == "homem"); var L: Array = Prontos.corpo(quem)["pronta_malha_%d" % v]; var ruim := 0; var cantos := 0
		for s in m.get_surface_count():
			var a := m.surface_get_arrays(s); var b: Array = L[s]; var ia: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var ib: PackedInt32Array = b[Mesh.ARRAY_INDEX]
			if ia.size() != ib.size(): ruim += 1; continue
			for k in ia.size():
				cantos += 1; var x := ia[k]; var y := ib[k]
				for q in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_COLOR]: ruim += int(a[q][x] != b[q][y])
				for j in 4: ruim += int(a[Mesh.ARRAY_BONES][x * 4 + j] != b[Mesh.ARRAY_BONES][y * 4 + j] or a[Mesh.ARRAY_WEIGHTS][x * 4 + j] != b[Mesh.ARRAY_WEIGHTS][y * 4 + j])
		if ruim == 0 and L.size() == m.get_surface_count(): print("PASS %s %d: %d cantos iguais" % [quem, v, cantos])
		else: falhas += 1; push_error("%s %d: %d cantos diferentes" % [quem, v, ruim])
	print("falhas ", falhas); quit(1 if falhas else 0)
