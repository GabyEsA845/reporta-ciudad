import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../../data/services/ubicacion_service.dart';
import '../viewmodels/reportes_viewmodel.dart';
import '../widgets/selector_ubicacion.dart';

/// Formulario para registrar un nuevo problema urbano.
/// La ubicación se toma del GPS o se marca tocando el mapa.
class NuevoReporteView extends StatefulWidget {
  const NuevoReporteView({super.key});

  @override
  State<NuevoReporteView> createState() => _NuevoReporteViewState();
}

class _NuevoReporteViewState extends State<NuevoReporteView> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  CategoriaReporte _categoria = CategoriaReporte.bache;
  Coordenadas? _ubicacion;
  String? _errorUbicacion;

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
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
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Reporte guardado.' : vm.error ?? 'Error al guardar.'),
    ));
    if (ok) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final guardando = context.watch<ReportesViewModel>().guardando;
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo reporte')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(labelText: 'Título'),
              maxLength: 60,
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'El título debe tener al menos 5 caracteres.'
                  : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<CategoriaReporte>(
              initialValue: _categoria,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: CategoriaReporte.values
                  .map((c) =>
                      DropdownMenuItem(value: c, child: Text(c.etiqueta)))
                  .toList(),
              onChanged: (c) => setState(() => _categoria = c!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 4,
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Describe el problema (mínimo 10 caracteres).'
                  : null,
            ),
            const SizedBox(height: 16),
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
              onPressed: guardando ? null : _guardar,
              icon: guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: const Text('Guardar reporte'),
            ),
          ],
        ),
      ),
    );
  }
}
