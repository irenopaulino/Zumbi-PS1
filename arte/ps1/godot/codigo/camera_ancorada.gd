extends RefCounted
var yaw := 0.0
var referencia := 0.0
var comando := Vector2.ZERO
var restante := 0.0
var preparo := 0.0
var azimute := 0.0

func movimento(entrada: Vector2, dt: float) -> Vector2:
	restante = maxf(0, restante-dt)
	if entrada.length() < .15:
		comando = Vector2.ZERO
		return Vector2.ZERO
	# Cortes consecutivos nunca sobrescrevem o eixo de um gesto contínuo.
	# Mesmo na janela de graça, o jogador pode inverter o próprio comando.
	if comando.is_zero_approx() or (restante <= 0 and absf(comando.angle_to(entrada)) >= PI/4):
		referencia = yaw
		comando = entrada.normalized()
	return entrada.rotated(-referencia)

func atualizar(h: Dictionary,dt: float) -> void:
	# O tempo para firmar a arma permanece independente da lente.
	preparo=move_toward(preparo,1.0 if h.mirar else 0.0,dt/.13)
