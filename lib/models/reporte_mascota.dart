import 'dart:convert';
import 'dart:typed_data';

class ReporteMascota {
  final int? id;
  final String nombreMascota;
  final String descripcion;
  final int recompensa;
  final bool llevaCollar;
  final DateTime fechaExtravio;
  final String? foto; // Base64 (con o sin prefijo data:) o URL http(s)
  final double? latitud;
  final double? longitud;
  final String nombreContacto;
  final String telefonoContacto;
  final DateTime? fechaRegistro;

  ReporteMascota({
    this.id,
    required this.nombreMascota,
    required this.descripcion,
    required this.recompensa,
    required this.llevaCollar,
    required this.fechaExtravio,
    this.foto,
    this.latitud,
    this.longitud,
    this.nombreContacto = '',
    this.telefonoContacto = '',
    this.fechaRegistro,
  });

  factory ReporteMascota.fromJson(Map<String, dynamic> json) {
    return ReporteMascota(
      id: (json['id'] as num?)?.toInt(),
      nombreMascota: (json['nombre_mascota'] ?? '').toString(),
      descripcion: (json['descripcion'] ?? '').toString(),
      recompensa: (json['recompensa'] as num?)?.toInt() ??
          int.tryParse('${json['recompensa']}') ??
          0,
      llevaCollar: json['lleva_collar'] == true,
      fechaExtravio:
          DateTime.tryParse('${json['fecha_extravio']}') ?? DateTime.now(),
      foto: json['foto_base64'] as String?,
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
      nombreContacto: (json['nombre_contacto'] ?? '').toString(),
      telefonoContacto: (json['telefono_contacto'] ?? '').toString(),
      fechaRegistro: DateTime.tryParse('${json['fecha_registro']}'),
    );
  }

  /// JSON para el POST (el id y la fecha de registro los asigna PostgreSQL).
  Map<String, dynamic> toJson() => {
        'nombre_mascota': nombreMascota,
        'descripcion': descripcion,
        'recompensa': recompensa,
        'lleva_collar': llevaCollar,
        'fecha_extravio': _fechaIso(fechaExtravio),
        'foto_base64': foto,
        'latitud': latitud,
        'longitud': longitud,
        'nombre_contacto': nombreContacto,
        'telefono_contacto': telefonoContacto,
      };

  // ---- Imagen ---------------------------------------------------------

  bool get fotoEsUrl {
    final f = foto;
    return f != null && (f.startsWith('http://') || f.startsWith('https://'));
  }

  Uint8List? _bytes;
  bool _decodificada = false;

  /// Bytes decodificados de la foto Base64 (se calculan una sola vez).
  Uint8List? get fotoBytes {
    if (_decodificada) return _bytes;
    _decodificada = true;
    final f = foto;
    if (f == null || f.isEmpty || fotoEsUrl) return null;
    try {
      final limpio = f.contains(',') ? f.split(',').last : f;
      _bytes = base64Decode(limpio.trim());
    } on FormatException {
      _bytes = null;
    }
    return _bytes;
  }

  // ---- Textos de apoyo para la UI ------------------------------------

  static const _meses = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];

  static String _fechaIso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String formatearFecha(DateTime d) =>
      '${d.day} ${_meses[d.month - 1]} ${d.year}';

  String get fechaCorta => formatearFecha(fechaExtravio);

  String get recompensaTexto =>
      recompensa > 0 ? '\$$recompensa MXN' : 'Sin recompensa';

  bool get tieneUbicacion => latitud != null && longitud != null;

  String get ubicacionTexto => tieneUbicacion
      ? '${latitud!.toStringAsFixed(5)}, ${longitud!.toStringAsFixed(5)}'
      : 'Ubicación no registrada';
}
