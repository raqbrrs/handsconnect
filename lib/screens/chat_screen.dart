import 'package:flutter/material.dart';
import '../theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override State<ChatScreen> createState() => _State();
}

class _Msg { final String texto, hora; final bool isBot; _Msg(this.texto, this.hora, this.isBot); }

class _State extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [
    _Msg('Olá! 👋 Sou seu assistente de Libras. Posso te ajudar a aprender sinais, tirar dúvidas e praticar. Como posso te ajudar hoje?', '09:00', true),
  ];
  bool _digitando = false;

  final _respostas = {
    'olá': 'Olá! 👋 Que bom te ver aqui! Quer aprender algum sinal novo hoje?',
    'ola': 'Olá! 👋 Que bom te ver aqui! Quer aprender algum sinal novo hoje?',
    'cachorro': 'O sinal de "cachorro" 🐶 é feito batendo a palma da mão na coxa, como se chamasse um cão. Fácil né?',
    'obrigado': 'O sinal de "obrigado" 🙏 é feito tocando a ponta dos dedos no queixo e movendo a mão para frente.',
    'amor': 'O sinal de "amor" ❤️ é simples e lindo: cruze os braços sobre o peito como um abraço!',
    'ajuda': 'Posso te ajudar com sinais, explicar como fazer gestos ou tirar dúvidas sobre Libras! Tente perguntar por uma palavra específica 😊',
    'número': 'Os números em Libras são mostrados com os dedos! 1 = indicador; 2 = V; 3 = polegar+indicador+médio. Quer saber mais?',
    'numero': 'Os números em Libras são mostrados com os dedos! 1 = indicador; 2 = V; 3 = polegar+indicador+médio. Quer saber mais?',
  };

  String _getResp(String msg) {
    final lower = msg.toLowerCase();
    for (final e in _respostas.entries) {
      if (lower.contains(e.key)) return e.value;
    }
    return 'Interessante! 🤔 Ainda estou aprendendo sobre "$msg". Tente perguntar sobre: cachorro, gato, obrigado, amor, números ou qualquer sinal que queira aprender!';
  }

  Future<void> _enviar() async {
    final txt = _ctrl.text.trim();
    if (txt.isEmpty) return;
    final hora = '${TimeOfDay.now().hour.toString().padLeft(2,'0')}:${TimeOfDay.now().minute.toString().padLeft(2,'0')}';
    setState(() { _msgs.add(_Msg(txt, hora, false)); _digitando = true; });
    _ctrl.clear();
    _scrollDown();
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() { _msgs.add(_Msg(_getResp(txt), hora, true)); _digitando = false; });
    _scrollDown();
  }

  void _scrollDown() => Future.delayed(const Duration(milliseconds: 100), () {
    if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('CHAT DE LIBRAS'),
          Text('Assistente especialista', style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Colors.white70)),
        ]),
        backgroundColor: AppColors.primary, foregroundColor: Colors.white,
      ),
      backgroundColor: AppColors.background,
      body: Column(children: [
        Expanded(child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.all(16),
          itemCount: _msgs.length + (_digitando ? 1 : 0),
          itemBuilder: (ctx, i) {
            if (i == _msgs.length) return _TypingIndicator();
            final m = _msgs[i];
            return _Bubble(msg: m);
          },
        )),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          color: Colors.white,
          child: Row(children: [
            Expanded(child: TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                hintText: 'Pergunte sobre Libras...',
                hintStyle: const TextStyle(color: AppColors.textGrey),
                filled: true, fillColor: AppColors.background,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onSubmitted: (_) => _enviar(),
            )),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _enviar,
              child: Container(width: 48, height: 48, decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 22)),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  final _Msg msg;
  const _Bubble({required this.msg});
  @override Widget build(BuildContext context) => Align(
    alignment: msg.isBot ? Alignment.centerLeft : Alignment.centerRight,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
      decoration: BoxDecoration(
        color: msg.isBot ? Colors.white : AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(msg.isBot ? 4 : 18),
          bottomRight: Radius.circular(msg.isBot ? 18 : 4),
        ),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6)],
      ),
      child: Text(msg.texto, style: TextStyle(color: msg.isBot ? AppColors.textDark : Colors.white, fontSize: 14)),
    ),
  );
}

class _TypingIndicator extends StatefulWidget {
  @override State<_TypingIndicator> createState() => _TypingState();
}

class _TypingState extends State<_TypingIndicator> with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  @override void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _anim = Tween(begin: 0.3, end: 1.0).animate(_ctrl);
    _ctrl.repeat(reverse: true);
  }
  @override void dispose() { _ctrl.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6)]),
      child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(3, (i) => AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 8, height: 8,
          decoration: BoxDecoration(color: AppColors.primary.withOpacity(_anim.value), shape: BoxShape.circle),
        ),
      ))),
    ),
  );
}
