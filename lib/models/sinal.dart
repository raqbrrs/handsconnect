class Sinal {
  final int? id;
  final String palavra;
  final String descricao;
  final String emoji;
  final String categoria;
  final String instrucao;
  bool favorito;
  final String criadoEm;

  Sinal({
    this.id, required this.palavra, required this.descricao,
    required this.emoji, required this.categoria,
    required this.instrucao, this.favorito = false, required this.criadoEm,
  });

  factory Sinal.fromMap(Map<String, dynamic> m) => Sinal(
    id: m['id'], palavra: m['palavra'], descricao: m['descricao'],
    emoji: m['emoji'], categoria: m['categoria'], instrucao: m['instrucao'],
    favorito: m['favorito'] == 1, criadoEm: m['criado_em'],
  );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'palavra': palavra, 'descricao': descricao, 'emoji': emoji,
    'categoria': categoria, 'instrucao': instrucao,
    'favorito': favorito ? 1 : 0, 'criado_em': criadoEm,
  };

  Sinal copyWith({int? id, String? palavra, String? descricao, String? emoji,
      String? categoria, String? instrucao, bool? favorito, String? criadoEm}) =>
    Sinal(
      id: id ?? this.id, palavra: palavra ?? this.palavra,
      descricao: descricao ?? this.descricao, emoji: emoji ?? this.emoji,
      categoria: categoria ?? this.categoria, instrucao: instrucao ?? this.instrucao,
      favorito: favorito ?? this.favorito, criadoEm: criadoEm ?? this.criadoEm,
    );
}
