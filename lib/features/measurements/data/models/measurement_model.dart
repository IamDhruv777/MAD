import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/measurement_entity.dart';

class MeasurementModel extends MeasurementEntity {
  const MeasurementModel({
    required super.id,
    required super.userId,
    required super.date,
    required super.weight,
    required super.bodyFatPercent,
    required super.chest,
    required super.waist,
    required super.hips,
    required super.biceps,
    required super.thighs,
  });

  factory MeasurementModel.fromFirestore(Map<String, dynamic> data, String documentId) {
    return MeasurementModel(
      id: documentId,
      userId: data['userId'] ?? '',
      date: data['date'] != null ? (data['date'] as Timestamp).toDate() : DateTime.now(),
      weight: data['weight']?.toDouble() ?? 0.0,
      bodyFatPercent: data['bodyFatPercent']?.toDouble() ?? 0.0,
      chest: data['chest']?.toDouble() ?? 0.0,
      waist: data['waist']?.toDouble() ?? 0.0,
      hips: data['hips']?.toDouble() ?? 0.0,
      biceps: data['biceps']?.toDouble() ?? 0.0,
      thighs: data['thighs']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'weight': weight,
      'bodyFatPercent': bodyFatPercent,
      'chest': chest,
      'waist': waist,
      'hips': hips,
      'biceps': biceps,
      'thighs': thighs,
    };
  }
}
