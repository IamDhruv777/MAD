import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> register(String email, String password, String name);
  Future<UserModel> login(String email, String password);
  Future<void> logout();
  Future<void> resetPassword(String email);
  Stream<UserModel?> get authStateChanges;
  String? get currentUserId;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
  });

  @override
  String? get currentUserId => firebaseAuth.currentUser?.uid;

  @override
  Stream<UserModel?> get authStateChanges {
    return firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      try {
        final doc = await firestore.collection('users').doc(user.uid).get();
        if (doc.exists && doc.data() != null) {
          return UserModel.fromMap(doc.data()!, doc.id);
        }
      } catch (_) {}
      return null;
    });
  }

  @override
  Future<UserModel> login(String email, String password) async {
    final userCredential = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    
    final uid = userCredential.user!.uid;
    final doc = await firestore.collection('users').doc(uid).get();
    
    if (!doc.exists || doc.data() == null) {
      throw Exception('User profile not found in database.');
    }
    
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  @override
  Future<void> logout() async {
    await firebaseAuth.signOut();
  }

  @override
  Future<UserModel> register(String email, String password, String name) async {
    final userCredential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    
    final uid = userCredential.user!.uid;
    
    final newUser = UserModel(
      id: uid,
      name: name,
      email: email,
      age: 0,
      gender: '',
      height: 0.0,
      weight: 0.0,
      goal: '',
      profileImageUrl: '',
      streakCount: 0,
      longestStreak: 0,
      totalWorkouts: 0,
      createdAt: DateTime.now(),
    );
    
    await firestore.collection('users').doc(uid).set(newUser.toMap());
    
    return newUser;
  }

  @override
  Future<void> resetPassword(String email) async {
    await firebaseAuth.sendPasswordResetEmail(email: email);
  }
}
