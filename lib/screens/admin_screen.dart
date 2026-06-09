import 'package:flutter/material.dart';
import '../theme.dart';
import '../database/database_helper.dart';
import '../models/sinal.dart';
import '../models/videoaula.dart';
import '../models/post_comunidade.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override State<AdminScreen> createState() => _State();
}

class _State extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  List<Sinal> _sinais = [];
  List<Videoaula> _aulas = [];
  List<PostComunidade> _posts = [];

  @override void initState() { super.initState(); _tab = TabController(length: 3, vsync: this); _load(); }
  @override void dispose() { _tab.dispose(); super.dispose(); }

  Future<void> _load() async {
    final s = await DatabaseHelper.instance.getAllSinais();
    final a = await DatabaseHelper.instance.getAllVideoaulas();
    final p = await DatabaseHelper.instance.getAllPosts();
    if (mounted) setState(() { _sinais = s; _aulas = a; _posts = p; });
  }

  // ===== SINAL FORM =====
  void _sinalForm([Sinal? s]) {
    final pCtrl = TextEditingController(text: s?.palavra ?? '');
    final dCtrl = TextEditingController(text: s?.descricao ?? '');
    final eCtrl = TextEditingController(text: s?.emoji ?? '');
    final catCtrl = TextEditingController(text: s?.categoria ?? '');
    final iCtrl = TextEditingController(text: s?.instrucao ?? '');
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s == null ? 'Novo Sinal' : 'Editar Sinal', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 14),
          _field(pCtrl, 'Palavra'),
          _field(dCtrl, 'Descrição'),
          _field(eCtrl, 'Emoji'),
          _field(catCtrl, 'Categoria'),
          _field(iCtrl, 'Instrução', maxLines: 3),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar'))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(
              onPressed: () async {
                final novo = Sinal(id: s?.id, palavra: pCtrl.text, descricao: dCtrl.text, emoji: eCtrl.text, categoria: catCtrl.text, instrucao: iCtrl.text, favorito: s?.favorito ?? false, criadoEm: s?.criadoEm ?? DateTime.now().toIso8601String());
                if (s == null) await DatabaseHelper.instance.insertSinal(novo);
                else await DatabaseHelper.instance.updateSinal(novo);
                if (mounted) { Navigator.pop(context); _load(); }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: Text(s == null ? 'Criar' : 'Salvar'),
            )),
          ]),
          const SizedBox(height: 20),
        ])),
      ),
    );
  }

  // ===== AULA FORM =====
  void _aulaForm([Videoaula? a]) {
    final tCtrl = TextEditingController(text: a?.titulo ?? '');
    final dCtrl = TextEditingController(text: a?.duracao ?? '');
    final nCtrl = TextEditingController(text: a?.nivel ?? '');
    final eCtrl = TextEditingController(text: a?.emoji ?? '');
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a == null ? 'Nova Aula' : 'Editar Aula', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 14),
          _field(tCtrl, 'Título'),
          _field(dCtrl, 'Duração (ex: 10 min)'),
          _field(nCtrl, 'Nível (Iniciante/Básico/Intermediário)'),
          _field(eCtrl, 'Emoji'),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar'))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(
              onPressed: () async {
                final nova = Videoaula(id: a?.id, titulo: tCtrl.text, duracao: dCtrl.text, nivel: nCtrl.text, emoji: eCtrl.text, criadoEm: a?.criadoEm ?? DateTime.now().toIso8601String());
                if (a == null) await DatabaseHelper.instance.insertVideoaula(nova);
                else await DatabaseHelper.instance.updateVideoaula(nova);
                if (mounted) { Navigator.pop(context); _load(); }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: Text(a == null ? 'Criar' : 'Salvar'),
            )),
          ]),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, {int maxLines = 1}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(controller: ctrl, maxLines: maxLines, decoration: InputDecoration(
      labelText: label, filled: true, fillColor: AppColors.background,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    )),
  );

  Future<void> _confirmDelete(String tipo, VoidCallback onConfirm) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: Text('Deletar $tipo?'),
      content: const Text('Esta ação não pode ser desfeita.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: AppColors.red), child: const Text('Deletar', style: TextStyle(color: Colors.white))),
      ],
    ));
    if (ok == true) onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ADMIN — CRUD'),
        backgroundColor: AppColors.primaryDark, foregroundColor: Colors.white,
        bottom: TabBar(controller: _tab, labelColor: Colors.white, unselectedLabelColor: Colors.white54,
          indicatorColor: Colors.white,
          tabs: const [Tab(text: 'Sinais'), Tab(text: 'Aulas'), Tab(text: 'Posts')]),
      ),
      body: TabBarView(controller: _tab, children: [
        // ===== SINAIS =====
        Scaffold(
          backgroundColor: AppColors.background,
          floatingActionButton: FloatingActionButton(onPressed: () => _sinalForm(), backgroundColor: AppColors.primary, foregroundColor: Colors.white, child: const Icon(Icons.add)),
          body: ListView.builder(padding: const EdgeInsets.all(12), itemCount: _sinais.length, itemBuilder: (_, i) {
            final s = _sinais[i];
            return Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)]),
              child: ListTile(
                leading: Text(s.emoji, style: const TextStyle(fontSize: 26)),
                title: Text(s.palavra, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(s.categoria, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.edit, color: AppColors.primary, size: 20), onPressed: () => _sinalForm(s)),
                  IconButton(icon: const Icon(Icons.delete, color: AppColors.red, size: 20), onPressed: () => _confirmDelete('sinal', () async { await DatabaseHelper.instance.deleteSinal(s.id!); _load(); })),
                ]),
              ),
            );
          }),
        ),
        // ===== AULAS =====
        Scaffold(
          backgroundColor: AppColors.background,
          floatingActionButton: FloatingActionButton(onPressed: () => _aulaForm(), backgroundColor: AppColors.primary, foregroundColor: Colors.white, child: const Icon(Icons.add)),
          body: ListView.builder(padding: const EdgeInsets.all(12), itemCount: _aulas.length, itemBuilder: (_, i) {
            final a = _aulas[i];
            return Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)]),
              child: ListTile(
                leading: Text(a.emoji, style: const TextStyle(fontSize: 26)),
                title: Text(a.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${a.nivel} · ${a.duracao}', style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.edit, color: AppColors.primary, size: 20), onPressed: () => _aulaForm(a)),
                  IconButton(icon: const Icon(Icons.delete, color: AppColors.red, size: 20), onPressed: () => _confirmDelete('aula', () async { await DatabaseHelper.instance.deleteVideoaula(a.id!); _load(); })),
                ]),
              ),
            );
          }),
        ),
        // ===== POSTS =====
        Scaffold(
          backgroundColor: AppColors.background,
          body: ListView.builder(padding: const EdgeInsets.all(12), itemCount: _posts.length, itemBuilder: (_, i) {
            final p = _posts[i];
            return Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)]),
              child: ListTile(
                leading: Text(p.avatar, style: const TextStyle(fontSize: 26)),
                title: Text(p.autor, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(p.conteudo, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                trailing: IconButton(icon: const Icon(Icons.delete, color: AppColors.red, size: 20), onPressed: () => _confirmDelete('post', () async { await DatabaseHelper.instance.deletePost(p.id!); _load(); })),
              ),
            );
          }),
        ),
      ]),
    );
  }
}
