import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/measurement_model.dart';

abstract class MeasurementRemoteDataSource {
  Future<void> addMeasurement(MeasurementModel measurement);
  Stream<List<MeasurementModel>> getMeasurements(String userId);
  Future<void> deleteMeasurement(String measurementId);
}

class MeasurementRemoteDataSourceImpl implements MeasurementRemoteDataSource {
  final FirebaseFirestore firestore;

  MeasurementRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> addMeasurement(MeasurementModel measurement) async {
    final docRef = firestore.collection('measurements').doc();
    await docRef.set(measurement.toMap());
    
    // Update users main table with latest weight
    await firestore.collection('users').doc(measurement.userId).update({
      'weight': measurement.weight,
    });
  }

  @override
  Future<void> deleteMeasurement(String measurementId) async {
    await firestore.collection('measurements').doc(measurementId).delete();
  }

  @override
  Stream<List<MeasurementModel>> getMeasurements(String userId) {
    return firestore.collection('measurements')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => MeasurementModel.fromFirestore(doc.data(), doc.id)).toList());
  }
}
