import 'package:flutter/material.dart';
import '../theme.dart';
import 'sinais_categoria_screen.dart';
import 'quiz_screen.dart';

class AprenderScreen extends StatelessWidget {
  const AprenderScreen({super.key});

  static const _cats = [
    {'nome': 'Animais', 'emoji': '🐾', 'cor': Color(0xFFFF8C42)},
    {'nome': 'Frutas',  'emoji': '🍎', 'cor': Color(0xFFE05C5C)},
    {'nome': 'Cores',   'emoji': '🎨', 'cor': Color(0xFF9B59B6)},
    {'nome': 'Números', 'emoji': '🔢', 'cor': Color(0xFF27AE60)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('APRENDER SINAIS ✨'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Escolha uma categoria! 👇', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 20),
          Expanded(child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 1.1),
            itemCount: _cats.length,
            itemBuilder: (ctx, i) {
              final c = _cats[i];
              return GestureDetector(
                onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => SinaisCategoriaScreen(
                  categoria: c['nome'] as String, cor: c['cor'] as Color, emoji: c['emoji'] as String))),
                child: Container(
                  decoration: BoxDecoration(color: c['cor'] as Color, borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: (c['cor'] as Color).withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))]),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(c['emoji'] as String, style: const TextStyle(fontSize: 40)),
                    const SizedBox(height: 8),
                    Text(c['nome'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 2),
                    const Text('4 sinais', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ]),
                ),
              );
            },
          )),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen())),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('⭐  QUIZ DIVERTIDO!  ⭐', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          )),
        ]),
      ),
    );
  }
}
