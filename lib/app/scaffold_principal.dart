import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScaffoldPrincipal extends StatelessWidget {
  const ScaffoldPrincipal({super.key, required this.child});

  final Widget child;

  static const _rutas = ['/jornadas', '/resultados', '/clasificacion', '/perfil'];

  @override
  Widget build(BuildContext context) {
    final rutaActual = GoRouterState.of(context).uri.path;
    final indice = _rutas.indexWhere((r) => rutaActual.startsWith(r));

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: indice < 0 ? 0 : indice,
        onTap: (i) => context.go(_rutas[i]),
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
}