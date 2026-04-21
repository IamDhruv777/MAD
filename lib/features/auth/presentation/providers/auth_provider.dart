import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/errors/failures.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository authRepository;

  AuthProvider({required this.authRepository}) {
    authRepository.authStateChanges.listen((userEntity) {
      _user = userEntity;
      notifyListeners();
    });
  }

  UserEntity? _user;
  UserEntity? get user => _user;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void refreshUser(UserEntity updated) {
    _user = updated;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _setError(null);

    final Either<Failure, UserEntity> result = await authRepository.login(email, password);

    _setLoading(false);

    return result.fold(
      (failure) {
        _setError(failure.message);
        return false;
      },
      (userEntity) {
        _user = userEntity;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> signUp(String email, String password, String name) async {
    _setLoading(true);
    _setError(null);

    final Either<Failure, UserEntity> result = await authRepository.register(email, password, name);

    _setLoading(false);

    return result.fold(
      (failure) {
        _setError(failure.message);
        return false;
      },
      (userEntity) {
        _user = userEntity;
        notifyListeners();
        return true;
      },
    );
  }

  Future<void> signOut() async {
    await authRepository.logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> updateUserProfile({
    String? name, 
    File? imageFile,
    int? age,
    String? gender,
    double? height,
    double? weight,
    String? goal,
  }) async {
    if (_user == null) return false;
    try {
      _setLoading(true);
      String? imageUrl = _user!.profileImageUrl;

      // Upload image if provided
      if (imageFile != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('users/${_user!.id}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
        await ref.putFile(imageFile);
        imageUrl = await ref.getDownloadURL();
      }

      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (imageUrl != null) updates['profileImageUrl'] = imageUrl;
      if (age != null) updates['age'] = age;
      if (gender != null) updates['gender'] = gender;
      if (height != null) updates['height'] = height;
      if (weight != null) updates['weight'] = weight;
      if (goal != null) updates['goal'] = goal;

      // Update firestore
      await FirebaseFirestore.instance.collection('users').doc(_user!.id).update(updates);

      // Update local state
      _user = UserEntity(
        id: _user!.id,
        name: name ?? _user!.name,
        email: _user!.email,
        age: age ?? _user!.age,
        gender: gender ?? _user!.gender,
        height: height ?? _user!.height,
        weight: weight ?? _user!.weight,
        goal: goal ?? _user!.goal,
        profileImageUrl: imageUrl ?? _user!.profileImageUrl,
        streakCount: _user!.streakCount,
        longestStreak: _user!.longestStreak,
        lastWorkoutDate: _user!.lastWorkoutDate,
        totalWorkouts: _user!.totalWorkouts,
        createdAt: _user!.createdAt,
      );
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError(e.toString());
      return false;
    }
  }
}
