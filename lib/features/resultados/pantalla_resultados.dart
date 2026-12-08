import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../jornada/providers/pronosticos_provider.dart';

class PantallaResultados extends ConsumerWidget {
  const PantallaResultados({super.key});

  // Función lógica para calcular los puntos de un partido comparando pronóstico y resultado oficial
  int _calcularPuntos(int golesPronosticoLocal, int golesPronosticoVisitante, int golesRealLocal, int golesRealVisitante) {
    // 1. Pleno / Resultado Exacto (+3 puntos)
    if (golesPronosticoLocal == golesRealLocal && golesPronosticoVisitante == golesRealVisitante) {
      return 3;
    }

    // 2. Acierto de Ganador / Signo o Empate (+1 punto)
    bool pronosticoEmpate = golesPronosticoLocal == golesPronosticoVisitante;
    bool resultadoEmpate = golesRealLocal == golesRealVisitante;

    bool pronosticoLocalGana = golesPronosticoLocal > golesPronosticoVisitante;
    bool resultadoLocalGana = golesRealLocal > golesRealVisitante;

    bool pronosticoVisitanteGana = golesPronosticoLocal < golesPronosticoVisitante;
    bool resultadoVisitanteGana = golesRealLocal < golesRealVisitante;

    if ((pronosticoEmpate && resultadoEmpate) ||
        (pronosticoLocalGana && resultadoLocalGana) ||
        (pronosticoVisitanteGana && resultadoVisitanteGana)) {
      return 1;
    }

    // 3. Fallo total (0 puntos)
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Obtenemos el mapa de pronósticos que el usuario guardó en el provider
    final pronosticos = ref.watch(pronosticosProvider);

    // Resultados oficiales simulados de los partidos (id 0, 1, 2)
    final Map<int, List<int>> resultadosOficiales = {
      0: [2, 1],
      1: [3, 0],
      2: [1, 1],
    };

    // Calculamos los puntos totales sumando lo de cada partido
    int puntosTotales = 0;
    resultadosOficiales.forEach((idPartido, resReal) {
      final pronosticoUser = pronosticos[idPartido];
      if (pronosticoUser != null) {
        puntosTotales += _calcularPuntos(
          pronosticoUser.local,
          pronosticoUser.visitante,
          resReal[0],
          resReal[1],
        );
      }
    });

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo de estadio
          Image.asset(
            'assets/images/fondo_estadio.png',
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(color: Colors.black54),
          ),

          // Contenido principal
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabecera superior con los puntos totales dinámicos
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Porra DAM',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$puntosTotales pts',
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Resultados',
                          style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                        const Text(
                          'Jornada 1 - Finalizada',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 16),

                        // Tarjeta blanca con los resultados oficiales calculados desde Riverpod
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              _buildResultadoItem(
                                ref, 0, 'Atlético Madrid', 2, 1, 'Real Madrid',
                              ),
                              const Divider(height: 24),
                              _buildResultadoItem(
                                ref, 1, 'FC Barcelona', 3, 0, 'Villarreal CF',
                              ),
                              const Divider(height: 24),
                              _buildResultadoItem(
                                ref, 2, 'Sevilla FC', 1, 1, 'Real Sociedad',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget auxiliar que calcula y pinta el resultado y los puntos obtenidos para cada partido
  Widget _buildResultadoItem(WidgetRef ref, int partidoId, String local, int golesRealL, int golesRealV, String visitante) {
    final pronosticos = ref.watch(pronosticosProvider);
    final pronostico = pronosticos[partidoId];

    int ptsObtenidos = 0;
    if (pronostico != null) {
      ptsObtenidos = _calcularPuntos(pronostico.local, pronostico.visitante, golesRealL, golesRealV);
    }

    String textoPuntos = ptsObtenidos > 0 ? '+$ptsObtenidos pts' : '0 pts';
    if (ptsObtenidos == 1) textoPuntos = '+1 pt';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Equipo Local
        Expanded(
          flex: 4,
          child: Row(
            children: [
              const Icon(Icons.shield, color: Colors.blueGrey, size: 26),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  local,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),

        // Marcador oficial fijo y puntos obtenidos a su lado
        Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                '$golesRealL - $golesRealV',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              textoPuntos,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: ptsObtenidos > 0 ? Colors.green[700] : Colors.grey,
              ),
            ),
          ],
        ),

        // Equipo Visitante
        Expanded(
          flex: 4,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  visitante,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.shield, color: Colors.amber, size: 26),
            ],
          ),
        ),
      ],
    );
  }
}