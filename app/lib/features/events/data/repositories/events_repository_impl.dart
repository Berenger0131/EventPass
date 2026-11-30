import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/repositories/events_repository.dart';
import '../datasources/events_local_datasource.dart';
import '../datasources/events_remote_datasource.dart';

class EventsRepositoryImpl implements EventsRepository {
  final EventsRemoteDataSource _remoteDataSource;
  final EventsLocalDataSource _localDataSource;

  EventsRepositoryImpl({
    required EventsRemoteDataSource remoteDataSource,
    required EventsLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<Result<List<EventEntity>>> getEvents({
    String? category,
    String? search,
    int page = 1,
    int limit = 20,
    String? clubId,
    bool forceRefresh = false,
  }) async {
    try {
      final remoteEvents = await _remoteDataSource.getEvents(
        category: category,
        search: search,
        page: page,
        limit: limit,
        clubId: clubId,
      );
      // Cache when fetching default / first page
      if (page == 1 &&
          (category == null || category == 'Tous') &&
          (search == null || search.isEmpty)) {
        await _localDataSource.cacheEvents(remoteEvents);
      }
      return Success(remoteEvents);
    } on AppException catch (e) {
      // Fallback to cache on network failure
      final cached = await _localDataSource.getCachedEvents();
      if (cached.isNotEmpty) {
        return Success(cached);
      }
      return Failure(e.message, code: e.code);
    } catch (e) {
      final cached = await _localDataSource.getCachedEvents();
      if (cached.isNotEmpty) {
        return Success(cached);
      }
      return Failure('Impossible de récupérer les événements: $e');
    }
  }

  @override
  Future<Result<EventEntity>> getEventById(String id) async {
    try {
      final event = await _remoteDataSource.getEventById(id);
      return Success(event);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Impossible de récupérer l\'événement: $e');
    }
  }

  @override
  Future<Result<EventEntity>> createEvent({
    required String clubId,
    required String title,
    required String description,
    required String venue,
    required String category,
    required DateTime startDate,
    required DateTime endDate,
    required int capacity,
    List<String>? doorStaffIds,
    String? imageUrl,
    List<String>? galleryUrls,
    int? price,
    List<String>? speakers,
    String? organizerContact,
  }) async {
    try {
      final event = await _remoteDataSource.createEvent(
        clubId: clubId,
        title: title,
        description: description,
        venue: venue,
        category: category,
        startDate: startDate,
        endDate: endDate,
        capacity: capacity,
        doorStaffIds: doorStaffIds,
        imageUrl: imageUrl,
        galleryUrls: galleryUrls,
        price: price,
        speakers: speakers,
        organizerContact: organizerContact,
      );
      return Success(event);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur lors de la création de l\'événement: $e');
    }
  }

  @override
  Future<Result<EventEntity>> updateEvent({
    required String eventId,
    String? title,
    String? description,
    String? venue,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
    int? capacity,
    String? imageUrl,
    int? price,
    List<String>? speakers,
  }) async {
    try {
      final event = await _remoteDataSource.updateEvent(
        eventId: eventId,
        title: title,
        description: description,
        venue: venue,
        category: category,
        startDate: startDate,
        endDate: endDate,
        capacity: capacity,
        imageUrl: imageUrl,
        price: price,
        speakers: speakers,
      );
      return Success(event);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur lors de la modification de l\'événement: $e');
    }
  }

  @override
  Future<Result<void>> deleteEvent(String eventId) async {
    try {
      await _remoteDataSource.deleteEvent(eventId);
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur lors de la suppression de l’événement: $e');
    }
  }

  @override
  Future<Result<EventEntity>> updateEventStatus(
    String eventId,
    String status,
  ) async {
    try {
      final event = await _remoteDataSource.updateEventStatus(eventId, status);
      return Success(event);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur lors de la modification du statut: $e');
    }
  }
}
