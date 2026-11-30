import 'package:equatable/equatable.dart';

abstract class EventsEvent extends Equatable {
  const EventsEvent();

  @override
  List<Object?> get props => [];
}

class EventsFetchRequested extends EventsEvent {
  final String? category;
  final String? search;
  final bool isRefresh;

  const EventsFetchRequested({
    this.category,
    this.search,
    this.isRefresh = false,
  });

  @override
  List<Object?> get props => [category, search, isRefresh];
}

class EventsCategoryChanged extends EventsEvent {
  final String category;

  const EventsCategoryChanged(this.category);

  @override
  List<Object?> get props => [category];
}

class EventsSearchChanged extends EventsEvent {
  final String query;

  const EventsSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}
