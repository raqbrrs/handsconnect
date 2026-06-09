import 'package:flutter/material.dart';
import '../theme.dart';
import '../database/database_helper.dart';
import '../models/sinal.dart';

class BuscarScreen extends StatefulWidget {
  const BuscarScreen({super.key});
  @override State<BuscarScreen> createState() => _State();
}

class _State extends State<BuscarScreen> {
  final _ctrl = TextEditingController();
  List<Sinal> _resultados = [];
  bool _buscou = false;

  Future<void> _buscar(String q) async {
    if (q.trim().isEmpty) { setState(() { _resultados = []; _buscou = false; }); return; }
    final r = await DatabaseHelper.instance.searchSinais(q.trim());
    if (mounted) setState(() { _resultados = r; _buscou = true; });
  }

  Color _catColor(String c) => AppColors.categoryColors[c] ?? AppColors.primary;

  void _showDetail(Sinal s) => showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
      const SizedBox(height: 20),
      Text(s.emoji, style: const TextStyle(fontSize: 56)),
      const SizedBox(height: 10),
      Text(s.palavra, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _catColor(s.categoria))),
      const SizedBox(height: 6),
      Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: _catColor(s.categoria).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
        child: Text(s.categoria, style: TextStyle(color: _catColor(s.categoria), fontSize: 12, fontWeight: FontWeight.bold))),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [const Text('🤚', style: TextStyle(fontSize: 20)), const SizedBox(width: 10), Expanded(child: Text(s.instrucao, style: const TextStyle(fontSize: 14)))])),
      const SizedBox(height: 20),
    ])),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('BUSCAR SINAIS'),
        backgroundColor: AppColors.primary, foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: TextField(
            controller: _ctrl,
            onChanged: _buscar,
            style: const TextStyle(color: AppColors.textDark),
            decoration: InputDecoration(
              hintText: 'Buscar sinal em Libras...',
              hintStyle: const TextStyle(color: AppColors.textGrey),
              prefixIcon: const Icon(Icons.search, color: AppColors.textGrey),
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          )),
        ),
      ),
      backgroundColor: AppColors.background,
      body: !_buscou
        ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('🔍', style: TextStyle(fontSize: 64)),
            SizedBox(height: 16),
            Text('Busque qualquer sinal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            SizedBox(height: 6),
            Text('Digite uma palavra para encontrar o sinal em Libras', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
          ]))
        : _resultados.isEmpty
          ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('😕', style: TextStyle(fontSize: 56)),
              SizedBox(height: 12),
              Text('Nenhum sinal encontrado', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              SizedBox(height: 6),
              Text('Tente outra palavra', style: TextStyle(color: AppColors.textGrey)),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _resultados.length,
              itemBuilder: (_, i) {
                final s = _resultados[i];
                final cor = _catColor(s.categoria);
                return GestureDetector(
                  onTap: () => _showDetail(s),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
                    child: ListTile(
                      leading: Text(s.emoji, style: const TextStyle(fontSize: 30)),
                      title: Text(s.palavra, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(s.descricao, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                      trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: cor.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                        child: Text(s.categoria, style: TextStyle(color: cor, fontSize: 11, fontWeight: FontWeight.bold))),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
