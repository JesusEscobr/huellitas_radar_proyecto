import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

// ---------------------------------------------------------------------------
//  Configuración (se puede sobreescribir con variables de entorno)
//    DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASS
// ---------------------------------------------------------------------------
String _env(String clave, String porDefecto) =>
    Platform.environment[clave] ?? porDefecto;

late final Pool _pool;

const _columnas = """
  id, nombre_mascota, descripcion, recompensa, lleva_collar,
  to_char(fecha_extravio, 'YYYY-MM-DD') AS fecha_extravio,
  foto_base64, latitud, longitud, nombre_contacto, telefono_contacto,
  fecha_registro
""";

// ---------------------------------------------------------------------------
//  Utilidades HTTP
// ---------------------------------------------------------------------------
const _cabecerasCors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept, Authorization',
};

Middleware corsMiddleware() => (Handler interno) => (Request req) async {
      if (req.method == 'OPTIONS') {
        return Response.ok('', headers: _cabecerasCors);
      }
      final res = await interno(req);
      return res.change(headers: _cabecerasCors);
    };

Object? _serializar(Object? o) =>
    o is DateTime ? o.toIso8601String() : o.toString();

Response _json(Object datos, {int status = 200}) => Response(
      status,
      body: jsonEncode(datos, toEncodable: _serializar),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

String _texto(Map<String, dynamic> m, String k) =>
    (m[k]?.toString() ?? '').trim();

double? _decimal(Map<String, dynamic> m, String k) {
  final v = m[k];
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '');
}

// ---------------------------------------------------------------------------
//  Handlers
// ---------------------------------------------------------------------------
Future<Response> _salud(Request req) async {
  try {
    await _pool.execute('SELECT 1');
    return _json({'estado': 'ok', 'base_de_datos': 'conectada'});
  } catch (e) {
    return _json({'estado': 'error', 'detalle': '$e'}, status: 500);
  }
}

Future<Response> _listar(Request req) async {
  try {
    final resultado = await _pool.execute(
      'SELECT $_columnas FROM reportes_mascotas '
      'ORDER BY fecha_registro DESC, id DESC',
    );
    final lista = resultado.map((fila) => fila.toColumnMap()).toList();
    return _json(lista);
  } catch (e) {
    return _json(
      {'error': 'No se pudo consultar la base de datos', 'detalle': '$e'},
      status: 500,
    );
  }
}

Future<Response> _crear(Request req) async {
  late final Map<String, dynamic> body;
  try {
    final decodificado = jsonDecode(await req.readAsString());
    if (decodificado is! Map<String, dynamic>) {
      throw const FormatException('El cuerpo debe ser un objeto JSON');
    }
    body = decodificado;
  } on FormatException catch (e) {
    return _json({'error': 'JSON inválido', 'detalle': e.message}, status: 400);
  }

  final nombre = _texto(body, 'nombre_mascota');
  final fecha = _texto(body, 'fecha_extravio');
  if (nombre.isEmpty) {
    return _json({'error': 'nombre_mascota es obligatorio'}, status: 400);
  }
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(fecha)) {
    return _json({'error': 'fecha_extravio debe tener formato YYYY-MM-DD'},
        status: 400);
  }

  final recompensa = int.tryParse(_texto(body, 'recompensa')) ?? 0;
  final foto = _texto(body, 'foto_base64');

  try {
    final resultado = await _pool.execute(
      Sql.named("""
        INSERT INTO reportes_mascotas
          (nombre_mascota, descripcion, recompensa, lleva_collar,
           fecha_extravio, foto_base64, latitud, longitud,
           nombre_contacto, telefono_contacto)
        VALUES
          (@nombre, @descripcion, @recompensa, @collar,
           CAST(@fecha:text AS date), @foto, @lat, @lng,
           @contacto, @telefono)
        RETURNING $_columnas
      """),
      parameters: {
        'nombre': nombre,
        'descripcion': _texto(body, 'descripcion'),
        'recompensa': recompensa < 0 ? 0 : recompensa,
        'collar': body['lleva_collar'] == true,
        'fecha': fecha,
        'foto': foto.isEmpty ? null : foto,
        'lat': _decimal(body, 'latitud'),
        'lng': _decimal(body, 'longitud'),
        'contacto': _texto(body, 'nombre_contacto'),
        'telefono': _texto(body, 'telefono_contacto'),
      },
    );
    return _json(resultado.first.toColumnMap(), status: 201);
  } catch (e) {
    return _json(
      {'error': 'No se pudo guardar el reporte', 'detalle': '$e'},
      status: 500,
    );
  }
}

// ---------------------------------------------------------------------------
//  Arranque
// ---------------------------------------------------------------------------
Future<void> main() async {
  _pool = Pool.withEndpoints(
    [
      Endpoint(
        host: _env('DB_HOST', 'localhost'),
        port: int.parse(_env('DB_PORT', '5432')),
        database: _env('DB_NAME', 'huellitas_db'),
        username: _env('DB_USER', 'postgres'),
        password: _env('DB_PASS', 'postgres'),
      ),
    ],
    settings: PoolSettings(maxConnectionCount: 5, sslMode: SslMode.disable),
  );

  final router = Router()
    ..get('/api/salud', _salud)
    ..get('/api/reportes', _listar)
    ..post('/api/reportes', _crear);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsMiddleware())
      .addHandler(router.call);

  final servidor = await io.serve(handler, InternetAddress.anyIPv4, 3000);
  print('Huellitas API escuchando en http://${servidor.address.host}:${servidor.port}');
}
