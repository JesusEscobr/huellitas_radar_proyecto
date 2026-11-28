import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/reporte_mascota.dart';
import '../theme/colores.dart';
import '../widgets/foto_reporte.dart';

/// Pantalla 3: recibe el objeto [ReporteMascota] completo desde el muro.
class DetalleScreen extends StatelessWidget {
  const DetalleScreen({super.key, required this.reporte});

  final ReporteMascota reporte;

  @override
  Widget build(BuildContext context) {
    final r = reporte;
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 380,
            pinned: true,
            stretch: true,
            backgroundColor: Colores.marino,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colores.velo,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.white, size: 18),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  FotoReporte(reporte: r),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.fromRGBO(15, 23, 42, 0.45),
                          Colors.transparent,
                          Color.fromRGBO(15, 23, 42, 0.30),
                        ],
                        stops: [0, 0.5, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Tarjeta superpuesta con esquinas superiores redondeadas.
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(30),
              child: Container(
                height: 30,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(r.nombreMascota,
                            style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                                color: Colores.marino)),
                      ),
                      _ChipDetalle(
                        icono: r.llevaCollar
                            ? Icons.verified_rounded
                            : Icons.do_not_disturb_alt_rounded,
                        texto: r.llevaCollar ? 'Con collar' : 'Sin collar',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: Colores.gradienteBoton,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.payments_outlined,
                            color: Colores.cieloClaro, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          r.recompensa > 0
                              ? 'Recompensa ${r.recompensaTexto}'
                              : 'Sin recompensa',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _Titulo('Descripción'),
                  const SizedBox(height: 8),
                  Text(
                    r.descripcion.isEmpty ? 'Sin descripción.' : r.descripcion,
                    style: const TextStyle(
                        color: Colores.gris, height: 1.5, fontSize: 15),
                  ),
                  const SizedBox(height: 26),
                  const _Titulo('Ficha técnica'),
                  const SizedBox(height: 12),
                  _FilaFicha(
                    icono: Icons.event_rounded,
                    etiqueta: 'Fecha de extravío',
                    valor: r.fechaCorta,
                  ),
                  _FilaFicha(
                    icono: Icons.sell_rounded,
                    etiqueta: 'Collar o placa',
                    valor: r.llevaCollar ? 'Sí lleva' : 'No lleva',
                  ),
                  _FilaFicha(
                    icono: Icons.location_on_rounded,
                    etiqueta: 'Ubicación GPS',
                    valor: r.ubicacionTexto,
                  ),
                  if (r.fechaRegistro != null)
                    _FilaFicha(
                      icono: Icons.schedule_rounded,
                      etiqueta: 'Reporte publicado',
                      valor: ReporteMascota.formatearFecha(
                          r.fechaRegistro!.toLocal()),
                    ),
                  const SizedBox(height: 22),
                  _TarjetaReportante(reporte: r),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Text(texto,
      style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.w800, color: Colores.marino));
}

class _ChipDetalle extends StatelessWidget {
  const _ChipDetalle({required this.icono, required this.texto});
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colores.azulPalido,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 15, color: Colores.cobaltoClaro),
          const SizedBox(width: 5),
          Text(texto,
              style: const TextStyle(
                  color: Colores.cobalto,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5)),
        ],
      ),
    );
  }
}

class _FilaFicha extends StatelessWidget {
  const _FilaFicha({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });
  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colores.azulPalido,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icono, color: Colores.cobaltoClaro, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(etiqueta,
                    style: const TextStyle(color: Colores.gris, fontSize: 12.5)),
                const SizedBox(height: 2),
                Text(valor,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: Colores.marino)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaReportante extends StatelessWidget {
  const _TarjetaReportante({required this.reporte});
  final ReporteMascota reporte;

  @override
  Widget build(BuildContext context) {
    final nombre = reporte.nombreContacto.isEmpty
        ? 'Reportante anónimo'
        : reporte.nombreContacto;
    final telefono = reporte.telefonoContacto;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: Colores.gradienteHeader,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
              color: Color.fromRGBO(29, 78, 216, 0.25),
              blurRadius: 24,
              offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.campaign_rounded, color: Colores.cieloClaro, size: 20),
              SizedBox(width: 8),
              Text('¿La viste? Contacta al reportante',
                  style: TextStyle(
                      color: Colores.cieloClaro,
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                    color: Colores.vidrio, shape: BoxShape.circle),
                child: const Icon(Icons.person_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nombre,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(telefono.isEmpty ? 'Sin teléfono' : telefono,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 15)),
                  ],
                ),
              ),
            ],
          ),
          if (telefono.isNotEmpty) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: telefono));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Teléfono copiado')),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copiar teléfono'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colores.vidrioBorde),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
