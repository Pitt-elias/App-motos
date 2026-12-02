import 'package:flutter/material.dart';
// Importa el repositorio que se comunica con Cloud Firestore (capa data)
import '../../data/repositories/servicio_repository.dart';
// Importa el modelo de dominio (capa domain)
import '../../domain/entities/servicio_model.dart';

class ServicesDashboardPage extends StatefulWidget {
  const ServicesDashboardPage({super.key});

  @override
  State<ServicesDashboardPage> createState() => _ServicesDashboardPageState();
}

class _ServicesDashboardPageState extends State<ServicesDashboardPage> {
  // Instancia del repositorio para leer y escribir servicios en Firestore
  final ServicioRepository _servicioRepository = ServicioRepository();

  // Guarda qué categoría eligió el usuario en el filtro superior
  String _categoriaSeleccionada = 'Todas';

  // Interruptor temporal para mostrar u ocultar herramientas de administrador
  bool _esModoAdmin = false;

  // Guarda los IDs de los servicios marcados por el cliente para cotizar
  final List<String> _serviciosSeleccionadosIds = [];

  // Categorías disponibles para filtrar el catálogo
  final List<String> _categorias = [
    'Todas',
    'Frenos',
    'Escape',
    'Suspensión y estructura',
    'Carrocería y accesorios',
    'Sistema eléctrico e iluminación',
    'Motor',
    'Transmisión',
  ];

  // Agrega o quita un servicio de la selección actual
  void _alternarSeleccionServicio(String servicioId) {
    setState(() {
      if (_serviciosSeleccionadosIds.contains(servicioId)) {
        _serviciosSeleccionadosIds.remove(servicioId);
      } else {
        _serviciosSeleccionadosIds.add(servicioId);
      }
    });
  }

