import 'package:flutter/material.dart';

import '../models/reporte_mascota.dart';
import '../theme/colores.dart';

/// Muestra la foto del reporte (Base64 o URL) con respaldo si falla.
class FotoReporte extends StatelessWidget {
  const FotoReporte({super.key, required this.reporte, this.fit = BoxFit.cover});

  final ReporteMascota reporte;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (reporte.fotoEsUrl) {
      return Image.network(
        reporte.foto!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (_, hijo, progreso) =>
            progreso == null ? hijo : const _RespaldoFoto(cargando: true),
        errorBuilder: (_, __, ___) => const _RespaldoFoto(),
      );
    }

    final bytes = reporte.fotoBytes;
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const _RespaldoFoto(),
      );
    }
    return const _RespaldoFoto();
  }
}

class _RespaldoFoto extends StatelessWidget {
  const _RespaldoFoto({this.cargando = false});
  final bool cargando;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colores.cieloClaro, Colores.azulPalido],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: cargando
            ? const CircularProgressIndicator(color: Colores.cobalto)
            : const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.pets_rounded, size: 56, color: Colores.cobaltoClaro),
                  SizedBox(height: 8),
                  Text('Sin fotografía',
                      style: TextStyle(
                          color: Colores.azulProfundo,
                          fontWeight: FontWeight.w600)),
                ],
              ),
      ),
    );
  }
}
