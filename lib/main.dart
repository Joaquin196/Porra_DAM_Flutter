import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router.dart';

// La función main() se ejecuta al iniciar la aplicación y configura el entorno de ejecución. 
// En este caso, se utiliza ProviderScope para habilitar el uso de Riverpod
void main() {
  runApp(
    const ProviderScope(
      child: MainApp(),
    ),
  );
}

// La clase MainApp es un ConsumerWidget que representa la aplicación principal.
class MainApp extends ConsumerWidget {
  const MainApp({super.key});
  // El método build() construye la interfaz de usuario de la aplicación.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Porra DAM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      routerConfig: goRouter,
    );
  }
}
