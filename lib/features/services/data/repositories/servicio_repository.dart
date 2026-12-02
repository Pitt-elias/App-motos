// Importa el paquete oficial de Cloud Firestore
import 'package:cloud_firestore/cloud_firestore.dart';
// Importa el modelo de dominio
import '../../domain/entities/servicio_model.dart';

class ServicioRepository {
  ServicioRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  static const String _coleccion = 'servicios';

  Stream<List<ServicioModel>> observarServicios() {
    return _firestore.collection(_coleccion).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ServicioModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> crearServicio(ServicioModel servicio) async {
    await _firestore
        .collection(_coleccion)
        .add(servicio.toMap())
        .timeout(const Duration(seconds: 12));
  }

  Future<void> actualizarServicio(ServicioModel servicio) async {
    await _firestore
        .collection(_coleccion)
        .doc(servicio.id)
        .update(servicio.toMap())
        .timeout(const Duration(seconds: 12));
  }

  Future<void> eliminarServicio(String servicioId) async {
    await _firestore
        .collection(_coleccion)
        .doc(servicioId)
        .delete()
        .timeout(const Duration(seconds: 12));
  }
}