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
  late List<Jogador> _jogadoresAtuais;

  @override
  void initState() {
    super.initState();
    _jogadoresAtuais = widget.jogadores;
    _inicializarControllers();
  }

  void _inicializarControllers() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();

    for (int i = 0; i < _jogadoresAtuais.length; i++) {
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

  // --- LÓGICA DE ADICIONAR NOVO JOGADOR ---
  void _adicionarNovoJogador(String nome) {
    if (nome.trim().isEmpty) return;

    final novoJogador = Jogador(nome: nome.trim());

    if (widget.rodadaAtual > 1 && _jogadoresAtuais.isNotEmpty) {
      int somaPontosTotais = _jogadoresAtuais.fold(
        0,
        (soma, j) => soma + j.pontuacaoTotal,
      );
      int mediaAcumulada = (somaPontosTotais / _jogadoresAtuais.length).round();

      novoJogador.adicionarPontuacao(mediaAcumulada);
    }

    setState(() {
      _jogadoresAtuais.add(novoJogador);
      _inicializarControllers();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${novoJogador.nome} adicionado com ${novoJogador.pontuacaoTotal} pts na R${widget.rodadaAtual - 1}!',
        ),
      ),
    );
  }

  void _exibirDialogoNovoJogador() {
    final nomeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Adicionar Jogador'),
          content: TextField(
            controller: nomeController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nome do jogador',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                _adicionarNovoJogador(nomeController.text);
                Navigator.pop(context);
              },
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );
  }

  // --- LÓGICA DE REMOVER JOGADOR ---
  void _exibirDialogoRemoverJogador() {
    if (_jogadoresAtuais.length <= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O jogo precisa ter pelo menos 2 jogadores!'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remover Jogador'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _jogadoresAtuais.length,
              itemBuilder: (context, index) {
                final jogador = _jogadoresAtuais[index];
                return ListTile(
                  title: Text(jogador.nome),
                  trailing: const Icon(Icons.delete_outline, color: Colors.red),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmarRemocao(index);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
          ],
        );
      },
    );
  }

  void _confirmarRemocao(int index) {
    final jogadorRemovido = _jogadoresAtuais[index];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text('Deseja remover ${jogadorRemovido.nome} da partida?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                _jogadoresAtuais.removeAt(index);
                _inicializarControllers();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${jogadorRemovido.nome} foi removido.'),
                ),
              );
            },
            child: const Text('Remover', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmarPontuacoes() {
    for (int i = 0; i < _jogadoresAtuais.length; i++) {
      if (_controllers[i]!.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preencha a pontuação de todos os jogadores!'),
          ),
        );
        return;
      }
    }

    List<Jogador> copiaOrdenada = List.from(_jogadoresAtuais);
    copiaOrdenada.sort((a, b) => a.pontuacaoTotal.compareTo(b.pontuacaoTotal));
    for (int i = 0; i < copiaOrdenada.length; i++) {
      copiaOrdenada[i].posicaoAnterior = i + 1;
    }

    for (int i = 0; i < _jogadoresAtuais.length; i++) {
      int pontos = int.tryParse(_controllers[i]!.text.trim()) ?? 0;
      _jogadoresAtuais[i].adicionarPontuacao(pontos);
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PlacarScreen(
          jogadores: _jogadoresAtuais,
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
        actions: [
          // Botão de opções com ícone de pessoa e engrenagem
          PopupMenuButton<String>(
            icon: const Icon(Icons.manage_accounts),
            tooltip: 'Opções de Jogadores',
            onSelected: (value) {
              if (value == 'adicionar') {
                _exibirDialogoNovoJogador();
              } else if (value == 'remover') {
                _exibirDialogoRemoverJogador();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'adicionar',
                child: Row(
                  children: [
                    Icon(Icons.person_add, color: Colors.blueGrey),
                    SizedBox(width: 12),
                    Text('Adicionar jogador'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'remover',
                child: Row(
                  children: [
                    Icon(Icons.person_remove, color: Colors.redAccent),
                    SizedBox(width: 12),
                    Text('Remover jogador'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: _jogadoresAtuais.length,
                  itemBuilder: (context, index) {
                    final jogador = _jogadoresAtuais[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    jogador.nome,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (jogador.pontuacaoTotal > 0)
                                    Text(
                                      'Acumulado: ${jogador.pontuacaoTotal} pts',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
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