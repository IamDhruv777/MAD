import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/journal_entity.dart';
import '../../domain/repositories/journal_repository.dart';
import '../datasources/journal_remote_datasource.dart';
import '../models/journal_model.dart';

class JournalRepositoryImpl implements JournalRepository {
  final JournalRemoteDataSource remoteDataSource;

  JournalRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Unit>> addJournalEntry(JournalModel journal) async {
    try {
      await remoteDataSource.addJournalEntry(journal);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteJournal(String journalId) async {
    try {
      await remoteDataSource.deleteJournal(journalId);
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<JournalEntity>> getJournals(String userId) {
    return remoteDataSource.getJournals(userId);
  }
}
