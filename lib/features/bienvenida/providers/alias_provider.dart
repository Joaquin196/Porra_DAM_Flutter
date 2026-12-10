import 'package:flutter_riverpod/flutter_riverpod.dart';

class DatosUsuario {
  final String alias;
  final String codigo;

  const DatosUsuario({
    this.alias = '',
    this.codigo = '',
  });

  DatosUsuario copyWith({
    String? alias,
    String? codigo,
  }) {
    return DatosUsuario(
      alias: alias ?? this.alias,
      codigo: codigo ?? this.codigo,
    );
  }
}

class AliasNotifier extends Notifier<DatosUsuario> {
  @override
  DatosUsuario build() => const DatosUsuario();

  void guardarDatos({required String alias, required String codigo}) {
    state = DatosUsuario(
      alias: alias.trim(),
      codigo: codigo.trim(),
    );
  }

  void cambiarAlias(String nuevoAlias) {
    state = state.copyWith(alias: nuevoAlias.trim());
  }

  void cambiarCodigo(String nuevoCodigo) {
    state = state.copyWith(codigo: nuevoCodigo.trim());
  }
}

final aliasProvider = NotifierProvider<AliasNotifier, DatosUsuario>(AliasNotifier.new);