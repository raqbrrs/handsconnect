class Progresso {
  final int? id;
  final int aulasConcluidas, totalAulas, percentual;
  final String atualizadoEm;

  Progresso({this.id, required this.aulasConcluidas, required this.totalAulas,
      required this.percentual, required this.atualizadoEm});

  factory Progresso.fromMap(Map<String, dynamic> m) => Progresso(
    id: m['id'], aulasConcluidas: m['aulas_concluidas'],
    totalAulas: m['total_aulas'], percentual: m['percentual'],
    atualizadoEm: m['atualizado_em'],
  );
}
