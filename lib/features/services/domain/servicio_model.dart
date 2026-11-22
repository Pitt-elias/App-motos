/// Representa la entidad de un Servicio ofrecido en el catálogo de la aplicación.
/// Esta clase modela los datos que manejará Flutter internamente con seguridad de tipos.
class ServicioModel {
  // Atributos de la entidad (inmutables con 'final' una vez que se crea el objeto)
  final String id;
  final String titulo;
  final String descripcion;
  final double precioBase;

  // Categorías técnicas definidas para el catálogo:
  // 'Frenos', 'Escape', 'Suspensión y estructura', 'Carrocería y accesorios', 'Sistema eléctrico e iluminación'
  final String categoria;

  // El signo '?' indica que este dato es opcional (nullable), ya que por ahora
  // no contamos con los tiempos históricos exactos de cada servicio.
  final int? duracionEstimadaMinutos;

  // Indica si el costo o disponibilidad del servicio cambia según el cilindraje de la moto.
  final bool variaPorCilindraje;

  /// Constructor principal de la clase.
  /// 'required this...' obliga a que se entreguen estos datos al crear un servicio
  /// y los asigna automáticamente a las propiedades de esta instancia ('this').
  ServicioModel({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.precioBase,
    required this.categoria,
    this.duracionEstimadaMinutos,
    this.variaPorCilindraje = false, // Valor por defecto si no se especifica
  });

  // =========================================================================
  // TRADUCTORES BIDIRECCIONALES (FLUTTER <---> FIREBASE)
  // =========================================================================
  // Nota: Flutter trabaja con Objetos (ServicioModel) por seguridad, pero Firebase
  // (Firestore) únicamente entiende y transmite Mapas (Map<String, dynamic>), que son
  // diccionarios de datos estructurados en parejas de 'Clave (String) : Valor (dynamic)'.

  /// 1. DE FIREBASE HACIA FLUTTER (Leer / Desempacar)
  /// Constructor de fábrica ('factory') que recibe un diccionario crudo ('map') desde
  /// Firebase junto con el 'id' del documento, y construye un objeto ServicioModel limpio.
  factory ServicioModel.fromMap(Map<String, dynamic> map, String id) {
    return ServicioModel(
      id: id,
      // El operador '??' actúa como salvavidas: si el campo viene vacío (null) desde
      // la base de datos, asigna un valor por defecto para evitar que la app falle.
      titulo: map['titulo'] ?? '',
      descripcion: map['descripcion'] ?? '',
      // Aseguramos que cualquier número (entero o decimal) se convierta a 'double'
      precioBase: (map['precioBase'] ?? 0).toDouble(),
      categoria: map['categoria'] ?? 'General',
      duracionEstimadaMinutos: map['duracionEstimadaMinutos'],
      variaPorCilindraje: map['variaPorCilindraje'] ?? false,
    );
  }

  /// 2. DE FLUTTER HACIA FIREBASE (Guardar / Empacar)
  /// Convierte nuestro objeto ServicioModel de Dart en un diccionario de datos (Map)
  /// plano para que Firebase pueda almacenarlo en la nube.
  /// (No se incluye el 'id' dentro del mapa porque Firebase lo guarda por fuera como nombre del documento).
  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'precioBase': precioBase,
      'categoria': categoria,
      'duracionEstimadaMinutos': duracionEstimadaMinutos,
      'variaPorCilindraje': variaPorCilindraje,
    };
  }
}