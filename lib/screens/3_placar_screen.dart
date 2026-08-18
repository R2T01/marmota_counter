import 'package:flutter/material.dart';
import '../models/jogador.dart';
import '2_rodada_screen.dart';
import '4_fim_jogo_screen.dart';

class PlacarScreen extends StatefulWidget {
  final List<Jogador> jogadores;
  final int rodadaAtual;

  const PlacarScreen({
    super.key,
    required this.jogadores,
    required this.rodadaAtual,
  });

  @override
  State<PlacarScreen> createState() => _PlacarScreenState();
}

class _PlacarScreenState extends State<PlacarScreen> {
  late List<Jogador> _jogadoresOrdenados;

  @override
  void initState() {
    super.initState();
    _jogadoresOrdenados = List.from(widget.jogadores);
    _jogadoresOrdenados.sort((a, b) => a.pontuacaoTotal.compareTo(b.pontuacaoTotal));
  }

  Widget _buildIndicadorPosicao(Jogador jogador, int posicaoAtual) {
    int variacao = jogador.posicaoAnterior - posicaoAtual;

    if (variacao > 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.arrow_upward, color: Colors.green, size: 12),
          Text(
            '+$variacao',
            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ],
      );
    } else if (variacao < 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.arrow_downward, color: Colors.red, size: 12),
          Text(
            '-${variacao.abs()}',
            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ],
      );
    } else {
      return const Text(
        '=',
        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Placar - Pós Rodada ${widget.rodadaAtual}'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: _jogadoresOrdenados.length,
                  itemBuilder: (context, index) {
                    final jogador = _jogadoresOrdenados[index];
                    final posicaoAtual = index + 1;

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.blueGrey,
                              foregroundColor: Colors.white,
                              child: Text('$posicaoAtualº'),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    jogador.nome,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Última rodada: +${jogador.pontuacoesPorRodada.last} pts',
                                    style: TextStyle(color: Colors.grey[700], fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${jogador.pontuacaoTotal} pts',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                _buildIndicadorPosicao(jogador, posicaoAtual),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FimJogoScreen(
                              jogadores: _jogadoresOrdenados,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blueGrey,
                        side: const BorderSide(color: Colors.blueGrey),
                      ),
                      child: const Text('Finalizar Jogo'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RodadaScreen(
                              jogadores: widget.jogadores,
                              rodadaAtual: widget.rodadaAtual + 1,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Próxima Rodada'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}