import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../models/jogador.dart';
import '1_cadastro_screen.dart';

class FimJogoScreen extends StatefulWidget {
  final List<Jogador> jogadores;

  const FimJogoScreen({super.key, required this.jogadores});

  @override
  State<FimJogoScreen> createState() => _FimJogoScreenState();
}

class _FimJogoScreenState extends State<FimJogoScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    // Configura o confete para durar apenas 2 segundos
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
    // Dispara o confete assim que a tela abre
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Widget _buildPodioItem(
    Jogador? jogador,
    String medalha,
    Color cor,
    double altura,
    String lugar,
  ) {
    if (jogador == null) return const SizedBox();
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(medalha, style: const TextStyle(fontSize: 24)),
        Text(
          jogador.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        Text('${jogador.pontuacaoTotal} pts', style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        Container(
          width: 65,
          height: altura,
          decoration: BoxDecoration(
            color: cor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Center(
            child: Text(
              lugar,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalRodadas = widget.jogadores.isNotEmpty
        ? widget.jogadores.first.pontuacoesPorRodada.length
        : 0;

    final ouro = widget.jogadores.isNotEmpty ? widget.jogadores[0] : null;
    final prata = widget.jogadores.length > 1 ? widget.jogadores[1] : null;
    final bronze = widget.jogadores.length > 2 ? widget.jogadores[2] : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🏆 Resultado Final'),
        centerTitle: true,
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  SizedBox(
                    height: 220,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildPodioItem(prata, '🥈', Colors.grey, 70, '2º'),
                        const SizedBox(width: 8),
                        _buildPodioItem(ouro, '🥇', Colors.amber, 100, '1º'),
                        const SizedBox(width: 8),
                        _buildPodioItem(bronze, '🥉', Colors.brown, 50, '3º'),
                      ],
                    ),
                  ),
                  const Divider(height: 30),
                  const Text(
                    'Histórico Completo por Rodada',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: [
                            const DataColumn(
                              label: Text('Pos.', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            const DataColumn(
                              label: Text('Jogador', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            const DataColumn(
                              label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            ...List.generate(
                              totalRodadas,
                              (index) => DataColumn(label: Text('R${index + 1}')),
                            ),
                          ],
                          rows: widget.jogadores.asMap().entries.map((entry) {
                            int pos = entry.key + 1;
                            Jogador j = entry.value;

                            return DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    '$posº',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    j.nome,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${j.pontuacaoTotal}',
                                    style: const TextStyle(
                                      color: Colors.blueGrey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                ...j.pontuacoesPorRodada.map((p) => DataCell(Text('$p'))),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CadastroScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Novo Jogo', style: TextStyle(fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Efeito de Confete estourando no topo da tela
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            numberOfParticles: 30,
            gravity: 0.2,
          ),
        ],
      ),
    );
  }
}