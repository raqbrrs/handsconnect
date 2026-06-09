import 'package:flutter/material.dart';
import 'dart:math';
import '../theme.dart';
import '../database/database_helper.dart';
import '../models/sinal.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override State<QuizScreen> createState() => _State();
}

class _State extends State<QuizScreen> {
  List<Sinal> _sinais = [];
  int _idx = 0, _acertos = 0;
  String? _resp;
  bool _respondeu = false;
  List<String> _opcoes = [];
  bool _fim = false;

  @override void initState() { super.initState(); _init(); }

  Future<void> _init() async {
    final all = await DatabaseHelper.instance.getAllSinais();
    all.shuffle();
    if (mounted) { setState(() => _sinais = all.take(8).toList()); _proxPergunta(); }
  }

  void _proxPergunta() {
    if (_idx >= _sinais.length) { setState(() => _fim = true); return; }
    final atual = _sinais[_idx];
    final erradas = _sinais.where((s) => s.id != atual.id).toList()..shuffle();
    final ops = [atual.palavra, ...erradas.take(3).map((s) => s.palavra)]..shuffle();
    setState(() { _opcoes = ops; _resp = null; _respondeu = false; });
  }

  void _responder(String escolha) {
    if (_respondeu) return;
    setState(() { _resp = escolha; _respondeu = true; if (escolha == _sinais[_idx].palavra) _acertos++; });
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) { setState(() => _idx++); _proxPergunta(); }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sinais.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('QUIZ DIVERTIDO ⭐'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      backgroundColor: AppColors.background,
      body: _fim ? _buildFim() : _buildQuiz(),
    );
  }

  Widget _buildQuiz() {
    if (_idx >= _sinais.length) return const SizedBox();
    final s = _sinais[_idx];
    return Padding(padding: const EdgeInsets.all(20), child: Column(children: [
      LinearProgressIndicator(value: _idx / _sinais.length, backgroundColor: Colors.white, valueColor: const AlwaysStoppedAnimation(AppColors.primary), minHeight: 8),
      const SizedBox(height: 8),
      Text('${_idx + 1} / ${_sinais.length}', style: const TextStyle(color: AppColors.textGrey)),
      const SizedBox(height: 24),
      Container(width: double.infinity, padding: const EdgeInsets.all(30), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 12)]),
        child: Column(children: [
          Text(s.emoji, style: const TextStyle(fontSize: 70)),
          const SizedBox(height: 16),
          const Text('Qual é este sinal?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 6),
          Text(s.descricao, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
        ]),
      ),
      const SizedBox(height: 24),
      ...(_opcoes.map((op) {
        Color bg = Colors.white; Color border = Colors.grey.shade300; Color txt = AppColors.textDark;
        if (_respondeu) {
          if (op == s.palavra) { bg = AppColors.success.withOpacity(0.15); border = AppColors.success; txt = AppColors.success; }
          else if (op == _resp) { bg = AppColors.red.withOpacity(0.1); border = AppColors.red; txt = AppColors.red; }
        }
        return GestureDetector(
          onTap: () => _responder(op),
          child: Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border, width: 2),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)]),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(op, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: txt)),
              if (_respondeu && op == s.palavra) ...[const SizedBox(width: 8), Icon(Icons.check_circle, color: AppColors.success, size: 20)],
              if (_respondeu && op == _resp && op != s.palavra) ...[const SizedBox(width: 8), Icon(Icons.cancel, color: AppColors.red, size: 20)],
            ]),
          ),
        );
      })),
    ]));
  }

  Widget _buildFim() {
    final pct = (_acertos / _sinais.length * 100).round();
    return Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(pct >= 70 ? '🏆' : pct >= 50 ? '👍' : '💪', style: const TextStyle(fontSize: 80)),
      const SizedBox(height: 20),
      const Text('Quiz Concluído!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textDark)),
      const SizedBox(height: 12),
      Text('$_acertos de ${_sinais.length} corretas', style: const TextStyle(fontSize: 18, color: AppColors.textGrey)),
      const SizedBox(height: 8),
      Text('$pct%', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.primary)),
      const SizedBox(height: 30),
      SizedBox(width: double.infinity, child: ElevatedButton(
        onPressed: () { setState(() { _idx = 0; _acertos = 0; _fim = false; }); _init(); },
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        child: const Text('Jogar Novamente', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      )),
      const SizedBox(height: 12),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Voltar', style: TextStyle(color: AppColors.textGrey))),
    ])));
  }
}
