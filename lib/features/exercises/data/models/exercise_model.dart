import '../../domain/entities/exercise_entity.dart';

class ExerciseModel extends ExerciseEntity {
  const ExerciseModel({
    required super.id,
    required super.name,
    required super.muscleGroup,
    required super.secondaryMuscles,
    required super.description,
    required super.instructions,
    required super.recommendedSets,
    required super.recommendedReps,
    required super.difficulty,
    required super.equipment,
    required super.imageUrl,
    required super.videoUrl,
  });

  factory ExerciseModel.fromFirestore(Map<String, dynamic> data, String documentId) {
    return ExerciseModel(
      id: documentId,
      name: data['name'] ?? '',
      muscleGroup: data['muscleGroup'] ?? '',
      secondaryMuscles: List<String>.from(data['secondaryMuscles'] ?? []),
      description: data['description'] ?? '',
      instructions: data['instructions'] ?? '',
      recommendedSets: data['recommendedSets']?.toInt() ?? 3,
      recommendedReps: data['recommendedReps']?.toInt() ?? 10,
      difficulty: data['difficulty'] ?? '',
      equipment: data['equipment'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      videoUrl: data['videoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'muscleGroup': muscleGroup,
      'secondaryMuscles': secondaryMuscles,
      'description': description,
      'instructions': instructions,
      'recommendedSets': recommendedSets,
      'recommendedReps': recommendedReps,
      'difficulty': difficulty,
      'equipment': equipment,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
    };
  }
}
