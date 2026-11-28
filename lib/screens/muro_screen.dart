import 'package:flutter/material.dart';

import '../models/reporte_mascota.dart';
import '../services/api_service.dart';
import '../theme/colores.dart';
import '../widgets/foto_reporte.dart';
import '../widgets/perfil_sheet.dart';
import 'detalle_screen.dart';
import 'nuevo_reporte_screen.dart';

class MuroScreen extends StatefulWidget {
  const MuroScreen({super.key});

  @override
  State<MuroScreen> createState() => _MuroScreenState();
}

class _MuroScreenState extends State<MuroScreen> {
  static const _filtros = [
    'Todos',
    'Con collar',
    'Sin collar',
    'Con recompensa',
    'Última semana',
  ];

  List<ReporteMascota> _reportes = [];
  bool _cargando = true;
  String? _error;
  int _filtro = 0;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final datos = await ApiService.obtenerReportes();
      if (!mounted) return;
      setState(() => _reportes = datos);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } catch (e) {
      if (mounted) setState(() => _error = 'Error inesperado: $e');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  List<ReporteMascota> get _filtrados {
    final hoy = DateTime.now();
    return _reportes.where((r) {
      switch (_filtro) {
        case 1:
          return r.llevaCollar;
        case 2:
          return !r.llevaCollar;
        case 3:
          return r.recompensa > 0;
        case 4:
          return hoy.difference(r.fechaExtravio).inDays <= 7;
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _nuevoReporte() async {
    final creado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const NuevoReporteScreen()),
    );
    if (creado == true) _cargar();
  }

  void _abrirDetalle(ReporteMascota r) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetalleScreen(reporte: r)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.fondo,
      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          gradient: Colores.gradienteBoton,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
                color: Color.fromRGBO(29, 78, 216, 0.35),
                blurRadius: 20,
                offset: Offset(0, 8)),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _nuevoReporte,
          backgroundColor: Colors.transparent,
          elevation: 0,
          focusElevation: 0,
          hoverElevation: 0,
          highlightElevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: const Icon(Icons.add_location_alt_rounded, color: Colors.white),
          label: const Text('Nuevo reporte',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
      ),
      body: RefreshIndicator(
        color: Colores.cobalto,
        edgeOffset: MediaQuery.of(context).padding.top + 8,
        onRefresh: _cargar,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _encabezado(context)),
            SliverToBoxAdapter(child: _barraFiltros()),
            ..._contenido(),
          ],
        ),
      ),
    );
  }

  // ---- Encabezado ----------------------------------------------------

  Widget _encabezado(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          22, MediaQuery.of(context).padding.top + 16, 22, 28),
      decoration: const BoxDecoration(
        gradient: Colores.gradienteHeader,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colores.vidrio,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.radar_rounded,
                    color: Colores.cieloClaro, size: 28),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Huellitas Radar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    )),
              ),
              _BotonVidrio(
                  icono: Icons.refresh_rounded,
                  alPresionar: _cargando ? null : _cargar),
              const SizedBox(width: 8),
              _PildoraPerfil(alPresionar: () => mostrarPerfilSheet(context)),
            ],
          ),
          const SizedBox(height: 22),
          const Text('Red comunitaria de\nmascotas extraviadas',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  height: 1.25,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colores.vidrio,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.pets_rounded,
                    size: 15, color: Colores.cieloClaro),
                const SizedBox(width: 6),
                Text('${_reportes.length} reportes activos',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---- Filtros (barra horizontal desplazable) -------------------------

  Widget _barraFiltros() {
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        itemCount: _filtros.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final activo = i == _filtro;
          return GestureDetector(
            onTap: () => setState(() => _filtro = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: activo ? Colores.gradienteBoton : null,
                color: activo ? null : Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: Colores.sombraSuave,
              ),
              child: Text(
                _filtros[i],
                style: TextStyle(
                  color: activo ? Colors.white : Colores.marino,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---- Contenido principal --------------------------------------------

  List<Widget> _contenido() {
    if (_cargando && _reportes.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator(color: Colores.cobalto)),
        ),
      ];
    }

    if (_error != null && _reportes.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Estado(
            icono: Icons.cloud_off_rounded,
            titulo: 'Sin conexión',
            mensaje: _error!,
            accion: 'Reintentar',
            alAccionar: _cargar,
          ),
        ),
      ];
    }

    final lista = _filtrados;
    if (lista.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Estado(
            icono: Icons.search_off_rounded,
            titulo: 'Nada por aquí',
            mensaje: 'No hay reportes que coincidan con este filtro.',
            accion: 'Ver todos',
            alAccionar: () => setState(() => _filtro = 0),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => _TarjetaReporte(
              reporte: lista[i],
              alPresionar: () => _abrirDetalle(lista[i]),
            ),
            childCount: lista.length,
          ),
        ),
      ),
    ];
  }
}

