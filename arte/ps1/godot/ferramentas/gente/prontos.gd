extends SceneTree
# Monta uma vez, aqui, o que o jogo montava no meio da partida: a malha de cada tipo de zumbi e as poses já alisadas.
# Rodar depois de mexer em gente/*.json, em Gente.malha, forma_zumbi, veste_zumbi, pe_descalco ou alisa:
#   godot --headless --path . -s ferramentas/gente/prontos.gd
const VARIANTES := {"homem": [-1], "zumbi": [0, 1, 2, 4]}
## Vértice repetido vira um só: o desenho é o mesmo e a placa de vídeo dobra o corpo com um terço das contas.
static func junta(a: Array) -> Array:
	var visto := {}; var de := PackedInt32Array(); var I := PackedInt32Array(); var velho: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in velho:
		var chave := [a[Mesh.ARRAY_VERTEX][i], a[Mesh.ARRAY_NORMAL][i], a[Mesh.ARRAY_TEX_UV][i], a[Mesh.ARRAY_COLOR][i], a[Mesh.ARRAY_BONES].slice(i * 4, i * 4 + 4), a[Mesh.ARRAY_WEIGHTS].slice(i * 4, i * 4 + 4)]
		if not visto.has(chave): visto[chave] = de.size(); de.append(i)
		I.append(visto[chave])
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var C := PackedColorArray(); var B := PackedInt32Array(); var W := PackedFloat32Array()
	for i in de:
		V.append(a[Mesh.ARRAY_VERTEX][i]); N.append(a[Mesh.ARRAY_NORMAL][i]); U.append(a[Mesh.ARRAY_TEX_UV][i]); C.append(a[Mesh.ARRAY_COLOR][i])
		B.append_array(a[Mesh.ARRAY_BONES].slice(i * 4, i * 4 + 4)); W.append_array(a[Mesh.ARRAY_WEIGHTS].slice(i * 4, i * 4 + 4))
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = V; r[Mesh.ARRAY_NORMAL] = N; r[Mesh.ARRAY_TEX_UV] = U; r[Mesh.ARRAY_COLOR] = C; r[Mesh.ARRAY_BONES] = B; r[Mesh.ARRAY_WEIGHTS] = W; r[Mesh.ARRAY_INDEX] = I
	return r
static func corpo(quem: String) -> Dictionary:
	var D: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://gente/%s.json" % quem)); var r := {}
	for k in ["juntas", "pano", "arma", "esquerda"]: r[k] = D[k]
	for v: int in VARIANTES[quem]:
		var m := Gente.malha(D, v, quem == "homem"); var L := []
		for i in m.get_surface_count(): L.append(junta(m.surface_get_arrays(i)))
		r["pronta_malha_%d" % v] = L
	return r
static func movimento(n: String) -> Dictionary:
	var r: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://gente/%s.json" % n))
	for nome: String in r:
		if not (r[nome] is Dictionary and r[nome].has("q")): continue
		var c: Dictionary = r[nome]; var a: Array = c.q; var g := []
		for k in range(0, a.size(), 4): g.append(Quaternion(a[k], a[k + 1], a[k + 2], a[k + 3]).normalized())
		c.g = Gente.alisa(c, g) if nome in ["parado", "mira"] else g
		c.erase("q")
	return r
func _initialize() -> void:
	# a malha precisa dos dados em texto, não do arquivo pronto de antes
	for n in ["homem", "zumbi"]: Gente.guardado[n] = JSON.parse_string(FileAccess.get_file_as_string("res://gente/%s.json" % n))
	for n in ["homem", "zumbi", "movimento", "chute_cmu"]:
		var f := FileAccess.open("res://gente/%s.dat" % n, FileAccess.WRITE); f.store_var(corpo(n) if VARIANTES.has(n) else movimento(n)); f.close(); print("feito ", n)
	quit()
