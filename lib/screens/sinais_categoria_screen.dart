import 'package:flutter/material.dart';
import '../theme.dart';
import '../database/database_helper.dart';
import '../models/sinal.dart';

class SinaisCategoriaScreen extends StatefulWidget {
  final String categoria, emoji;
  final Color cor;
  const SinaisCategoriaScreen({super.key, required this.categoria, required this.cor, required this.emoji});
  @override State<SinaisCategoriaScreen> createState() => _State();
}

class _State extends State<SinaisCategoriaScreen> {
  List<Sinal> _sinais = [];

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = await DatabaseHelper.instance.getSinaisByCategoria(widget.categoria);
    if (mounted) setState(() => _sinais = s);
  }

  void _showDetail(Sinal s) => showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        Text(s.emoji, style: const TextStyle(fontSize: 60)),
        const SizedBox(height: 12),
        Text(s.palavra, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: widget.cor)),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Text('🤚', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(child: Text(s.instrucao, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
          ])),
        const SizedBox(height: 8),
        Text('💡 ${s.descricao}', style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: widget.cor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text('Entendi! 👍', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        )),
      ]),
    ),
  );

  Future<void> _toggleFav(Sinal s) async {
    await DatabaseHelper.instance.toggleFavorito(s.id!, !s.favorito);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.emoji}  ${widget.categoria}'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      backgroundColor: AppColors.background,
      body: _sinais.isEmpty ? const Center(child: CircularProgressIndicator())
        : GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
          itemCount: _sinais.length,
          itemBuilder: (ctx, i) {
            final s = _sinais[i];
            return GestureDetector(
              onTap: () => _showDetail(s),
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 10)]),
                child: Stack(children: [
                  Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(s.emoji, style: const TextStyle(fontSize: 44)),
                    const SizedBox(height: 10),
                    Text(s.palavra, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: widget.cor)),
                    const SizedBox(height: 6),
                    Text(s.descricao, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
                  ])),
                  Positioned(top: 8, right: 8, child: GestureDetector(
                    onTap: () => _toggleFav(s),
                    child: Icon(s.favorito ? Icons.favorite : Icons.favorite_border, color: s.favorito ? Colors.red : Colors.grey, size: 20),
                  )),
                ]),
              ),
            );
          },
        ),
    );
  }
}
