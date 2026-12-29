class_name Serra extends Node3D
# O que está longe: silhuetas planas de morros e copas, sem detalhe, em três camadas ao redor da câmera.
const CAMADAS := [[63.0, 12.0, 7.0, Color(.575, .635, .575), .97, 11], [60.0, 8.0, 5.5, Color(.51, .575, .515), .91, 23], [57.0, 4.2, 4.5, Color(.435, .50, .44), .82, 37]]
var nos: Array = []
func _ready() -> void:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for c in CAMADAS:
		var R := RandomNumberGenerator.new(); R.seed = c[5]
		var ru := FastNoiseLite.new(); ru.seed = c[5]; ru.frequency = .9; ru.fractal_octaves = 3
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := 180
		var topo := []
		for i in n:
			var a := TAU * i / n
			var h: float = c[1] + ru.get_noise_2d(cos(a) * 3.2, sin(a) * 3.2) * c[2] * 1.7
			if i % 2 == 0: h += R.randf_range(.2, 1.1) * (1.0 if c[0] < 80.0 else .4)      # pontas de pinheiro
			topo.append(Vector3(cos(a) * c[0], h, sin(a) * c[0]))
		for i in n:
			var p: Vector3 = topo[i]; var q: Vector3 = topo[(i + 1) % n]
			var P := [p, q, Vector3(q.x, -14, q.z), p, Vector3(q.x, -14, q.z), Vector3(p.x, -14, p.z)]
			for v in P: s.set_color(c[3] if v.y > 1.0 else (c[3] as Color).lerp(Color(.64, .70, .62), .45)); s.add_vertex(v)
		var o := MeshInstance3D.new(); o.mesh = s.commit(); o.material_override = m; add_child(o); nos.append(o)
func segue(centro: Vector3) -> void:
	for o in nos: o.position = Vector3(centro.x, 0, centro.z)
