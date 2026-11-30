import '../../../../core/utils/result.dart';
import '../entities/event_entity.dart';
import '../repositories/events_repository.dart';

class GetEventsUseCase {
  final EventsRepository _repository;

  GetEventsUseCase(this._repository);

  Future<Result<List<EventEntity>>> call({
    String? category,
    String? search,
    int page = 1,
    int limit = 20,
    String? clubId,
    bool forceRefresh = false,
  }) {
    return _repository.getEvents(
      category: category,
      search: search,
      page: page,
      limit: limit,
      clubId: clubId,
      forceRefresh: forceRefresh,
    );
  }
}
