import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../models/reporte_mascota.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import '../theme/colores.dart';
import '../widgets/perfil_sheet.dart';

class NuevoReporteScreen extends StatefulWidget {
  const NuevoReporteScreen({super.key});

  @override
  State<NuevoReporteScreen> createState() => _NuevoReporteScreenState();
}

class _NuevoReporteScreenState extends State<NuevoReporteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _recompensaCtrl = TextEditingController();
  final _picker = ImagePicker();

  bool _llevaCollar = false; // campo lógico
  DateTime _fechaExtravio = DateTime.now(); // selector de fecha

  Uint8List? _fotoBytes;
  String? _fotoBase64;
  double? _latitud;
  double? _longitud;

  PerfilUsuario _perfil = const PerfilUsuario();
  bool _capturandoFoto = false;
  bool _obteniendoGps = false;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    _recompensaCtrl.dispose();
    super.dispose();
  }

  void _mensaje(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _cargarPerfil() async {
    final perfil = await LocalStorageService.leerPerfil();
    if (mounted) setState(() => _perfil = perfil);
  }

  // ---- Gadget 1: cámara -----------------------------------------------

  Future<void> _tomarFoto() async {
    setState(() => _capturandoFoto = true);
    try {
      final imagen = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 50,
        maxWidth: 800,
      );
      if (imagen == null) return;
      final bytes = await imagen.readAsBytes();
      setState(() {
        _fotoBytes = bytes;
        _fotoBase64 = base64Encode(bytes);
      });
    } catch (e) {
      _mensaje('No se pudo abrir la cámara: $e');
    } finally {
      if (mounted) setState(() => _capturandoFoto = false);
    }
  }

  // ---- Gadget 2: GPS --------------------------------------------------

  Future<void> _obtenerUbicacion() async {
    setState(() => _obteniendoGps = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _mensaje('Activa el GPS de tu dispositivo para continuar.');
        return;
      }
      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied) {
        _mensaje('Necesitamos el permiso de ubicación para marcar el lugar.');
        return;
      }
      if (permiso == LocationPermission.deniedForever) {
        _mensaje('Permiso bloqueado. Habilítalo en Ajustes > Permisos.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      setState(() {
        _latitud = pos.latitude;
        _longitud = pos.longitude;
      });
    } catch (e) {
      _mensaje('No se pudo obtener la ubicación: $e');
    } finally {
      if (mounted) setState(() => _obteniendoGps = false);
    }
  }

  // ---- Selector de fecha ----------------------------------------------

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fechaExtravio,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      helpText: 'Fecha de extravío',
    );
    if (elegida != null) setState(() => _fechaExtravio = elegida);
  }

  // ---- Envío ----------------------------------------------------------

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      // Lee el archivo plano perfil_usuario.json justo antes de enviar.
      var perfil = await LocalStorageService.leerPerfil();
      if (perfil.estaVacio) {
        if (!mounted) return;
        final guardado = await mostrarPerfilSheet(context);
        if (!guardado) {
          _mensaje('Completa tu perfil para que puedan contactarte.');
          return;
        }
        perfil = await LocalStorageService.leerPerfil();
        if (mounted) setState(() => _perfil = perfil);
      }

      final reporte = ReporteMascota(
        nombreMascota: _nombreCtrl.text.trim(),
        descripcion: _descripcionCtrl.text.trim(),
        recompensa: int.tryParse(_recompensaCtrl.text.trim()) ?? 0,
        llevaCollar: _llevaCollar,
        fechaExtravio: _fechaExtravio,
        foto: _fotoBase64,
        latitud: _latitud,
        longitud: _longitud,
        nombreContacto: perfil.nombre,
        telefonoContacto: perfil.telefono,
      );

      await ApiService.crearReporte(reporte);
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      _mensaje(e.mensaje);
    } catch (e) {
      _mensaje('Error inesperado: $e');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  // ---- UI -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.fondo,
      body: Column(
        children: [
          _encabezado(context),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                children: [
                  _tarjetaPerfil(),
                  const SizedBox(height: 16),
                  _tarjetaFoto(),
                  const SizedBox(height: 16),
                  _Bloque(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nombreCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: decoracionCampo(
                              'Nombre de la mascota', Icons.pets_rounded),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Escribe el nombre de la mascota'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _descripcionCtrl,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: decoracionCampo(
                              'Descripción (raza, color, señas)',
                              Icons.notes_rounded),
                          validator: (v) => (v == null || v.trim().length < 10)
                              ? 'Describe a tu mascota (mín. 10 caracteres)'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _recompensaCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(7),
                          ],
                          decoration: decoracionCampo(
                            'Recompensa (opcional)',
                            Icons.payments_outlined,
                            prefijo: '\$ ',
                            ayuda: 'En pesos mexicanos',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Bloque(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: SwitchListTile(
                      value: _llevaCollar,
                      onChanged: (v) => setState(() => _llevaCollar = v),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      secondary: _IconoCaja(Icons.sell_rounded),
                      title: const Text('¿Lleva collar o placa?',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colores.marino)),
                      subtitle: Text(_llevaCollar
                          ? 'Sí, trae identificación'
                          : 'No trae identificación'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Bloque(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ListTile(
                      onTap: _elegirFecha,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      leading: _IconoCaja(Icons.event_rounded),
                      title: const Text('Fecha de extravío',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colores.marino)),
                      subtitle:
                          Text(ReporteMascota.formatearFecha(_fechaExtravio)),
                      trailing: const Icon(Icons.chevron_right_rounded,
                          color: Colores.cobaltoClaro),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _tarjetaGps(),
                  const SizedBox(height: 28),
                  _botonEnviar(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _encabezado(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.of(context).padding.top + 12, 22, 24),
      decoration: const BoxDecoration(
        gradient: Colores.gradienteHeader,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colores.vidrio,
                shape: BoxShape.circle,
                border: Border.all(color: Colores.vidrioBorde),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nuevo reporte',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 2),
                Text('Cada dato ayuda a que vuelva a casa',
                    style: TextStyle(color: Colores.cieloClaro, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaPerfil() {
    final vacio = _perfil.estaVacio;
    return _Bloque(
      child: Row(
        children: [
          _IconoCaja(Icons.person_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Reportas como',
                    style: TextStyle(color: Colores.gris, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  vacio
                      ? 'Aún no configuras tu perfil'
                      : '${_perfil.nombre} · ${_perfil.telefono}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: Colores.marino),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              if (await mostrarPerfilSheet(context)) _cargarPerfil();
            },
            child: Text(vacio ? 'Configurar' : 'Editar'),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaFoto() {
    final listo = _fotoBytes != null;
    return _TarjetaGadget(
      icono: Icons.photo_camera_rounded,
      titulo: listo ? 'Fotografía capturada' : 'Tomar fotografía',
      subtitulo: listo
          ? 'Toca para volver a tomarla'
          : 'Usa la cámara para mostrar a tu mascota',
      completado: listo,
      cargando: _capturandoFoto,
      alPresionar: _tomarFoto,
      extra: listo
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(_fotoBytes!,
                  height: 170, width: double.infinity, fit: BoxFit.cover),
            )
          : null,
    );
  }

  Widget _tarjetaGps() {
    final listo = _latitud != null && _longitud != null;
    return _TarjetaGadget(
      icono: Icons.my_location_rounded,
      titulo: listo ? 'Ubicación registrada' : 'Marcar ubicación GPS',
      subtitulo: listo
          ? '${_latitud!.toStringAsFixed(5)}, ${_longitud!.toStringAsFixed(5)}'
          : 'Última zona donde la viste',
      completado: listo,
      cargando: _obteniendoGps,
      alPresionar: _obtenerUbicacion,
    );
  }

  Widget _botonEnviar() {
    return Opacity(
      opacity: _enviando ? 0.7 : 1,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          height: 58,
          decoration: BoxDecoration(
            gradient: Colores.gradienteBoton,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Color.fromRGBO(29, 78, 216, 0.30),
                  blurRadius: 18,
                  offset: Offset(0, 8)),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _enviando ? null : _enviar,
            child: Center(
              child: _enviando
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.6, color: Colors.white))
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.send_rounded, color: Colors.white, size: 20),
                        SizedBox(width: 10),
                        Text('Publicar reporte',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
//  Widgets auxiliares del formulario
// ===========================================================================

class _Bloque extends StatelessWidget {
  const _Bloque({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: Colores.sombraSuave,
      ),
      child: child,
    );
  }
}

class _IconoCaja extends StatelessWidget {
  const _IconoCaja(this.icono);
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colores.azulPalido,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icono, color: Colores.cobaltoClaro, size: 22),
    );
  }
}

class _TarjetaGadget extends StatelessWidget {
  const _TarjetaGadget({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.completado,
    required this.cargando,
    required this.alPresionar,
    this.extra,
  });

  final IconData icono;
  final String titulo;
  final String subtitulo;
  final bool completado;
  final bool cargando;
  final VoidCallback alPresionar;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: cargando ? null : alPresionar,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: completado ? Colores.azulPalido : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: completado ? Colores.cielo : Colors.transparent,
              width: 1.6,
            ),
            boxShadow: Colores.sombraSuave,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: completado ? Colores.gradienteBoton : null,
                      color: completado ? null : Colores.azulPalido,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icono,
                        color: completado ? Colors.white : Colores.cobaltoClaro),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titulo,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15.5,
                                color: Colores.marino)),
                        const SizedBox(height: 2),
                        Text(subtitulo,
                            style: const TextStyle(
                                color: Colores.gris, fontSize: 13)),
                      ],
                    ),
                  ),
                  if (cargando)
                    const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colores.cobalto))
                  else
                    Icon(
                      completado
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                      color: completado ? Colores.cobalto : Colores.cieloClaro,
                    ),
                ],
              ),
              if (extra != null) ...[
                const SizedBox(height: 14),
                extra!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
