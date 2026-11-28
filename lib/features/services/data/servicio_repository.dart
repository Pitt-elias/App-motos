// Importa el paquete oficial de Cloud Firestore para leer y escribir en la base de datos
import 'package:cloud_firestore/cloud_firestore.dart';
// Importa el modelo de dominio usando ruta relativa
import '../domain/servicio_model.dart';

// Clase encargada de comunicarse con Firestore para todo lo relacionado a "servicios"
class ServicioRepository {
  ServicioRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance {
    // Desactiva la persistencia local en Web para evitar bloqueos de caché entre pestañas
    _firestore.settings = const Settings(
      persistenceEnabled: false,
    );
  }

  final FirebaseFirestore _firestore;

  // Nombre de la colección en Firestore donde se guardarán los documentos de servicios
  static const String _coleccion = 'servicios';

  // Escucha en tiempo real los cambios en la colección 'servicios'
  Stream<List<ServicioModel>> observarServicios() {
    return _firestore.collection(_coleccion).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ServicioModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Guarda un nuevo servicio en Firestore de forma directa y devuelve el ID creado
  Future<String> crearServicio(ServicioModel servicio) async {
    // Crea una referencia de documento nuevo con ID automático
    final docRef = _firestore.collection(_coleccion).doc();
    // Escribe el mapa de datos en ese documento
    await docRef.set(servicio.toMap());
    return docRef.id;
  }

  // Actualiza un servicio existente usando su ID
  Future<void> actualizarServicio(ServicioModel servicio) async {
    await _firestore
        .collection(_coleccion)
        .doc(servicio.id)
        .update(servicio.toMap());
  }

  // Elimina un servicio de Firestore según su ID
  Future<void> eliminarServicio(String servicioId) async {
    await _firestore.collection(_coleccion).doc(servicioId).delete();
  }
}