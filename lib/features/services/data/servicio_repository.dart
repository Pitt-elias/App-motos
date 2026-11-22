// Importa el paquete oficial de Cloud Firestore para leer y escribir en la base de datos
import 'package:cloud_firestore/cloud_firestore.dart';
// Importa el modelo de dominio usando ruta relativa (sube de data -> services y entra a domain)
import '../domain/servicio_model.dart';

// Clase encargada de comunicarse con Firestore para todo lo relacionado a "servicios"
class ServicioRepository {
  // Obtiene la instancia de Firestore; si no se inyecta una externa, usa la principal
  ServicioRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // Nombre de la colección en Firestore donde se guardarán los documentos de servicios
  static const String _coleccion = 'servicios';

  // Escucha en tiempo real los cambios en la colección 'servicios' y los convierte a List<ServicioModel>
  Stream<List<ServicioModel>> observarServicios() {
    return _firestore.collection(_coleccion).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // doc.data() devuelve un Map<String, dynamic> y doc.id es el ID único del documento en Firestore
        return ServicioModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Crea un nuevo servicio en Firestore (deja que Firestore genere un ID automático)
  Future<void> crearServicio(ServicioModel servicio) async {
    await _firestore.collection(_coleccion).add(servicio.toMap());
  }

  // Actualiza un servicio existente usando su ID como referencia del documento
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