// ===========================================================================
//  Widgets auxiliares
// ===========================================================================

class _BotonVidrio extends StatelessWidget {
  const _BotonVidrio({required this.icono, required this.alPresionar});
  final IconData icono;
  final VoidCallback? alPresionar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: alPresionar,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colores.vidrio,
          shape: BoxShape.circle,
          border: Border.all(color: Colores.vidrioBorde),
        ),
        child: Icon(icono, color: Colors.white, size: 20),
      ),
    );
  }
}

class _PildoraPerfil extends StatelessWidget {
  const _PildoraPerfil({required this.alPresionar});
  final VoidCallback alPresionar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: alPresionar,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: Colores.vidrio,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colores.vidrioBorde),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_outline_rounded, color: Colors.white, size: 18),
            SizedBox(width: 6),
            Text('Mi Perfil',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _Estado extends StatelessWidget {
  const _Estado({
    required this.icono,
    required this.titulo,
    required this.mensaje,
    required this.accion,
    required this.alAccionar,
  });
  final IconData icono;
  final String titulo;
  final String mensaje;
  final String accion;
  final VoidCallback alAccionar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
                color: Colores.azulPalido, shape: BoxShape.circle),
            child: Icon(icono, size: 40, color: Colores.cobaltoClaro),
          ),
          const SizedBox(height: 16),
          Text(titulo,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colores.marino)),
          const SizedBox(height: 6),
          Text(mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colores.gris, height: 1.35)),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: alAccionar,
            style: FilledButton.styleFrom(
              backgroundColor: Colores.cobalto,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(accion),
          ),
        ],
      ),
    );
  }
}

class _EtiquetaFlotante extends StatelessWidget {
  const _EtiquetaFlotante({
    required this.icono,
    required this.texto,
    this.destacada = false,
  });
  final IconData icono;
  final String texto;
  final bool destacada;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: destacada
            ? const Color.fromRGBO(29, 78, 216, 0.85)
            : Colores.velo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 15, color: Colores.cieloClaro),
          const SizedBox(width: 6),
          Text(texto,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _TarjetaReporte extends StatelessWidget {
  const _TarjetaReporte({required this.reporte, required this.alPresionar});
  final ReporteMascota reporte;
  final VoidCallback alPresionar;

  @override
  Widget build(BuildContext context) {
    final r = reporte;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: Colores.sombraSuave,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: alPresionar,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 200,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FotoReporte(reporte: r),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _EtiquetaFlotante(
                          icono: Icons.event_rounded, texto: r.fechaCorta),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: _EtiquetaFlotante(
                        icono: Icons.payments_outlined,
                        texto: r.recompensaTexto,
                        destacada: r.recompensa > 0,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(r.nombreMascota,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: Colores.marino)),
                        ),
                        const SizedBox(width: 8),
                        _ChipCollar(llevaCollar: r.llevaCollar),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(r.descripcion,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colores.gris, height: 1.4, fontSize: 14)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            size: 18, color: Colores.cielo),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(r.ubicacionTexto,
                              style: const TextStyle(
                                  color: Colores.cobalto,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                        ),
                        const Icon(Icons.arrow_forward_rounded,
                            size: 18, color: Colores.cobaltoClaro),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipCollar extends StatelessWidget {
  const _ChipCollar({required this.llevaCollar});
  final bool llevaCollar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: llevaCollar ? Colores.azulPalido : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            llevaCollar ? Icons.verified_rounded : Icons.do_not_disturb_alt_rounded,
            size: 14,
            color: llevaCollar ? Colores.cobaltoClaro : Colores.gris,
          ),
          const SizedBox(width: 4),
          Text(llevaCollar ? 'Con collar' : 'Sin collar',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: llevaCollar ? Colores.cobalto : Colores.gris)),
        ],
      ),
    );
  }
}
