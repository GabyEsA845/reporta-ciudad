import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../data/services/ubicacion_service.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/reportes_viewmodel.dart';
import '../widgets/categoria_estilo.dart';
import '../widgets/selector_ubicacion.dart';

/// Formulario para registrar un nuevo problema urbano: datos, foto
/// (se sube a Cloudinary) y ubicación (GPS o punto en el mapa).
class NuevoReporteView extends StatefulWidget {
  const NuevoReporteView({super.key});

  @override
  State<NuevoReporteView> createState() => _NuevoReporteViewState();
}

class _NuevoReporteViewState extends State<NuevoReporteView> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _picker = ImagePicker();
  CategoriaReporte _categoria = CategoriaReporte.bache;
  Coordenadas? _ubicacion;
  String? _errorUbicacion;
  File? _foto;

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirFoto(ImageSource origen) async {
    try {
      final x = await _picker.pickImage(
        source: origen,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80, // reduce el tamaño antes de subir
      );
      if (x != null) setState(() => _foto = File(x.path));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No se pudo abrir la cámara o la galería.'),
      ));
    }
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState!.validate();
    setState(() => _errorUbicacion =
        _ubicacion == null ? 'Marca la ubicación del problema.' : null);
    if (!formOk || _ubicacion == null) return;
    final vm = context.read<ReportesViewModel>();
    final ok = await vm.crearReporte(
      titulo: _tituloCtrl.text,
      descripcion: _descCtrl.text,
      categoria: _categoria,
      latitud: _ubicacion!.latitud,
      longitud: _ubicacion!.longitud,
      usuarioId: context.read<AuthViewModel>().usuarioId!,
      foto: _foto,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? vm.aviso ?? 'Reporte publicado.'
          : vm.error ?? 'Error al guardar.'),
    ));
    if (ok) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportesViewModel>();
    return PopScope(
      canPop: !vm.guardando,
      child: Scaffold(
        appBar: AppBar(title: const Text('Nuevo reporte')),
        body: AbsorbPointer(
          absorbing: vm.guardando,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SeccionFoto(
                  foto: _foto,
                  disponible: vm.fotosDisponibles,
                  alElegir: _elegirFoto,
                  alQuitar: () => setState(() => _foto = null),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tituloCtrl,
                  decoration: const InputDecoration(labelText: 'Título'),
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'El título debe tener al menos 5 caracteres.'
                      : null,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<CategoriaReporte>(
                  initialValue: _categoria,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: CategoriaReporte.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Row(children: [
                              Icon(c.icono, color: c.color, size: 20),
                              const SizedBox(width: 8),
                              Text(c.etiqueta),
                            ]),
                          ))
                      .toList(),
                  onChanged: (c) => setState(() => _categoria = c!),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                  maxLines: 4,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Describe el problema (mínimo 10 caracteres).'
                      : null,
                ),
                const SizedBox(height: 8),
                SelectorUbicacion(
                  valor: _ubicacion,
                  errorTexto: _errorUbicacion,
                  alCambiar: (c) => setState(() {
                    _ubicacion = c;
                    _errorUbicacion = null;
                  }),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: vm.guardando ? null : _guardar,
                  icon: vm.guardando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send),
                  label: Text(vm.etapa ?? 'Publicar reporte'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SeccionFoto extends StatelessWidget {
  const _SeccionFoto({
    required this.foto,
    required this.disponible,
    required this.alElegir,
    required this.alQuitar,
  });

  final File? foto;
  final bool disponible;
  final void Function(ImageSource) alElegir;
  final VoidCallback alQuitar;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (!disponible) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.no_photography_outlined),
          title: Text('Fotos no disponibles'),
          subtitle: Text('Falta configurar Cloudinary en env.json.'),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 200,
            color: cs.surfaceContainerHighest,
            child: foto == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined,
                          size: 48, color: cs.onSurfaceVariant),
                      const SizedBox(height: 8),
                      const Text('Agrega una foto del problema (opcional)'),
                    ],
                  )
                : Stack(fit: StackFit.expand, children: [
                    Image.file(foto!, fit: BoxFit.cover),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton.filledTonal(
                        tooltip: 'Quitar foto',
                        onPressed: alQuitar,
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ]),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => alElegir(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Cámara'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => alElegir(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Galería'),
            ),
          ),
        ]),
      ],
    );
  }
}
