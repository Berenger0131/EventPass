import 'package:equatable/equatable.dart';
import '../../domain/entities/event_entity.dart';

abstract class EventsState extends Equatable {
  const EventsState();

  @override
  List<Object?> get props => [];
}

class EventsInitial extends EventsState {
  const EventsInitial();
}

class EventsLoading extends EventsState {
  const EventsLoading();
}

class EventsLoaded extends EventsState {
  final List<EventEntity> events;
  final String selectedCategory;
  final String searchQuery;

  const EventsLoaded({
    required this.events,
    this.selectedCategory = 'Tous',
    this.searchQuery = '',
  });

  bool get isEmpty => events.isEmpty;

  @override
  List<Object?> get props => [events, selectedCategory, searchQuery];
}

class EventsError extends EventsState {
  final String message;

  const EventsError(this.message);

  @override
  List<Object?> get props => [message];
}
