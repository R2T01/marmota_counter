import 'package:flutter/material.dart';
import '../models/jogador.dart';
import '2_rodada_screen.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final TextEditingController _nomeController = TextEditingController();
  final List<Jogador> _jogadores = [];

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  void _adicionarJogador() {
    final nome = _nomeController.text.trim();
    if (nome.isNotEmpty) {
      setState(() {
        _jogadores.add(Jogador(nome: nome));
        _nomeController.clear();
      });
    }
  }

  void _iniciarJogo() {
    if (_jogadores.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione pelo menos 2 jogadores!')),
      );
      return;
    }

    for (int i = 0; i < _jogadores.length; i++) {
      _jogadores[i].posicaoAnterior = i + 1;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => RodadaScreen(
          jogadores: _jogadores,
          rodadaAtual: 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marmota - Jogadores'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome do jogador',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _adicionarJogador(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _adicionarJogador,
                    child: const Text('Adicionar'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: _jogadores.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: CircleAvatar(child: Text('${index + 1}')),
                      title: Text(_jogadores[index].nome),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.blueGrey),
                        onPressed: () {
                          setState(() {
                            _jogadores.removeAt(index);
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _iniciarJogo,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Iniciar Jogo', style: TextStyle(fontSize: 18)),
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
    );
  }
}