import 'package:flutter_riverpod/flutter_riverpod.dart';

// Guarda los goles temporales mientras el usuario los ajusta antes de guardar.
class BorradorGolesNotifier extends Notifier<Map<int, List<int>>> {
  @override
  Map<int, List<int>> build() => {};

  void incrementar(int partidoId, int equipoIndex) {
    final actual = List<int>.from(state[partidoId] ?? [0, 0]);
    actual[equipoIndex]++;
    state = {
      ...state,
      partidoId: actual,
    };
  }

  void decrementar(int partidoId, int equipoIndex) {
    final actual = List<int>.from(state[partidoId] ?? [0, 0]);
    if (actual[equipoIndex] > 0) {
      actual[equipoIndex]--;
      state = {
        ...state,
        partidoId: actual,
      };
    }
  }
}

final borradorGolesProvider =
    NotifierProvider<BorradorGolesNotifier, Map<int, List<int>>>(
  BorradorGolesNotifier.new,
);