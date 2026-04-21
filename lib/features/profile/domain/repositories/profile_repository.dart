import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/profile_entity.dart';
import '../../data/models/profile_model.dart';

abstract class ProfileRepository {
  Future<Either<Failure, Unit>> createProfile(String uid, ProfileModel profile);
  Future<Either<Failure, ProfileEntity>> getProfile(String uid);
  Future<Either<Failure, Unit>> updateProfile(String uid, Map<String, dynamic> data);
  Future<Either<Failure, String>> uploadProfileImage(String uid, File imageFile);
}
