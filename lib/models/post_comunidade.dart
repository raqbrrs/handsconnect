class PostComunidade {
  final int? id;
  final String autor, avatar, conteudo, tempo, criadoEm;
  int curtidas, comentarios;
  bool curtido;

  PostComunidade({
    this.id, required this.autor, required this.avatar,
    required this.conteudo, this.curtidas = 0, this.comentarios = 0,
    required this.tempo, required this.criadoEm, this.curtido = false,
  });

  factory PostComunidade.fromMap(Map<String, dynamic> m) => PostComunidade(
    id: m['id'], autor: m['autor'], avatar: m['avatar'],
    conteudo: m['conteudo'], curtidas: m['curtidas'],
    comentarios: m['comentarios'], tempo: m['tempo'], criadoEm: m['criado_em'],
  );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'autor': autor, 'avatar': avatar, 'conteudo': conteudo,
    'curtidas': curtidas, 'comentarios': comentarios,
    'tempo': tempo, 'criado_em': criadoEm,
  };
}
