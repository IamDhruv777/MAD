import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/journal_entity.dart';
import '../../data/models/journal_model.dart';

abstract class JournalRepository {
  Future<Either<Failure, Unit>> addJournalEntry(JournalModel journal);
  Stream<List<JournalEntity>> getJournals(String userId);
  Future<Either<Failure, Unit>> deleteJournal(String journalId);
}
