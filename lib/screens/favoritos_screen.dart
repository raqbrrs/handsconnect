import 'package:flutter/material.dart';
import '../theme.dart';
import '../database/database_helper.dart';
import '../models/sinal.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});
  @override State<FavoritosScreen> createState() => _State();
}

class _State extends State<FavoritosScreen> {
  List<Sinal> _favs = [];
  List<Sinal> _todos = [];

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final favs = await DatabaseHelper.instance.getFavoritos();
    final todos = await DatabaseHelper.instance.getAllSinais();
    if (mounted) setState(() { _favs = favs; _todos = todos.where((s) => !s.favorito).toList(); });
  }

  Future<void> _toggle(Sinal s) async {
    await DatabaseHelper.instance.toggleFavorito(s.id!, !s.favorito);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('SINAIS FAVORITOS'),
          Text('${_favs.length} sinais salvos', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Colors.white70)),
        ]),
        backgroundColor: AppColors.primary, foregroundColor: Colors.white,
      ),
      backgroundColor: AppColors.background,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (_favs.isNotEmpty) ...[
          const Text('MEUS FAVORITOS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1, color: AppColors.textDark)),
          const SizedBox(height: 10),
          ..._favs.map((s) => _SinalTile(s: s, isFav: true, onToggle: () => _toggle(s))),
          const SizedBox(height: 20),
        ],
        const Text('ADICIONAR SINAIS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1, color: AppColors.textDark)),
        const SizedBox(height: 10),
        ..._todos.map((s) => _SinalTile(s: s, isFav: false, onToggle: () => _toggle(s))),
      ]),
    );
  }
}

class _SinalTile extends StatelessWidget {
  final Sinal s;
  final bool isFav;
  final VoidCallback onToggle;
  const _SinalTile({required this.s, required this.isFav, required this.onToggle});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
    child: ListTile(
      leading: Text(s.emoji, style: const TextStyle(fontSize: 28)),
      title: Text(s.palavra, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(s.descricao, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
      trailing: GestureDetector(
        onTap: onToggle,
        child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? AppColors.primary : Colors.grey, size: 24),
      ),
    ),
  );
}
