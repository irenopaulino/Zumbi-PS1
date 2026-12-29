class_name Malha extends RefCounted
## Monta modelos de poucos polígonos, canto por canto.
var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var c := PackedColorArray(); var b := PackedInt32Array(); var w := PackedFloat32Array(); var i := PackedInt32Array()

func canto(p: Vector3, nn: Vector3, u: Vector2, cor := Color.WHITE, o1 := 0, o2 := 0, k := 0.0) -> void:
	v.append(p); n.append(nn); uv.append(u); c.append(cor); b.append_array([o1, o2, 0, 0]); w.append_array([1.0 - k, k, 0.0, 0.0])
## p = quatro cantos (cima-esquerda, cima-direita, baixo-direita, baixo-esquerda). corta = em quantos pedaços, para a textura entortar menos.
func quadra(p: Array, nn: Vector3, r := Rect2(0, 0, 1, 1), corta := Vector2i.ONE, cima := Color.WHITE, baixo := Color.WHITE) -> void:
	for y in corta.y: for x in corta.x:
		var z := v.size()
		for q in [Vector2(x, y), Vector2(x + 1, y), Vector2(x + 1, y + 1), Vector2(x, y + 1)]:
			var t: Vector2 = q / Vector2(corta); canto((p[0] as Vector3).lerp(p[1], t.x).lerp((p[3] as Vector3).lerp(p[2], t.x), t.y), nn, r.position + r.size * t, cima.lerp(baixo, t.y))
		i.append_array([z, z + 1, z + 2, z, z + 2, z + 3])
func caixa(a: Vector3, z: Vector3, r := Rect2(0, 0, 1, 1), baixo := Color.WHITE, corta := Vector2i.ONE) -> void:
	var P := func(x, y, k) -> Vector3: return Vector3(z.x if x else a.x, z.y if y else a.y, z.z if k else a.z)
	quadra([P.call(0, 1, 1), P.call(1, 1, 1), P.call(1, 0, 1), P.call(0, 0, 1)], Vector3.BACK, r, corta, Color.WHITE, baixo); quadra([P.call(1, 1, 0), P.call(0, 1, 0), P.call(0, 0, 0), P.call(1, 0, 0)], Vector3.FORWARD, r, corta, Color.WHITE, baixo)
	quadra([P.call(0, 1, 0), P.call(0, 1, 1), P.call(0, 0, 1), P.call(0, 0, 0)], Vector3.LEFT, r, corta, Color.WHITE, baixo); quadra([P.call(1, 1, 1), P.call(1, 1, 0), P.call(1, 0, 0), P.call(1, 0, 1)], Vector3.RIGHT, r, corta, Color.WHITE, baixo)
	quadra([P.call(0, 1, 0), P.call(1, 1, 0), P.call(1, 1, 1), P.call(0, 1, 1)], Vector3.UP, r, corta)
## Barra de seção quadrada entre dois pontos.
func barra(a: Vector3, z: Vector3, g: float, r := Rect2(0, 0, 1, 1)) -> void:
	var d := (z - a).normalized(); var s := d.cross(Vector3.UP if absf(d.y) < .9 else Vector3.RIGHT).normalized() * g; var t := s.cross(d).normalized() * g
	for k in [[s, t], [t, -s], [-s, -t], [-t, s]]: quadra([a + k[0] - k[1], z + k[0] - k[1], z + k[0] + k[1], a + k[0] + k[1]], k[0].normalized(), r)
func pronta(ossos := false) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = i
	if ossos: a[Mesh.ARRAY_BONES] = b; a[Mesh.ARRAY_WEIGHTS] = w
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