  // Abre el modal para CREAR o EDITAR un servicio en Firestore
  Future<void> _abrirFormularioServicio({
    ServicioModel? servicioExistente,
  }) async {
    final esEdicion = servicioExistente != null;

    final tituloController = TextEditingController(
      text: servicioExistente?.titulo ?? '',
    );
    final descripcionController = TextEditingController(
      text: servicioExistente?.descripcion ?? '',
    );
    final precioController = TextEditingController(
      text: servicioExistente != null
          ? servicioExistente.precioBase.toStringAsFixed(0)
          : '',
    );

    // Excluimos 'Todas' porque un servicio pertenece a una categoría específica
    final categoriasDisponibles =
        _categorias.where((c) => c != 'Todas').toList();

    String categoriaElegida = servicioExistente != null &&
            categoriasDisponibles.contains(servicioExistente.categoria)
        ? servicioExistente.categoria
        : categoriasDisponibles.first;

    bool variaCilindraje = servicioExistente?.variaPorCilindraje ?? false;
    bool guardando = false;
    String? mensajeError;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                esEdicion ? 'Editar servicio' : 'Agregar nuevo servicio',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: tituloController,
                      enabled: !guardando,
                      decoration: const InputDecoration(
                        labelText: 'Título del servicio *',
                        hintText: 'Ej. Cambio de pastillas de freno',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descripcionController,
                      enabled: !guardando,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        hintText: 'Detalle de lo que incluye el servicio',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: precioController,
                      enabled: !guardando,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Precio base *',
                        prefixText: '\$ ',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: categoriaElegida,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                      ),
                      items: categoriasDisponibles
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            ),
                          )
                          .toList(),
                      onChanged: guardando
                          ? null
                          : (valor) {
                              if (valor != null) {
                                setDialogState(() {
                                  categoriaElegida = valor;
                                });
                              }
                            },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Varía por cilindraje'),
                      value: variaCilindraje,
                      onChanged: guardando
                          ? null
                          : (valor) {
                              setDialogState(() {
                                variaCilindraje = valor;
                              });
                            },
                    ),
                    if (mensajeError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          mensajeError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: guardando
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: guardando
                      ? null
                      : () async {
                          final titulo = tituloController.text.trim();
                          final descripcion = descripcionController.text.trim();
                          final precio = double.tryParse(
                            precioController.text.replaceAll(',', '.').trim(),
                          );

                          // Validaciones básicas antes de enviar a Firestore
                          if (titulo.isEmpty) {
                            setDialogState(() {
                              mensajeError = 'Por favor escribe un título.';
                            });
                            return;
                          }
                          if (precio == null || precio < 0) {
                            setDialogState(() {
                              mensajeError = 'Ingresa un precio base válido.';
                            });
                            return;
                          }

                          // Bloquea el botón mientras se guarda y limpia errores previos
                            setDialogState(() {
                              guardando = true;
                              mensajeError = null;
                            });

                            try {
                              final modelo = ServicioModel(
                                id: servicioExistente?.id ?? '',
                                titulo: titulo,
                                descripcion: descripcion.isEmpty
                                    ? 'Servicio técnico a domicilio.'
                                    : descripcion,
                                precioBase: precio,
                                categoria: categoriaElegida,
                                duracionEstimadaMinutos:
                                    servicioExistente?.duracionEstimadaMinutos ?? 60,
                                variaPorCilindraje: variaCilindraje,
                              );

                              debugPrint('⏳ Enviando servicio a Firestore: ${modelo.toMap()}');

                              if (esEdicion) {
                                await _servicioRepository.actualizarServicio(modelo);
                              } else {
                                await _servicioRepository.crearServicio(modelo);
                              }

                              debugPrint('✅ Guardado completado en Firestore');

                              if (dialogContext.mounted) {
                                Navigator.of(dialogContext).pop();
                              }
                            } catch (e, stackTrace) {
                              debugPrint('❌ Error al guardar (${e.runtimeType}): $e');
                              debugPrint('$stackTrace');
                              setDialogState(() {
                                guardando = false;
                                mensajeError = 'Error (${e.runtimeType}): $e';
                              });
                            }
                        },
                  child: Text(
                    guardando
                        ? 'Guardando...'
                        : (esEdicion ? 'Guardar cambios' : 'Crear servicio'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    // Libera memoria de los controladores al cerrar el diálogo
    tituloController.dispose();
    descripcionController.dispose();
    precioController.dispose();
  }

  // Pide confirmación y elimina el documento del servicio en Firestore
  Future<void> _confirmarEliminarServicio(ServicioModel servicio) async {
    final bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar servicio'),
          content: Text(
            '¿Seguro que deseas eliminar "${servicio.titulo}" de la base de datos?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmado == true) {
      try {
        await _servicioRepository.eliminarServicio(servicio.id);
        setState(() {
          _serviciosSeleccionadosIds.remove(servicio.id);
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${servicio.titulo}" eliminado')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Escucha en tiempo real la colección 'servicios' desde Firestore
    return StreamBuilder<List<ServicioModel>>(
      stream: _servicioRepository.observarServicios(),
      builder: (context, snapshot) {
        final serviciosFirestore = snapshot.data ?? [];

        final totalBaseSeleccionado = serviciosFirestore
            .where((s) => _serviciosSeleccionadosIds.contains(s.id))
            .fold<double>(0, (suma, item) => suma + item.precioBase);

        final serviciosFiltrados = serviciosFirestore
            .where((s) =>
                _categoriaSeleccionada == 'Todas' ||
                s.categoria == _categoriaSeleccionada)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              _esModoAdmin
                  ? 'Catálogo de Servicios (Modo Admin)'
                  : 'Catálogo de Servicios',
            ),
            centerTitle: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilterChip(
                  avatar: Icon(
                    _esModoAdmin
                        ? Icons.admin_panel_settings
                        : Icons.person_outline,
                    size: 18,
                  ),
                  label: Text(_esModoAdmin ? 'Admin ON' : 'Modo Admin'),
                  selected: _esModoAdmin,
                  onSelected: (valor) {
                    setState(() {
                      _esModoAdmin = valor;
                    });
                  },
                ),
              ),
            ],
          ),
          floatingActionButton: _esModoAdmin
              ? FloatingActionButton.extended(
                  onPressed: () => _abrirFormularioServicio(),
                  icon: const Icon(Icons.add),
                  label: const Text('Nuevo servicio'),
                )
              : null,
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Chips horizontales para filtrar por categoría
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categorias.map((categoria) {
                      final seleccionada = _categoriaSeleccionada == categoria;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(categoria),
                          selected: seleccionada,
                          onSelected: (_) {
                            setState(() {
                              _categoriaSeleccionada = categoria;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Categoría activa: $_categoriaSeleccionada',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _construirListaServicios(snapshot, serviciosFiltrados),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _serviciosSeleccionadosIds.isEmpty
              ? null
              : Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_serviciosSeleccionadosIds.length} servicio(s) seleccionado(s)',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Subtotal base: \$${totalBaseSeleccionado.toStringAsFixed(0)}',
                          ),
                        ],
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Listo para pasar al formulario de solicitud y moto',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Continuar'),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _construirListaServicios(
    AsyncSnapshot<List<ServicioModel>> snapshot,
    List<ServicioModel> serviciosFiltrados,
  ) {
    if (snapshot.hasError) {
      return Center(
        child: Text(
          'Error al cargar servicios desde Firestore:\n${snapshot.error}',
          textAlign: TextAlign.center,
        ),
      );
    }

    if (snapshot.connectionState == ConnectionState.waiting &&
        !snapshot.hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    if (serviciosFiltrados.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No hay servicios registrados en esta categoría.'),
            const SizedBox(height: 12),
            if (!_esModoAdmin)
              const Text(
                'Activa "Modo Admin" arriba a la derecha para agregar el primero.',
                style: TextStyle(fontSize: 13),
              ),
          ],
        ),
      );
    }

    return ListView(
      children: serviciosFiltrados.map((servicio) {
        final estaSeleccionado =
            _serviciosSeleccionadosIds.contains(servicio.id);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: estaSeleccionado
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: ListTile(
            onTap: () => _alternarSeleccionServicio(servicio.id),
            leading: Checkbox(
              value: estaSeleccionado,
              onChanged: (_) => _alternarSeleccionServicio(servicio.id),
            ),
            title: Text(servicio.titulo),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${servicio.categoria} • ${servicio.descripcion}'),
                if (servicio.variaPorCilindraje)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      '* Precio sujeto a cilindraje de la moto',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$${servicio.precioBase.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (_esModoAdmin) ...[
                  IconButton(
                    tooltip: 'Editar servicio',
                    icon: const Icon(Icons.edit),
                    onPressed: () =>
                        _abrirFormularioServicio(servicioExistente: servicio),
                  ),
                  IconButton(
                    tooltip: 'Eliminar servicio',
                    icon: Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: () => _confirmarEliminarServicio(servicio),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}