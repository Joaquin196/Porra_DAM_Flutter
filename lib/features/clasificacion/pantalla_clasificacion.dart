import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:porra_dam/features/bienvenida/providers/alias_provider.dart';
import 'package:porra_dam/features/jornada/providers/pronosticos_provider.dart';

class _FilaClasificacion {
  final String nombre;
  final String grupo;
  final int puntos;
  final bool esUsuarioActual;

  const _FilaClasificacion({
    required this.nombre,
    required this.grupo,
    required this.puntos,
    this.esUsuarioActual = false,
  });
}

class PantallaClasificacion extends ConsumerStatefulWidget {
  const PantallaClasificacion({super.key});

  @override
  ConsumerState<PantallaClasificacion> createState() => _PantallaClasificacionState();
}

class _PantallaClasificacionState extends ConsumerState<PantallaClasificacion> {
  final TextEditingController _filtroController = TextEditingController();
  String _textoFiltro = '';
  bool _soloMiGrupo = false;

  @override
  void dispose() {
    _filtroController.dispose();
    super.dispose();
  }

  int _calcularPuntosPartido(int pLocal, int pVisitante, int rLocal, int rVisitante) {
    if (pLocal == rLocal && pVisitante == rVisitante) return 3;
    final pEmpate = pLocal == pVisitante;
    final rEmpate = rLocal == rVisitante;
    final pLocalGana = pLocal > pVisitante;
    final rLocalGana = rLocal > rVisitante;
    final pVisitanteGana = pLocal < pVisitante;
    final rVisitanteGana = rLocal < rVisitante;

    if ((pEmpate && rEmpate) ||
        (pLocalGana && rLocalGana) ||
        (pVisitanteGana && rVisitanteGana)) {
      return 1;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ref.watch(aliasProvider);
    final pronosticos = ref.watch(pronosticosProvider);

    final Map<int, List<int>> resultadosOficiales = {
      0: [2, 1],
      1: [3, 0],
      2: [1, 1],
    };

    int puntosUsuario = 0;
    resultadosOficiales.forEach((idPartido, resReal) {
      final pronostico = pronosticos[idPartido];
      if (pronostico != null) {
        puntosUsuario += _calcularPuntosPartido(
          pronostico.local,
          pronostico.visitante,
          resReal[0],
          resReal[1],
        );
      }
    });

    final codigoGrupoUsuario = usuario.codigo.isEmpty ? '2A-DAM-2026' : usuario.codigo;
    final nombreUsuario = usuario.alias.isEmpty ? 'Tú' : '${usuario.alias} (Tú)';

    final List<_FilaClasificacion> ranking = [
      _FilaClasificacion(
        nombre: nombreUsuario,
        grupo: codigoGrupoUsuario,
        puntos: puntosUsuario,
        esUsuarioActual: true,
      ),
      const _FilaClasificacion(nombre: 'Lucía M.', grupo: '2A-DAM-2026', puntos: 7),
      const _FilaClasificacion(nombre: 'Carlos R.', grupo: '2A-DAM-2026', puntos: 5),
      const _FilaClasificacion(nombre: 'Elena G.', grupo: '2B-DAM-2026', puntos: 4),
      const _FilaClasificacion(nombre: 'Javier S.', grupo: '2B-DAM-2026', puntos: 2),
    ]..sort((a, b) => b.puntos.compareTo(a.puntos));

    final listaFiltrada = ranking.where((fila) {
      final coincideTexto = _textoFiltro.trim().isEmpty ||
          fila.nombre.toLowerCase().contains(_textoFiltro.trim().toLowerCase()) ||
          fila.grupo.toLowerCase().contains(_textoFiltro.trim().toLowerCase());
      final coincideGrupo = !_soloMiGrupo || fila.grupo == codigoGrupoUsuario;
      return coincideTexto && coincideGrupo;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Stack(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                          '$puntosUsuario pts',
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Clasificación',
                        style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        'Ranking general de la jornada',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _filtroController,
                        onChanged: (valor) {
                          setState(() {
                            _textoFiltro = valor;
                          });
                        },
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Filtrar por jugador o grupo...',
                          hintStyle: const TextStyle(color: Colors.white54),
                          prefixIcon: const Icon(Icons.search, color: Colors.white70),
                          filled: true,
                          fillColor: Colors.black45,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.white24),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          FilterChip(
                            label: Text('Solo mi grupo ($codigoGrupoUsuario)'),
                            selected: _soloMiGrupo,
                            onSelected: (seleccionado) {
                              setState(() {
                                _soloMiGrupo = seleccionado;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(16.0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: listaFiltrada.isEmpty
                        ? const Center(child: Text('No hay resultados con ese filtro'))
                        : ListView.separated(
                            itemCount: listaFiltrada.length,
                            separatorBuilder: (_, __) => const Divider(height: 16),
                            itemBuilder: (context, index) {
                              final item = listaFiltrada[index];
                              return ListTile(
                                dense: true,
                                leading: CircleAvatar(
                                  backgroundColor: item.esUsuarioActual ? Colors.green[700] : Colors.grey[200],
                                  foregroundColor: item.esUsuarioActual ? Colors.white : Colors.black,
                                  child: Text('${index + 1}'),
                                ),
                                title: Text(
                                  item.nombre,
                                  style: TextStyle(
                                    fontWeight: item.esUsuarioActual ? FontWeight.bold : FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text('Grupo: ${item.grupo}'),
                                trailing: Text(
                                  '${item.puntos} pts',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.green,
                                  ),
                                ),
                              );
                            },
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
}