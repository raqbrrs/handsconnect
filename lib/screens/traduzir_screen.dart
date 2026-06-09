import 'package:flutter/material.dart';
import '../theme.dart';

class TraduzirScreen extends StatefulWidget {
  const TraduzirScreen({super.key});
  @override
  State<TraduzirScreen> createState() => _TraduzirScreenState();
}

class _TraduzirScreenState extends State<TraduzirScreen>
    with TickerProviderStateMixin {
  bool _ativa = false, _detectando = false;
  final List<String> _sinais = [];
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulse = Tween(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _iniciar() async {
    setState(() {
      _ativa = true;
      _detectando = true;
      _sinais.clear();
    });
    _pulseCtrl.repeat(reverse: true);
    final demo = ['Olá', 'Obrigado', 'Amor'];
    for (final s in demo) {
      await Future.delayed(const Duration(milliseconds: 1800));
      if (!mounted || !_detectando) break;
      setState(() => _sinais.add(s));
    }
    if (mounted) {
      setState(() => _detectando = false);
      _pulseCtrl.stop();
    }
  }

  void _parar() {
    setState(() {
      _ativa = false;
      _detectando = false;
    });
    _pulseCtrl.stop();
  }

  void _limpar() => setState(() => _sinais.clear());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TRADUZIR LIBRAS'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Câmera
          Container(
            margin: const EdgeInsets.all(16),
            height: 280,
            decoration: BoxDecoration(
              color: const Color(0xFF0D1B2A),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 16,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: _ativa
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            gradient: RadialGradient(
                              colors: [Color(0xFF1A3A5C), Color(0xFF0D1B2A)],
                              radius: 1.2,
                            ),
                          ),
                        ),
                        _detectando
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ScaleTransition(
                                    scale: _pulse,
                                    child: Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withOpacity(
                                          0.3,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_rounded,
                                        color: Colors.white,
                                        size: 36,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Detectando sinais...',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                  const SizedBox(height: 8),
                                  const SizedBox(
                                    width: 120,
                                    child: LinearProgressIndicator(
                                      color: AppColors.primaryLight,
                                      backgroundColor: Colors.white24,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    color: AppColors.success,
                                    size: 52,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Detecção concluída!',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                        // cantos
                        ...[
                          [true, false],
                          [false, false],
                          [true, true],
                          [false, true],
                        ].map(
                          (p) => Positioned(
                            top: p[1]! ? null : 14,
                            bottom: p[1]! ? 14 : null,
                            left: p[0]! ? null : 14,
                            right: p[0]! ? 14 : null,
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CustomPaint(
                                painter: _CornerP(flipX: p[0]!, flipY: p[1]!),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Ativar Câmera',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Faça sinais em Libras para traduzir',
                          style: TextStyle(color: Colors.white54, fontSize: 13),
                        ),
                        const SizedBox(height: 22),
                        ElevatedButton(
                          onPressed: _iniciar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryLight,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 36,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Iniciar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          if (_ativa)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _parar,
                      icon: const Icon(
                        Icons.stop_circle_outlined,
                        color: AppColors.red,
                      ),
                      label: const Text(
                        'Parar',
                        style: TextStyle(color: AppColors.red),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _limpar,
                      icon: const Icon(Icons.refresh, color: AppColors.primary),
                      label: const Text(
                        'Limpar',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tradução',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _sinais.isEmpty
                        ? const Center(
                            child: Text(
                              'Os sinais detectados aparecerão aqui...',
                              style: TextStyle(
                                color: AppColors.textGrey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _sinais.join(' → '),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                children: _sinais
                                    .map(
                                      (s) => Chip(
                                        label: Text(
                                          s,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        backgroundColor: AppColors.primary
                                            .withOpacity(0.1),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: const Row(
              children: [
                Text('💡', style: TextStyle(fontSize: 16)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Demonstração: O sistema simulará a detecção de sinais automaticamente.',
                    style: TextStyle(fontSize: 12, color: Colors.brown),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CornerP extends CustomPainter {
  final bool flipX, flipY;
  const _CornerP({required this.flipX, required this.flipY});
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = AppColors.primaryLight
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final x1 = flipX ? s.width : 0.0, x2 = flipX ? 0.0 : s.width;
    final y1 = flipY ? s.height : 0.0, y2 = flipY ? 0.0 : s.height;
    c.drawLine(Offset(x1, y1), Offset(x2, y1), p);
    c.drawLine(Offset(x1, y1), Offset(x1, y2), p);
  }

  @override
  bool shouldRepaint(_) => false;
}
