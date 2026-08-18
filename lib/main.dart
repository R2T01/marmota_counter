import 'package:flutter/material.dart';
import 'screens/1_cadastro_screen.dart';

void main() {
  runApp(const MarmotaApp());
}

class MarmotaApp extends StatelessWidget {
  const MarmotaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marmota! - Contador de pontos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const CadastroScreen(),
    );
  }
}