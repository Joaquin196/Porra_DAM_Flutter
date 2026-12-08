import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pronostico.dart';

typedef PronosticoMap = Map<int, Pronostico>;

// El PronosticosNotifier es un Notifier que gestiona el estado de los pronósticos de los partidos.
class PronosticosNotifier extends Notifier<PronosticoMap> {
  @override
  PronosticoMap build() {
    return {};
  }

  // Guarda un pronóstico en el estado actual. Si ya existe un pronóstico para el mismo partido, lo reemplaza.
  void guardar(Pronostico p) {
    state = {...state, p.partidoId: p};
  }

  // Borra un pronóstico del estado actual basado en el ID del partido.
  void borrar(int partidoId) {
    final nuevoMapa = PronosticoMap.from(state);
    nuevoMapa.remove(partidoId);
    state = nuevoMapa;
  }
}

final pronosticosProvider =
    NotifierProvider<PronosticosNotifier, PronosticoMap>(
  PronosticosNotifier.new,
);