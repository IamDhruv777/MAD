import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<void> createProfile(String uid, ProfileModel profile);
  Future<ProfileModel> getProfile(String uid);
  Future<void> updateProfile(String uid, Map<String, dynamic> data);
  Future<String> uploadProfileImage(String uid, File imageFile);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  ProfileRemoteDataSourceImpl({required this.firestore, required this.storage});

  @override
  Future<void> createProfile(String uid, ProfileModel profile) async {
    await firestore.collection('users').doc(uid).set(profile.toMap(), SetOptions(merge: true));
  }

  @override
  Future<ProfileModel> getProfile(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      throw Exception('Profile not found');
    }
    return ProfileModel.fromMap(doc.data()!, doc.id);
  }

  @override
  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    await firestore.collection('users').doc(uid).update(data);
  }

  @override
  Future<String> uploadProfileImage(String uid, File imageFile) async {
    final ref = storage.ref().child('users/$uid/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
    final uploadTask = await ref.putFile(imageFile);
    return await uploadTask.ref.getDownloadURL();
  }
}
