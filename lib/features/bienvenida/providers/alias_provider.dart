import 'package:flutter_riverpod/flutter_riverpod.dart';

// Usamos este provider para no tener que pasar el alias por parámetros entre pantallas.
class AliasNotifier extends Notifier<String> {
  @override
  String build() => '';

  void cambiar(String nuevoAlias) {
    state = nuevoAlias.trim();
  }
}

final aliasProvider = NotifierProvider<AliasNotifier, String>(AliasNotifier.new);