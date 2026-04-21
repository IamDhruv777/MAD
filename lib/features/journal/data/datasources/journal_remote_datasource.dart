import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/journal_model.dart';

abstract class JournalRemoteDataSource {
  Future<void> addJournalEntry(JournalModel journal);
  Stream<List<JournalModel>> getJournals(String userId);
  Future<void> deleteJournal(String journalId);
}

class JournalRemoteDataSourceImpl implements JournalRemoteDataSource {
  final FirebaseFirestore firestore;

  JournalRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> addJournalEntry(JournalModel journal) async {
    final docRef = firestore.collection('journals').doc();
    await docRef.set(journal.toMap());
  }

  @override
  Future<void> deleteJournal(String journalId) async {
    await firestore.collection('journals').doc(journalId).delete();
  }

  @override
  Stream<List<JournalModel>> getJournals(String userId) {
    return firestore.collection('journals')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => JournalModel.fromFirestore(doc.data(), doc.id)).toList());
  }
}
