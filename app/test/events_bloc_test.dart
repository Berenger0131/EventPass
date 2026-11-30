import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:event_pass/features/events/domain/entities/event_entity.dart';
import 'package:event_pass/features/events/domain/usecases/get_events_usecase.dart';
import 'package:event_pass/features/events/presentation/bloc/events_bloc.dart';
import 'package:event_pass/features/events/presentation/bloc/events_event.dart';
import 'package:event_pass/features/events/presentation/bloc/events_state.dart';

class MockGetEventsUseCase extends Mock implements GetEventsUseCase {}

void main() {
  late MockGetEventsUseCase mockGetEventsUseCase;
  late EventsBloc eventsBloc;

  final tEvents = [
    EventEntity(
      id: 'ev-1',
      clubId: 'club-1',
      clubName: 'Club Informatique',
      title: 'Hackathon 2026',
      description: 'Grand hackathon du campus',
      venue: 'Amphi Turing',
      category: 'technology',
      startDate: DateTime(2026, 12, 1, 9, 0),
      endDate: DateTime(2026, 12, 2, 18, 0),
      capacity: 50,
      registeredCount: 30,
      checkedInCount: 15,
      status: 'published',
    ),
  ];

  setUp(() {
    mockGetEventsUseCase = MockGetEventsUseCase();
    eventsBloc = EventsBloc(getEventsUseCase: mockGetEventsUseCase);
  });

  tearDown(() {
    eventsBloc.close();
  });

  group('EventsBloc Tests', () {
    test('initial state should be EventsInitial', () {
      expect(eventsBloc.state, equals(const EventsInitial()));
    });

    blocTest<EventsBloc, EventsState>(
      'emits [EventsLoading, EventsLoaded] when fetch succeeds',
      build: () {
        when(() => mockGetEventsUseCase(
              category: any(named: 'category'),
              search: any(named: 'search'),
              forceRefresh: any(named: 'forceRefresh'),
            )).thenAnswer((_) async => Success(tEvents));
        return eventsBloc;
      },
      act: (bloc) => bloc.add(const EventsFetchRequested()),
      expect: () => [
        const EventsLoading(),
        EventsLoaded(
          events: tEvents,
          selectedCategory: 'Tous',
          searchQuery: '',
        ),
      ],
    );

    blocTest<EventsBloc, EventsState>(
      'emits [EventsLoading, EventsError] when fetch fails',
      build: () {
        when(() => mockGetEventsUseCase(
              category: any(named: 'category'),
              search: any(named: 'search'),
              forceRefresh: any(named: 'forceRefresh'),
            )).thenAnswer((_) async => const Failure('Network error'));
        return eventsBloc;
      },
      act: (bloc) => bloc.add(const EventsFetchRequested()),
      expect: () => [
        const EventsLoading(),
        const EventsError('Network error'),
      ],
    );

    blocTest<EventsBloc, EventsState>(
      'emits [EventsLoading, EventsLoaded] with filtered category',
      build: () {
        when(() => mockGetEventsUseCase(
              category: 'Tech',
              search: any(named: 'search'),
              forceRefresh: any(named: 'forceRefresh'),
            )).thenAnswer((_) async => Success(tEvents));
        return eventsBloc;
      },
      act: (bloc) => bloc.add(const EventsCategoryChanged('Tech')),
      expect: () => [
        const EventsLoading(),
        EventsLoaded(
          events: tEvents,
          selectedCategory: 'Tech',
          searchQuery: '',
        ),
      ],
    );
  });
}
