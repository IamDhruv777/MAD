import 'package:equatable/equatable.dart';

class ExerciseEntity extends Equatable {
  final String id;
  final String name;
  final String muscleGroup;
  final List<String> secondaryMuscles;
  final String description;
  final String instructions;
  final int recommendedSets;
  final int recommendedReps;
  final String difficulty;
  final String equipment;
  final String imageUrl;
  final String videoUrl;

  const ExerciseEntity({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.secondaryMuscles,
    required this.description,
    required this.instructions,
    required this.recommendedSets,
    required this.recommendedReps,
    required this.difficulty,
    required this.equipment,
    required this.imageUrl,
    required this.videoUrl,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        muscleGroup,
        secondaryMuscles,
        description,
        instructions,
        recommendedSets,
        recommendedReps,
        difficulty,
        equipment,
        imageUrl,
        videoUrl,
      ];
}
