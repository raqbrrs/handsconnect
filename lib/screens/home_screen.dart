import 'package:flutter/material.dart';
import '../theme.dart';
import '../database/database_helper.dart';
import '../models/progresso.dart';
import 'traduzir_screen.dart';
import 'aprender_screen.dart';
import 'favoritos_screen.dart';
import 'chat_screen.dart';
import 'videoaulas_screen.dart';
import 'buscar_screen.dart';
import 'comunidade_screen.dart';
import 'admin_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [const _HomeContent(), const BuscarScreen(), const ComunidadeScreen()];
    return Scaffold(
      body: pages[_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.primary.withOpacity(0.15),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppColors.primary), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search, color: AppColors.primary), label: 'Buscar'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people, color: AppColors.primary), label: 'Comunidade'),
        ],
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent();
  @override State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  Progresso? _prog;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final p = await DatabaseHelper.instance.getProgresso();
    if (mounted) setState(() => _prog = p);
  }

  void _go(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w)).then((_) => _load());

  @override
  Widget build(BuildContext context) {
    final pct = _prog?.percentual ?? 0;
    final done = _prog?.aulasConcluidas ?? 0;
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 150,
          pinned: true,
          backgroundColor: AppColors.primary,
          actions: [
            IconButton(
              icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
              tooltip: 'Admin CRUD',
              onPressed: () => _go(const AdminScreen()),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [AppColors.primaryDark, AppColors.primaryLight],
                ),
              ),
              child: const SafeArea(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('HANDS 🤝 CONNECT', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  SizedBox(height: 4),
                  Text('Comunicação em Libras', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              )),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(delegate: SliverChildListDelegate([
            Row(children: [
              Expanded(child: _MainBtn(icon: Icons.camera_alt_rounded, label: 'TRADUZIR\nLIBRAS', filled: true, onTap: () => _go(const TraduzirScreen()))),
              const SizedBox(width: 12),
              Expanded(child: _MainBtn(icon: Icons.menu_book_rounded, label: 'APRENDER\nSINAIS', filled: false, onTap: () => _go(const AprenderScreen()))),
            ]),
            const SizedBox(height: 22),
            const _SectionTitle('ATALHOS RÁPIDOS'),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _ShortcutBtn(icon: Icons.mic_rounded, label: 'TRADUTOR', onTap: () => _go(const TraduzirScreen())),
              _ShortcutBtn(icon: Icons.favorite_rounded, label: 'FAVORITOS', onTap: () => _go(const FavoritosScreen())),
              _ShortcutBtn(icon: Icons.chat_bubble_rounded, label: 'CHAT', onTap: () => _go(const ChatScreen())),
              _ShortcutBtn(icon: Icons.play_circle_filled_rounded, label: 'VIDEOAULA', onTap: () => _go(const VideoaulasScreen())),
            ]),
            const SizedBox(height: 22),
            const _SectionTitle('MEU PROGRESSO'),
            const SizedBox(height: 12),
            _card(Row(children: [
              SizedBox(width: 64, height: 64, child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(value: pct / 100, strokeWidth: 6, backgroundColor: AppColors.background, valueColor: const AlwaysStoppedAnimation(AppColors.primary)),
                Text('$pct%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary)),
              ])),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$pct% COMPLETO', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('$done Aulas Concluídas', style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
                const SizedBox(height: 8),
                ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(
                  value: pct / 100, minHeight: 6,
                  backgroundColor: AppColors.background,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                )),
              ])),
            ])),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _go(const ComunidadeScreen()),
              child: _card(Row(children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.people_rounded, color: Colors.white, size: 24)),
                const SizedBox(width: 16),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('COMUNIDADE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('Aprenda com outros usuários e compartilhe seu progresso', style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
                ])),
                const Icon(Icons.chevron_right, color: AppColors.textGrey),
              ])),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BuscarScreen())),
              child: _card(const Row(children: [
                Icon(Icons.search_rounded, color: AppColors.primary, size: 28),
                SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('BUSCAR SINAIS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('Encontre qualquer sinal em Libras', style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
                ])),
                Icon(Icons.chevron_right, color: AppColors.textGrey),
              ])),
            ),
            const SizedBox(height: 24),
          ])),
        ),
      ]),
    );
  }

  Widget _card(Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10)]),
    child: child,
  );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override Widget build(BuildContext context) =>
    Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark, letterSpacing: 1));
}

class _MainBtn extends StatelessWidget {
  final IconData icon; final String label; final bool filled; final VoidCallback onTap;
  const _MainBtn({required this.icon, required this.label, required this.filled, required this.onTap});
  @override Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 110,
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
        border: filled ? null : Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 36, color: filled ? Colors.white : AppColors.primary),
        const SizedBox(height: 8),
        Text(label, textAlign: TextAlign.center, style: TextStyle(color: filled ? Colors.white : AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
      ]),
    ),
  );
}

class _ShortcutBtn extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _ShortcutBtn({required this.icon, required this.label, required this.onTap});
  @override Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Column(children: [
      Container(width: 56, height: 56, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: Colors.white, size: 26)),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textDark)),
    ]),
  );
}
