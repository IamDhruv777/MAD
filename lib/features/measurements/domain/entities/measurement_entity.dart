import 'package:equatable/equatable.dart';

class MeasurementEntity extends Equatable {
  final String id;
  final String userId;
  final DateTime date;
  final double weight;
  final double bodyFatPercent;
  final double chest;
  final double waist;
  final double hips;
  final double biceps;
  final double thighs;

  const MeasurementEntity({
    required this.id,
    required this.userId,
    required this.date,
    required this.weight,
    required this.bodyFatPercent,
    required this.chest,
    required this.waist,
    required this.hips,
    required this.biceps,
    required this.thighs,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        date,
        weight,
        bodyFatPercent,
        chest,
        waist,
        hips,
        biceps,
        thighs,
      ];
}
