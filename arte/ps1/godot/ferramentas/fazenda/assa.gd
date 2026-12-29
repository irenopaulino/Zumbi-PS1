extends SceneTree
# Grava a fazenda pronta em arte/fazenda. Uso: godot --headless --path . -s ferramentas/fazenda/assa.gd
func _initialize() -> void: var f = load("res://ferramentas/fazenda/monta.gd").new(); f.assa(); f.free(); quit()
