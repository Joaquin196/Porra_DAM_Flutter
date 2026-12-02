import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pronostico.dart';

typedef PronosticoMap = Map<int, Pronostico>;

class PronosticosNotifier extends Notifier<PronosticoMap> {
  @override
  PronosticoMap build() {
    return {};
  }

  void guardar(Pronostico p) {
    state = {...state, p.partidoId: p};
  }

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