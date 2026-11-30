import '../../../../core/utils/result.dart';
import '../entities/organizer_entities.dart';

abstract class OrganizerRepository {
  Future<Result<EventStatsEntity>> getEventStats(String eventId);
  Future<Result<List<ClubEntity>>> getClubs();
  Future<Result<ClubEntity>> updateClubVerification(
      String clubId, bool isVerified);
  Future<Result<ClubEntity>> createClub({
    required String name,
    required String description,
    required String category,
    String? logoUrl,
  });
  Future<Result<void>> deleteClub(String clubId);
}
