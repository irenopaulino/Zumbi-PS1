extends SceneTree
# O ajuste para aparelho fraco: desce só quando precisa, e volta atrás quando não adianta.
var falhas := 0
func verifica(ok: bool, n: String) -> void:
	if ok: print("PASS ", n)
	else: falhas += 1; push_error(n)
func roda(P, custo: Callable, quadros: int) -> int:
	P.degrau = 0; P.conta_quadros = 0; P.soma_tempo = 0.0; P.media_antes = 0.0; P.parou = false
	for i in quadros: P.mede_ritmo(custo.call(P.degrau))
	return P.degrau
func _initialize() -> void: ex()
func ex() -> void:
	var P = load("res://Principal.tscn").instantiate(); root.add_child(P); root.size = Vector2i(1280, 720); P.teste = true; await process_frame
	P.mundo.mudo = true; P.inicio(true); P.teste_ritmo = true; P.set_process(false); P.mundo.set_physics_process(false); await process_frame
	verifica(roda(P, func(_d): return 1.0 / 60, 3000) == 0, "aparelho bom fica na definição cheia")
	verifica(roda(P, func(d): return [.040, .034, .026, .022][d], 3000) == 3, "aparelho fraco desce até segurar")
	verifica(roda(P, func(d): return [.030, .022, .02, .02][d], 3000) == 1, "desce só o que precisa")
	verifica(roda(P, func(_d): return 1.0 / 30, 3000) == 0 and P.parou, "se descer não ajuda, volta e para")
	verifica(roda(P, func(d): return [.30, .25, .20, .16][d], 3000) == 3, "aparelho muito lento também desce")
	verifica(roda(P, func(_d): return .7, 600) == 0, "tranco de carregar não conta")
	P.degrau = 1; P.tamanho(); verifica(P.fator == 2, "degrau baixo mantém o jogo na metade da folha"); P.degrau = 0; P.tamanho()
	print("falhas ", falhas); quit(1 if falhas else 0)
