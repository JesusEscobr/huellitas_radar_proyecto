import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class PerfilUsuario {
  final String nombre;
  final String telefono;
  const PerfilUsuario({this.nombre = '', this.telefono = ''});

  bool get estaVacio => nombre.trim().isEmpty || telefono.trim().isEmpty;

  Map<String, dynamic> toJson() => {'nombre': nombre, 'telefono': telefono};

  factory PerfilUsuario.fromJson(Map<String, dynamic> json) => PerfilUsuario(
        nombre: (json['nombre'] ?? '').toString(),
        telefono: (json['telefono'] ?? '').toString(),
      );
}

/// Archivo plano local `perfil_usuario.json` en el directorio de documentos.
class LocalStorageService {
  LocalStorageService._();

  static const _nombreArchivo = 'perfil_usuario.json';

  static Future<File> _archivo() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_nombreArchivo');
  }

  static Future<PerfilUsuario> leerPerfil() async {
    try {
      final archivo = await _archivo();
      if (!await archivo.exists()) return const PerfilUsuario();
      final contenido = await archivo.readAsString();
      return PerfilUsuario.fromJson(
          jsonDecode(contenido) as Map<String, dynamic>);
    } catch (_) {
      return const PerfilUsuario();
    }
  }

  static Future<void> guardarPerfil(PerfilUsuario perfil) async {
    final archivo = await _archivo();
    await archivo.writeAsString(jsonEncode(perfil.toJson()), flush: true);
  }
}
