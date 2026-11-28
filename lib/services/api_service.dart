import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/reporte_mascota.dart';

class ApiException implements Exception {
  final String mensaje;
  ApiException(this.mensaje);
  @override
  String toString() => mensaje;
}

class ApiService {
  ApiService._();

  /// - Emulador Android:   http://10.0.2.2:3000
  /// - Teléfono físico:    http://<IP-de-tu-PC>:3000  (misma red Wi-Fi)
  static const String baseUrl = 'http://192.168.56.1:3000';

  static const _tiempoMaximo = Duration(seconds: 20);
  static const _cabeceras = {'Content-Type': 'application/json'};

  /// GET /api/reportes
  static Future<List<ReporteMascota>> obtenerReportes() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/api/reportes'))
          .timeout(_tiempoMaximo);
      if (res.statusCode != 200) {
        throw ApiException('El servidor respondió ${res.statusCode}.');
      }
      final datos = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      return datos
          .map((e) => ReporteMascota.fromJson(e as Map<String, dynamic>))
          .toList();
    } on SocketException {
      throw ApiException('No se pudo conectar con el servidor. '
          'Revisa que esté encendido y la IP configurada.');
    } on TimeoutException {
      throw ApiException('El servidor tardó demasiado en responder.');
    } on FormatException {
      throw ApiException('La respuesta del servidor no es válida.');
    }
  }

  /// POST /api/reportes
  static Future<void> crearReporte(ReporteMascota reporte) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/api/reportes'),
            headers: _cabeceras,
            body: jsonEncode(reporte.toJson()),
          )
          .timeout(_tiempoMaximo);
      if (res.statusCode != 200 && res.statusCode != 201) {
        String detalle = '';
        try {
          detalle = (jsonDecode(utf8.decode(res.bodyBytes))
                  as Map<String, dynamic>)['error']
              .toString();
        } catch (_) {}
        throw ApiException(
            'No se pudo enviar el reporte (${res.statusCode}). $detalle');
      }
    } on SocketException {
      throw ApiException('No se pudo conectar con el servidor.');
    } on TimeoutException {
      throw ApiException('El servidor tardó demasiado en responder.');
    }
  }
}
