import 'package:flutter/material.dart';
import '../theme.dart';
import '../database/database_helper.dart';
import '../models/videoaula.dart';
import '../models/progresso.dart';

class VideoaulasScreen extends StatefulWidget {
  const VideoaulasScreen({super.key});
  @override State<VideoaulasScreen> createState() => _State();
}

class _State extends State<VideoaulasScreen> {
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

  Future<void> _marcar(Videoaula a) async {
    if (a.bloqueada) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🔒 Complete as aulas anteriores primeiro!'), backgroundColor: Colors.orange));
      return;
    }
    await DatabaseHelper.instance.marcarConcluida(a.id!, !a.concluida);
    _load();
  }

  Color _nivelColor(String n) => n == 'Iniciante' ? const Color(0xFF27AE60) : n == 'Básico' ? const Color(0xFF2980B9) : const Color(0xFF8E44AD);

  @override
  Widget build(BuildContext context) {
    final pct = _prog?.percentual ?? 0;
    final done = _prog?.aulasConcluidas ?? 0;
    final total = _prog?.totalAulas ?? 8;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('VIDEOAULAS'),
          Text('$done de $total aulas concluídas', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Colors.white70)),
        ]),
        backgroundColor: AppColors.primary, foregroundColor: Colors.white,
      ),
      backgroundColor: AppColors.background,
      body: Column(children: [
        Container(margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)]),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Progresso Geral', style: TextStyle(fontWeight: FontWeight.w600)),
              Text('$pct%', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(
              value: pct / 100, minHeight: 8,
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            )),
          ]),
        ),
        SizedBox(height: 40, child: ListView.builder(
          scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _filtros.length,
          itemBuilder: (_, i) {
            final f = _filtros[i];
            final sel = f == _filtro;
            return GestureDetector(
              onTap: () => setState(() => _filtro = f),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: sel ? AppColors.primary : Colors.grey.shade300),
                ),
                child: Text(f, style: TextStyle(color: sel ? Colors.white : AppColors.textGrey, fontWeight: sel ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
              ),
            );
          },
        )),
        const SizedBox(height: 12),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _filtradas.length,
          itemBuilder: (_, i) {
            final a = _filtradas[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: a.bloqueada ? Colors.grey.shade100 : Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(width: 44, height: 44, decoration: BoxDecoration(
                  color: a.bloqueada ? Colors.grey.shade200 : AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10)),
                  child: Center(child: Text(a.bloqueada ? '🔒' : a.emoji, style: const TextStyle(fontSize: 22)))),
                title: Text(a.titulo, style: TextStyle(fontWeight: FontWeight.bold, color: a.bloqueada ? AppColors.textGrey : AppColors.textDark)),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.access_time, size: 12, color: AppColors.textGrey),
                    const SizedBox(width: 4),
                    Text(a.duracao, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                    const SizedBox(width: 8),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: _nivelColor(a.nivel).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                      child: Text(a.nivel, style: TextStyle(fontSize: 11, color: _nivelColor(a.nivel), fontWeight: FontWeight.bold))),
                  ]),
                  if (a.estrelas > 0) Row(children: List.generate(5, (j) => Icon(
                    j < a.estrelas ? Icons.star : Icons.star_border, size: 14, color: Colors.amber))),
                ]),
                trailing: GestureDetector(
                  onTap: () => _marcar(a),
                  child: Container(width: 36, height: 36, decoration: BoxDecoration(
                    color: a.bloqueada ? Colors.grey.shade300 : (a.concluida ? AppColors.success : AppColors.primary),
                    shape: BoxShape.circle),
                    child: Icon(a.bloqueada ? Icons.lock : (a.concluida ? Icons.check : Icons.play_arrow), color: Colors.white, size: 18)),
                ),
              ),
            );
          },
        )),
      ]),
    );
  }
}
