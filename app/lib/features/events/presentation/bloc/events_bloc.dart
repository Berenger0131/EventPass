import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/result.dart';
import '../../domain/usecases/get_events_usecase.dart';
import 'events_event.dart';
import 'events_state.dart';

class EventsBloc extends Bloc<EventsEvent, EventsState> {
  final GetEventsUseCase _getEventsUseCase;

  String _currentCategory = 'Tous';
  String _currentSearch = '';

  EventsBloc({required GetEventsUseCase getEventsUseCase})
      : _getEventsUseCase = getEventsUseCase,
        super(const EventsInitial()) {
    on<EventsFetchRequested>(_onFetchRequested);
    on<EventsCategoryChanged>(_onCategoryChanged);
    on<EventsSearchChanged>(_onSearchChanged);
  }

  Future<void> _onFetchRequested(
    EventsFetchRequested event,
    Emitter<EventsState> emit,
  ) async {
    if (!event.isRefresh) {
      emit(const EventsLoading());
    }

    if (event.category != null) _currentCategory = event.category!;
    if (event.search != null) _currentSearch = event.search!;

    final result = await _getEventsUseCase(
      category: _currentCategory == 'Tous' ? null : _currentCategory,
      search: _currentSearch.isEmpty ? null : _currentSearch,
      forceRefresh: event.isRefresh,
    );

    switch (result) {
      case Success(:final data):
        emit(EventsLoaded(
          events: data,
          selectedCategory: _currentCategory,
          searchQuery: _currentSearch,
        ));
      case Failure(:final message):
        emit(EventsError(message));
    }
  }

  Future<void> _onCategoryChanged(
    EventsCategoryChanged event,
    Emitter<EventsState> emit,
  ) async {
    _currentCategory = event.category;
    add(EventsFetchRequested(
        category: _currentCategory, search: _currentSearch));
  }

  Future<void> _onSearchChanged(
    EventsSearchChanged event,
    Emitter<EventsState> emit,
  ) async {
    _currentSearch = event.query;
    add(EventsFetchRequested(
        category: _currentCategory, search: _currentSearch));
  }
}
