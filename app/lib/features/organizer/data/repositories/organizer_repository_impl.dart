import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/organizer_entities.dart';
import '../../domain/repositories/organizer_repository.dart';
import '../datasources/organizer_remote_datasource.dart';

class OrganizerRepositoryImpl implements OrganizerRepository {
  final OrganizerRemoteDataSource _remoteDataSource;

  OrganizerRepositoryImpl({required OrganizerRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<EventStatsEntity>> getEventStats(String eventId) async {
    try {
      final stats = await _remoteDataSource.getEventStats(eventId);
      return Success(stats);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Impossible de charger les statistiques: $e');
    }
  }

  @override
  Future<Result<List<ClubEntity>>> getClubs() async {
    try {
      final clubs = await _remoteDataSource.getClubs();
      return Success(clubs);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Impossible de récupérer les clubs: $e');
    }
  }

  @override
  Future<Result<ClubEntity>> updateClubVerification(
      String clubId, bool isVerified) async {
    try {
      final club =
          await _remoteDataSource.updateClubVerification(clubId, isVerified);
      return Success(club);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Échec de la mise à jour: $e');
    }
  }

  @override
  Future<Result<ClubEntity>> createClub({
    required String name,
    required String description,
    required String category,
    String? logoUrl,
  }) async {
    try {
      final club = await _remoteDataSource.createClub(
        name: name,
        description: description,
        category: category,
        logoUrl: logoUrl,
      );
      return Success(club);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Échec de la création du club: $e');
    }
  }

  @override
  Future<Result<void>> deleteClub(String clubId) async {
    try {
      await _remoteDataSource.deleteClub(clubId);
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Échec de la suppression du club: $e');
    }
  }
}
