cat > "/home/claude/hands_connect/lib/screens/videoaulas_screen.dart" << 'DARTEOF'
import 'package:flutter/material.dart';
import '../theme.dart';
import '../database/database_helper.dart';
import '../models/videoaula.dart';
import '../models/progresso.dart';

class VideoaulasScreen extends StatefulWidget {
  const VideoaulasScreen({super.key});
  @override State<VideoaulasScreen> createState() => _S();
}
class _S extends State<VideoaulasScreen> {
  List<Videoaula> _aulas = [];
  Progresso? _prog;
  String _filtro = 'Todos';
  final _filtros = ['Todos', 'Iniciante', 'Básico', 'Intermediário'];

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final a = await DatabaseHelper.instance.getAllVideoaulas();
    final p = await DatabaseHelper.instance.getProgresso();
    if (mounted) setState(() { _aulas = a; _prog = p; });
  }

  List<Videoaula> get _filtradas => _filtro == 'Todos' ? _aulas : _aulas.where((a) => a.nivel == _filtro).toList();

  Color _nivelCor(String n) => n == 'Iniciante' ? const Color(0xFF27AE60) : n == 'Básico' ? const Color(0xFF2980B9) : const Color(0xFF8E44AD);

  Future<void> _marcar(Videoaula a) async {
    if (a.bloqueada) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🔒 Complete as aulas anteriores primeiro!'), backgroundColor: Colors.orange)); return; }
    await DatabaseHelper.instance.marcarConcluida(a.id!, !a.concluida);
    _load();
  }

  @override Widget build(BuildContext context) {
    final pct = _prog?.percentual ?? 0;
    final done = _prog?.aulasConcluidas ?? 0;
    final total = _prog?.totalAulas ?? 8;
    return Scaffold(
      appBar: AppBar(title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('VIDEOAULAS'),
        Text('$done de $total aulas concluídas', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Colors.white70)),
      ])),
      backgroundColor: AppColors.background,
      body: Column(children: [
        // Progresso
        Container(margin: const EdgeInsets.all(14), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)]),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Progresso Geral', style: TextStyle(fontWeight: FontWeight.w600)), Text('$pct%', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))]),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: pct / 100, minHeight: 8, backgroundColor: AppColors.background, valueColor: const AlwaysStoppedAnimation(AppColors.primary))),
          ]),
        ),
        // Abas
        SizedBox(height: 42, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 14), itemCount: _filtros.length, itemBuilder: (_, i) {
          final f = _filtros[i]; final sel = f == _filtro;
          return GestureDetector(onTap: () => setState(() => _filtro = f), child: Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: sel ? AppColors.primary : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.primary : Colors.grey.shade300)),
            child: Text(f, style: TextStyle(color: sel ? Colors.white : AppColors.textGrey, fontWeight: sel ? FontWeight.bold : FontWeight.normal, fontSize: 13))));
        })),
        const SizedBox(height: 8),
        // Lista
        Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 14), itemCount: _filtradas.length, itemBuilder: (_, i) {
          final a = _filtradas[i];
          return Container(margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(color: a.bloqueada ? Colors.grey.shade100 : Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
            child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
              Container(width: 52, height: 52, decoration: BoxDecoration(color: a.bloqueada ? Colors.grey.shade200 : AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text(a.bloqueada ? '🔒' : a.emoji, style: const TextStyle(fontSize: 24)))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a.titulo, style: TextStyle(fontWeight: FontWeight.bold, color: a.bloqueada ? AppColors.textGrey : AppColors.textDark, fontSize: 14)),
                const SizedBox(height: 3),
                Text(a.descricao, style: const TextStyle(color: AppColors.textGrey, fontSize: 11), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 5),
                Row(children: [
                  const Icon(Icons.access_time, size: 12, color: AppColors.textGrey), const SizedBox(width: 3),
                  Text(a.duracao, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)), const SizedBox(width: 8),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: _nivelCor(a.nivel).withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                    child: Text(a.nivel, style: TextStyle(fontSize: 10, color: _nivelCor(a.nivel), fontWeight: FontWeight.bold))),
                ]),
                if (a.estrelas > 0) Row(children: List.generate(5, (j) => Icon(j < a.estrelas ? Icons.star : Icons.star_border, size: 13, color: Colors.amber))),
              ])),
              const SizedBox(width: 10),
              GestureDetector(onTap: () => _marcar(a), child: Container(width: 38, height: 38, decoration: BoxDecoration(color: a.bloqueada ? Colors.grey.shade300 : (a.concluida ? AppColors.success : AppColors.primary), shape: BoxShape.circle),
                child: Icon(a.bloqueada ? Icons.lock : (a.concluida ? Icons.check : Icons.play_arrow), color: Colors.white, size: 18))),
            ])),
          );
        })),
      ]),
    );
  }
}
