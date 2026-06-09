import 'package:flutter/material.dart';
import '../theme.dart';
import '../database/database_helper.dart';
import '../models/post_comunidade.dart';

class ComunidadeScreen extends StatefulWidget {
  const ComunidadeScreen({super.key});
  @override State<ComunidadeScreen> createState() => _State();
}

class _State extends State<ComunidadeScreen> {
  List<PostComunidade> _posts = [];

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await DatabaseHelper.instance.getAllPosts();
    if (mounted) setState(() => _posts = p);
  }

  void _novoPost() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Nova Publicação', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 16),
          TextField(controller: ctrl, maxLines: 4, decoration: InputDecoration(
            hintText: 'Compartilhe sua experiência com Libras...',
            filled: true, fillColor: AppColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          )),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              final post = PostComunidade(autor: 'Você', avatar: '😊', conteudo: ctrl.text.trim(), tempo: 'Agora', criadoEm: DateTime.now().toIso8601String());
              await DatabaseHelper.instance.insertPost(post);
              if (mounted) { Navigator.pop(context); _load(); }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Publicar', style: TextStyle(fontWeight: FontWeight.bold)),
          )),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Future<void> _curtir(PostComunidade p) async {
    await DatabaseHelper.instance.curtirPost(p.id!, p.curtidas + 1);
    _load();
  }

  Future<void> _deletar(PostComunidade p) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Deletar post?'),
      content: const Text('Esta ação não pode ser desfeita.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: AppColors.red), child: const Text('Deletar', style: TextStyle(color: Colors.white)))],
    ));
    if (ok == true) { await DatabaseHelper.instance.deletePost(p.id!); _load(); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('COMUNIDADE'),
          Text('Aprenda junto com outros usuários', style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Colors.white70)),
        ]),
        backgroundColor: AppColors.primary, foregroundColor: Colors.white,
      ),
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(onPressed: _novoPost,
        backgroundColor: AppColors.primary, foregroundColor: Colors.white,
        child: const Icon(Icons.add)),
      body: _posts.isEmpty ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _posts.length,
          itemBuilder: (_, i) {
            final p = _posts[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
                    child: Center(child: Text(p.avatar, style: const TextStyle(fontSize: 22)))),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.autor, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(p.tempo, style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
                  ])),
                  PopupMenuButton<String>(onSelected: (v) { if (v == 'del') _deletar(p); },
                    itemBuilder: (_) => [const PopupMenuItem(value: 'del', child: Row(children: [Icon(Icons.delete, color: AppColors.red, size: 18), SizedBox(width: 8), Text('Deletar')]))]),
                ]),
                const SizedBox(height: 12),
                Text(p.conteudo, style: const TextStyle(fontSize: 14, color: AppColors.textDark)),
                const SizedBox(height: 12),
                Row(children: [
                  GestureDetector(onTap: () => _curtir(p), child: Row(children: [
                    const Icon(Icons.favorite_border, size: 18, color: AppColors.textGrey),
                    const SizedBox(width: 4),
                    Text('${p.curtidas}', style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
                  ])),
                  const SizedBox(width: 20),
                  Row(children: [
                    const Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.textGrey),
                    const SizedBox(width: 4),
                    Text('${p.comentarios}', style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
                  ]),
                  const Spacer(),
                  const Icon(Icons.share_outlined, size: 18, color: AppColors.textGrey),
                ]),
              ]),
            );
          },
        ),
    );
  }
}
