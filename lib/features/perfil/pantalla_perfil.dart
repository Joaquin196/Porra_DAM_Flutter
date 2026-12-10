import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:porra_dam/features/bienvenida/providers/alias_provider.dart';

class PantallaPerfil extends ConsumerStatefulWidget {
  const PantallaPerfil({super.key});

  @override
  ConsumerState<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends ConsumerState<PantallaPerfil> {
  late final TextEditingController _aliasController;
  late final TextEditingController _codigoController;

  @override
  void initState() {
    super.initState();
    final datos = ref.read(aliasProvider);
    _aliasController = TextEditingController(text: datos.alias);
    _codigoController = TextEditingController(text: datos.codigo);
  }

  @override
  void dispose() {
    _aliasController.dispose();
    _codigoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final datosActuales = ref.watch(aliasProvider);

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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Porra DAM',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Mi Perfil',
                    style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Alias actual: ${datosActuales.alias.isEmpty ? "Sin alias" : datosActuales.alias} · Grupo: ${datosActuales.codigo.isEmpty ? "Sin código" : datosActuales.codigo}',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EDITAR ALIAS',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        TextField(
                          controller: _aliasController,
                          decoration: const InputDecoration(
                            hintText: 'Nuevo alias',
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'EDITAR CÓDIGO DEL GRUPO',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        TextField(
                          controller: _codigoController,
                          decoration: const InputDecoration(
                            hintText: 'Nuevo código',
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              final nuevoAlias = _aliasController.text.trim();
                              final nuevoCodigo = _codigoController.text.trim();

                              if (nuevoAlias.isEmpty || nuevoCodigo.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('El alias y el código no pueden estar vacíos'),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                                return;
                              }

                              ref.read(aliasProvider.notifier).guardarDatos(
                                    alias: nuevoAlias,
                                    codigo: nuevoCodigo,
                                  );

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Datos personales actualizados')),
                              );
                            },
                            child: const Text(
                              'Guardar cambios',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ),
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
    );
  }
}