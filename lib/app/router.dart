import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/bienvenida/pantalla_bienvenida.dart';
import '../features/bienvenida/providers/alias_provider.dart';
import '../features/jornada/pantalla_jornada.dart';
import '../features/resultados/pantalla_resultados.dart';
import '../features/clasificacion/pantalla_clasificacion.dart';
import 'scaffold_principal.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/jornadas',
    redirect: (context, state) {
      final alias = ref.read(aliasProvider);
      final enBienvenida = state.matchedLocation == '/bienvenida';

      if (alias.isEmpty && !enBienvenida) {
        return '/bienvenida';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/bienvenida',
        builder: (context, state) => const PantallaBienvenida(),
      ),
      ShellRoute(
        builder: (context, state, child) => ScaffoldPrincipal(child: child),
        routes: [
          GoRoute(
            path: '/jornadas',
            builder: (context, state) => const PantallaJornada(),
          ),
          GoRoute(
            path: '/resultados',
            builder: (context, state) => const PantallaResultados(),
          ),
          GoRoute(
            path: '/clasificacion',
            builder: (context, state) => const PantallaClasificacion(),
          ),
          GoRoute(
            path: '/perfil',
            builder: (context, state) => Scaffold(
              backgroundColor: Colors.grey[900],
              body: const Center(
                child: Text('Pantalla de Perfil', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          ),
        ],
      ),
    ],
  );
});