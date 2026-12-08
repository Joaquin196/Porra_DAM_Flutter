import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:porra_dam/features/resultados/pantalla_resultados.dart'; 
import 'package:porra_dam/features/clasificacion/pantalla_clasificacion.dart';
import 'models/partido.dart';
import 'models/pronostico.dart';
import 'providers/pronosticos_provider.dart';

class PantallaJornada extends ConsumerStatefulWidget {
  const PantallaJornada({super.key});

  @override
  ConsumerState<PantallaJornada> createState() => _PantallaJornadaState();
}

class _PantallaJornadaState extends ConsumerState<PantallaJornada> {
  int _selectedIndex = 0;

  // Mapa local para manejar los goles mientras el usuario los edita en pantalla
  final Map<int, List<int>> _goles = {};

  // Variable para almacenar el futuro y evitar recargas al hacer setState
  late Future<List<Partido>> _partidosFuture;

  @override
  void initState() {
    super.initState();
    _partidosFuture = _cargarPartidos();
  }

  // Función para cargar los partidos desde el JSON en assets usando rootBundle
  Future<List<Partido>> _cargarPartidos() async {
    final String response = await rootBundle.loadString('assets/jornada.json');
    final List<dynamic> data = json.decode(response);
    return data.map((json) => Partido.fromJson(json)).toList();
  }

  // Función lógica para calcular los puntos de un partido
  int _calcularPuntos(int golesPronosticoLocal, int golesPronosticoVisitante, int golesRealLocal, int golesRealVisitante) {
    if (golesPronosticoLocal == golesRealLocal && golesPronosticoVisitante == golesRealVisitante) {
      return 3; // Pleno / Resultado Exacto
    }

    bool pronosticoEmpate = golesPronosticoLocal == golesPronosticoVisitante;
    bool resultadoEmpate = golesRealLocal == golesRealVisitante;
    bool pronosticoLocalGana = golesPronosticoLocal > golesPronosticoVisitante;
    bool resultadoLocalGana = golesRealLocal > golesRealVisitante;
    bool pronosticoVisitanteGana = golesPronosticoLocal < golesPronosticoVisitante;
    bool resultadoVisitanteGana = golesRealLocal < golesRealVisitante;

    if ((pronosticoEmpate && resultadoEmpate) ||
        (pronosticoLocalGana && resultadoLocalGana) ||
        (pronosticoVisitanteGana && resultadoVisitanteGana)) {
      return 1; // Acierto de ganador / empate
    }

    return 0;
  }

  @override
  Widget build(BuildContext context) {
    // Escuchamos el provider para calcular los puntos totales en tiempo real
    final pronosticos = ref.watch(pronosticosProvider);

    final Map<int, List<int>> resultadosOficiales = {
      0: [2, 1],
      1: [3, 0],
      2: [1, 1],
    };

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

    // Lista de pantallas para cada pestaña de la barra inferior
    final List<Widget> pantallas = [
      _buildVistaJornada(context, puntosTotales),    
      const PantallaResultados(),       
      const PantallaClasificacion(),   
      _buildVistaTemporal('Mi Perfil'),     
    ];

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: IndexedStack(
        index: _selectedIndex,
        children: pantallas,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Jornada'),
          BottomNavigationBarItem(icon: Icon(Icons.sports_soccer), label: 'Resultados'),
          BottomNavigationBarItem(icon: Icon(Icons.swap_vert), label: 'Clasificación'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Perfil'),
        ],
      ),
    );
  }

  // Vista de la jornada recibiendo los puntos totales calculados
  Widget _buildVistaJornada(BuildContext context, int puntosTotales) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/fondo_estadio.png',
          fit: BoxFit.cover,
        ),
        const DecoratedBox(
          decoration: BoxDecoration(color: Colors.black54),
        ),
        SafeArea(
          child: Column(
            children: [
              // Barra superior con botón de retroceso, título y puntos dinámicos
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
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

              // Contenido principal conectado al FutureBuilder
              Expanded(
                child: FutureBuilder<List<Partido>>(
                  future: _partidosFuture,
                  builder: (context, snapshot) {
                    // Usamos un if-else para manejar los diferentes estados del FutureBuilder: loading, error y data.
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.green));
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text('Error al cargar partidos: ${snapshot.error}',
                            style: const TextStyle(color: Colors.white)),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('No hay partidos disponibles', style: TextStyle(color: Colors.white)),
                      );
                    }

                    final partidos = snapshot.data!;

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Jornada 1',
                            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                          const Text(
                            'Tu porra para esta jornada',
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.calendar_today, color: Colors.white70, size: 16),
                                SizedBox(width: 8),
                                Text(
                                  'Se cierra el: Sáb 12 oct - 16:00',
                                  style: TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Contenedor blanco con la lista de partidos generada dinámicamente
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),

                            // ListView.separated para mostrar los partidos con separadores y sin scroll interno
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: partidos.length,
                              separatorBuilder: (context, index) => const Divider(height: 24),
                              itemBuilder: (context, index) {
                                final partido = partidos[index];
                                return _buildPartidoItem(partido.id, partido.equipoLocal, partido.equipoVisitante);
                              },
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Botón para guardar pronósticos y enviarlos al pronosticosProvider
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () {
                                final notifier = ref.read(pronosticosProvider.notifier);
                                _goles.forEach((partidoId, golesList) {
                                  notifier.guardar(
                                    Pronostico(
                                      partidoId: partidoId,
                                      local: golesList[0],
                                      visitante: golesList[1],
                                    ),
                                  );
                                });

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('¡Pronósticos guardados con éxito!')),
                                );
                              },
                              child: const Text(
                                'Guardar pronósticos',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVistaTemporal(String titulo) {
    return Center(
      child: Text(
        'Pantalla de $titulo en construcción',
        style: const TextStyle(color: Colors.white, fontSize: 18),
      ),
    );
  }

  // Widget auxiliar que construye cada item de partido con los contadores de goles
  Widget _buildPartidoItem(int index, String local, String visitante) {
    _goles.putIfAbsent(index, () => [0, 0]);

    // Usamos un Row para mostrar el equipo local, los contadores de goles y el equipo visitante
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 4,

          // Equipo Local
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
        // Contador de goles para el equipo local
        _buildContadorGoles(index, 0),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Text('-', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        // Contador de goles para el equipo visitante
        _buildContadorGoles(index, 1),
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

  // Widget auxiliar que construye un contador de goles con botones de incremento y decremento
  Widget _buildContadorGoles(int partidoIndex, int equipoIndex) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${_goles[partidoIndex]![equipoIndex]}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(width: 2),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    _goles[partidoIndex]![equipoIndex]++;
                  });
                },
                child: const Icon(Icons.keyboard_arrow_up, size: 14, color: Colors.grey),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    if (_goles[partidoIndex]![equipoIndex] > 0) {
                      _goles[partidoIndex]![equipoIndex]--;
                    }
                  });
                },
                child: const Icon(Icons.keyboard_arrow_down, size: 14, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}