extends RefCounted
## As dicas de quem joga pela primeira vez, na fase 1. {acao} vira a tecla ou o botão da pessoa.
## Cada linha do texto é uma linha do cartão.
## "segundos" é o máximo que cada uma fica na tela: várias somem antes, quando a pessoa faz o que pedem.

enum Dica { CORTE, FUJA, REFACA, RECARREGUE, DIRETOR, EQUIPE, ROTEIRO, PEGUE, LEVE, ROUPA, MONTE, PROXIMO, PRODUZA }

## A única fase que mostra dicas.
const FASE: int = 1

## Os objetos de PRODUZA e de MONTE: o bolo e a TV do tempo.
const O_QUE_SE_PRODUZ: int = 202
const O_QUE_SE_MONTA: int = 6

const TODAS: Dictionary[int, Dictionary] = {
	Dica.CORTE: { "titulo": "CORTE PARA O PRÓXIMO PROGRAMA!", "segundos": INF,
			"texto": "Alguém precisa ir à mesa do diretor e apertar {usar}.\nSe demorar, vem a tela preta, e a audiência cai." },
	Dica.FUJA: { "titulo": "FUJA DO QUADRO VERMELHO!", "segundos": 7.0,
			"texto": "Aparecer custa audiência. Se ficar, segure {usar}." },
	Dica.REFACA: { "titulo": "O BOLO SOME DEPOIS DE APARECER", "segundos": 8.0,
			"texto": "Faça outro antes de a câmera voltar.\nDá para já deixar um pronto!" },
	Dica.RECARREGUE: { "titulo": "O OBJETO COM \"!\" PAROU DE VALER", "segundos": 8.0,
			"texto": "Leve à oficina, segure {usar} e solte no verde." },
	Dica.DIRETOR: { "titulo": "VOCÊ É O DIRETOR DESTE BLOCO", "segundos": 7.0,
			"texto": "Só você vê o roteiro. Diga o que vai em cada marca!" },
	Dica.EQUIPE: { "titulo": "SÓ O DIRETOR SABE O QUE MONTAR", "segundos": 7.0,
			"texto": "Pergunte o que vai em cada marca. Aponte com {sinalizar}." },
	Dica.ROTEIRO: { "titulo": "SIGA OS ÍCONES DO PAINEL", "segundos": 7.0,
			"texto": "O número é a marca do palco. O último ícone é a roupa." },
	Dica.PEGUE: { "titulo": "PEGUE UM OBJETO NO DEPÓSITO", "segundos": 10.0,
			"texto": "Em cima, à direita. Chegue perto e aperte {pegar_ou_soltar}." },
	Dica.LEVE: { "titulo": "LEVE AO PALCO", "segundos": 12.0,
			"texto": "Aperte {pegar_ou_soltar} na marca certa para soltar.\nNa cozinha, o móvel vai antes do objeto." },
	Dica.ROUPA: { "titulo": "O PRÓXIMO PROGRAMA PEDE OUTRA ROUPA", "segundos": 9.0,
			"texto": "Quando este acabar, segure {usar} no camarim." },
	Dica.MONTE: { "titulo": "MONTE A TV DO TEMPO NA OFICINA", "segundos": INF,
			"texto": "Pegue a tela e os pés nas caixas e leve à bancada.\nDepois, de mãos vazias, segure {usar} ali." },
	Dica.PRODUZA: { "titulo": "O BOLO NÃO VEM PRONTO: FAÇA UM", "segundos": INF,
			"texto": "Leve farinha e ovos à batedeira, com {pegar_ou_soltar}.\nDepois, leve a massa ao forno, e o bolo ao palco." },
	Dica.PROXIMO: { "titulo": "JÁ MONTE O PRÓXIMO PROGRAMA", "segundos": 7.0,
			"texto": "Ele entra no ar no outro estúdio depois deste." },
}
