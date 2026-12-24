extends "res://testes/caso_de_teste.gd"
## O ritmo do chefão, com uma equipe simulada de 1 a 4 pessoas que joga sem errar.

const EquipeDoChefao: GDScript = preload("res://testes/equipe_do_chefao.gd")
const SORTEIOS: int = 8


func teste_o_chefao_tem_ritmo_com_1_a_4() -> void:
	for jogadores: int in range(1, 5):
		var equipe: EquipeDoChefao = EquipeDoChefao.new(jogadores)
		for semente: int in SORTEIOS:
			equipe.jogar(semente)
		var a_tempo: int = equipe.servidos_a_tempo.filter(func(sim: bool) -> bool: return sim).size()
		var parte: float = float(a_tempo) / maxf(equipe.servidos_a_tempo.size(), 1.0)
		equipe.folgas.sort()
		equipe.esperas_no_ar.sort()
		equipe.sobras_da_montagem.sort()
		var folga: float = equipe.folgas[equipe.folgas.size() / 2] if not equipe.folgas.is_empty() else INF
		var espera: float = equipe.esperas_no_ar[equipe.esperas_no_ar.size() / 2]
		var montagem: float = equipe.sobras_da_montagem[equipe.sobras_da_montagem.size() / 2]
		var qual: String = "chefão com %d" % jogadores
		print("  %s: %d%% dos %d pedidos servidos antes da câmera, folga de %.0f s, maior espera de %.0f s (pior %.0f s), móveis prontos %+.0f s antes, %d quebras por partida, %.0f s quebrada" % [
				qual, roundi(100 * parte), equipe.servidos_a_tempo.size() / SORTEIOS, folga, espera, equipe.esperas_no_ar.max(), montagem,
				roundi(equipe.quebras.reduce(func(a: int, b: int) -> int: return a + b, 0) / float(SORTEIOS)),
				equipe.segundos_quebrada.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / SORTEIOS])
		verificar(parte >= 0.7, "%s: quase sempre dá tempo" % qual)
		verificar(parte <= 0.98 or folga < 15.0, "%s: mas chega perto da câmera" % qual)
		verificar(montagem >= 0.0, "%s: os móveis ficam prontos antes de entrar no ar" % qual)
		# Como nas outras fases. A equipe simulada não adianta café nem corre atrás do cachorro, e com
		# 4 pessoas há mais gente que marcas: alguém sempre espera um pouco.
		verificar(espera < 22.0, "%s: ninguém fica parado muito tempo" % qual)
