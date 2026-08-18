class Jogador {
  final String nome;
  final List<int> pontuacoesPorRodada = [];
  int posicaoAnterior = 0;

  Jogador({required this.nome});

  int get pontuacaoTotal =>
      pontuacoesPorRodada.fold(0, (soma, atual) => soma + atual);

  void adicionarPontuacao(int pontos) {
    pontuacoesPorRodada.add(pontos);
  }
}