import 'package:flutter/material.dart';

/// Paleta y estilos compartidos de Huellitas Radar.
class Colores {
  Colores._();

  static const fondo = Color(0xFFF4F7FB);
  static const marino = Color(0xFF0F172A);
  static const azulProfundo = Color(0xFF1E3A8A);
  static const cobalto = Color(0xFF1D4ED8);
  static const cobaltoClaro = Color(0xFF2563EB);
  static const cielo = Color(0xFF38BDF8);
  static const cieloClaro = Color(0xFF7DD3FC);
  static const azulPalido = Color(0xFFEFF6FF);
  static const gris = Color(0xFF64748B);

  static const sombra = Color.fromRGBO(15, 23, 42, 0.06);
  static const vidrio = Color.fromRGBO(255, 255, 255, 0.18);
  static const vidrioBorde = Color.fromRGBO(255, 255, 255, 0.35);
  static const velo = Color.fromRGBO(15, 23, 42, 0.55);

  static const gradienteHeader = LinearGradient(
    colors: [marino, azulProfundo, cobaltoClaro],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradienteBoton = LinearGradient(
    colors: [cobalto, cobaltoClaro],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const sombraSuave = [
    BoxShadow(color: sombra, blurRadius: 24, offset: Offset(0, 10)),
  ];
}

/// Decoración uniforme para los campos de texto de los formularios.
InputDecoration decoracionCampo(
  String etiqueta,
  IconData icono, {
  String? prefijo,
  String? ayuda,
}) {
  OutlineInputBorder borde(Color color, [double ancho = 0]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: ancho == 0
            ? BorderSide.none
            : BorderSide(color: color, width: ancho),
      );

  return InputDecoration(
    labelText: etiqueta,
    helperText: ayuda,
    prefixText: prefijo,
    prefixIcon: Icon(icono, color: Colores.cobaltoClaro),
    filled: true,
    fillColor: Colores.fondo,
    labelStyle: const TextStyle(color: Colores.gris),
    border: borde(Colors.transparent),
    enabledBorder: borde(Colors.transparent),
    focusedBorder: borde(Colores.cobaltoClaro, 1.6),
    errorBorder: borde(const Color(0xFFEF4444), 1.2),
    focusedErrorBorder: borde(const Color(0xFFEF4444), 1.6),
  );
}
