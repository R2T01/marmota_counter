import 'package:flutter/material.dart';
import '../models/jogador.dart';
import '3_placar_screen.dart';

class RodadaScreen extends StatefulWidget {
  final List<Jogador> jogadores;
  final int rodadaAtual;

  const RodadaScreen({
    super.key,
    required this.jogadores,
    required this.rodadaAtual,
  });

  @override
  State<RodadaScreen> createState() => _RodadaScreenState();
}

class _RodadaScreenState extends State<RodadaScreen> {
  final Map<int, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < widget.jogadores.length; i++) {
      _controllers[i] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _confirmarPontuacoes() {
    for (int i = 0; i < widget.jogadores.length; i++) {
      if (_controllers[i]!.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preencha a pontuação de todos os jogadores!'),
          ),
        );
        return;
      }
    }

    List<Jogador> copiaOrdenada = List.from(widget.jogadores);
    copiaOrdenada.sort((a, b) => a.pontuacaoTotal.compareTo(b.pontuacaoTotal));
    for (int i = 0; i < copiaOrdenada.length; i++) {
      copiaOrdenada[i].posicaoAnterior = i + 1;
    }

    for (int i = 0; i < widget.jogadores.length; i++) {
      int pontos = int.tryParse(_controllers[i]!.text.trim()) ?? 0;
      widget.jogadores[i].adicionarPontuacao(pontos);
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PlacarScreen(
          jogadores: widget.jogadores,
          rodadaAtual: widget.rodadaAtual,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pontos da Rodada ${widget.rodadaAtual}'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: widget.jogadores.length,
                  itemBuilder: (context, index) {
                    final jogador = widget.jogadores[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                jogador.nome,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: TextField(
                                controller: _controllers[index],
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Pontos',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _confirmarPontuacoes,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Ver Placar Acumulado',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}