class Partido {
  final int id;
  final String equipoLocal;
  final String equipoVisitante;
  final String fechaLimite;

  Partido({
    required this.id,
    required this.equipoLocal,
    required this.equipoVisitante,
    required this.fechaLimite,
  });

  // Constructor fromJson para crear una instancia de Partido a partir de un mapa JSON.
  factory Partido.fromJson(Map<String, dynamic> json) {
    return Partido(
      id: json['id'],
      equipoLocal: json['equipoLocal'],
      equipoVisitante: json['equipoVisitante'],
      fechaLimite: json['fechaLimite'],
    );
  }
}